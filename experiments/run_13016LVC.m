% run_13016LVC.m - Run loess1d2d calibration on projector 13016LVC
%
% Uses best span parameters from 16567 sweep: Phase1=0.25, Phase2=0.20
% Long Throw projector (e=0.72 in)

clear; clc; close all;
ps_root = fileparts(fileparts(mfilename('fullpath')));
cd(ps_root);

%% Configuration
data_dir = 'data/13016LVC';
center_file = fullfile(data_dir, 'center_scannedFounddacs.txt');
left_file   = fullfile(data_dir, 'left_scannedFounddacs.txt');
right_file  = fullfile(data_dir, 'right_scannedFounddacs.txt');
params_file = fullfile(data_dir, 'modelparameters');
e = 0.72;  % Long Throw galvo separation

%% Load parameters (first 41 only, file has extra metadata lines)
fprintf('Loading 13016LVC model parameters...\n');
params_raw = readmatrix(params_file);
init_modelparams_vec = params_raw(1:41, 2)';
fprintf('  YGalvo PtY (param 14) = %.6f mm\n', init_modelparams_vec(14));
fprintf('  XGalvo PtX (param 8)  = %.6f mm\n', init_modelparams_vec(8));
fprintf('  Cubic X: [%.6f, %.6f, %.6f]\n', init_modelparams_vec(36:38));
fprintf('  Cubic Y: [%.6f, %.6f, %.6f]\n\n', init_modelparams_vec(39:41));

%% Generate meshgrid (101x101, full DAC range, same as 16567)
grid_pts = linspace(-32767, 32767, 101);
[meshgrid_x, meshgrid_y] = meshgrid(grid_pts, grid_pts);

%% Load scan data
tar_center = get_targets_fd_nofitting(center_file);
tar_left   = get_targets_fd_nofitting(left_file);
tar_right  = get_targets_fd_nofitting(right_file);

target_array = [tar_center.xyz, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs];
fprintf('Data loaded: %d center, %d left, %d right targets.\n\n', ...
    tar_center.numtargets, tar_left.numtargets, tar_right.numtargets);

%% Run iter_lin with best span parameters
smooth_opts = struct();
smooth_opts.fit_method = 'loess1d2d';
smooth_opts.span_phase1 = 0.25;
smooth_opts.span_phase2 = 0.20;
smooth_opts.phase2_start = 16;
smooth_opts.method = 'quadratic';
smooth_opts.loess2d_span = 0.10;

var_count = 7;
num_cycles = 20;
process_number = 1;
errorthres = 1e-5;

fprintf('Running iter_lin (loess1d2d, 0.25->0.20, 20 cycles, %d vars)...\n\n', var_count);
lin_struct = iter_lin(process_number, var_count, num_cycles, target_array, ...
    meshgrid_x, meshgrid_y, zeros(size(meshgrid_x)), zeros(size(meshgrid_y)), ...
    init_modelparams_vec, smooth_opts);

if lin_struct.OKflag == 0
    error('iter_lin FAILED: %s', lin_struct.error_str);
end

params_solved = lin_struct.final_modelparams_vec;
rot_matrix = lin_struct.rot_matrix;
offset_vector = lin_struct.offset_vector;
lookup_x_solved = lin_struct.lookup_x;
lookup_y_solved = lin_struct.lookup_y;

%% Evaluate center (with lookup correction)
Hc = tar_center.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_x_solved, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
Vc = tar_center.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_y_solved, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
tar_c = tar_center;
tar_c.Hsteer_dacs = Hc;
tar_c.Vsteer_dacs = Vc;
[cs, ~] = compute_discrepancies(tar_c, params_solved, rot_matrix, offset_vector, e);

%% Evaluate left (register + lookup)
Hl = tar_left.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_x_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
Vl = tar_left.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_y_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
[R_l, T_l, ~, ~, flag_l] = functional.register([Hl, Vl], tar_left.xyz, params_solved, errorthres);
if flag_l.value ~= 0
    fprintf('WARNING: Left registration issue: %s\n', flag_l.desc);
end
tar_l = tar_left; tar_l.Hsteer_dacs = Hl; tar_l.Vsteer_dacs = Vl;
[ls, ~] = compute_discrepancies(tar_l, params_solved, R_l, T_l, e);

%% Evaluate right (register + lookup)
Hr = tar_right.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_x_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
Vr = tar_right.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_y_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
[R_r, T_r, ~, ~, flag_r] = functional.register([Hr, Vr], tar_right.xyz, params_solved, errorthres);
if flag_r.value ~= 0
    fprintf('WARNING: Right registration issue: %s\n', flag_r.desc);
end
tar_r = tar_right; tar_r.Hsteer_dacs = Hr; tar_r.Vsteer_dacs = Vr;
[rs, ~] = compute_discrepancies(tar_r, params_solved, R_r, T_r, e);

%% Print results
fprintf('\n\n');
fprintf('================================================================\n');
fprintf('  PROJECTOR 13016LVC - CALIBRATION RESULTS\n');
fprintf('  Method: loess1d2d (0.25->0.20, 2D span=0.10)\n');
fprintf('  Type: Long Throw (e=0.72 in)\n');
fprintf('================================================================\n\n');

fprintf('  %-20s  %10s  %10s  %10s\n', 'Metric', 'Center', 'Left', 'Right');
fprintf('  %s\n', repmat('-', 1, 55));
fprintf('  %-20s  %10.5f  %10.5f  %10.5f\n', 'RMS X (in)', cs.RMS_X, ls.RMS_X, rs.RMS_X);
fprintf('  %-20s  %10.5f  %10.5f  %10.5f\n', 'RMS Y (in)', cs.RMS_Y, ls.RMS_Y, rs.RMS_Y);
fprintf('  %-20s  %10.5f  %10.5f  %10.5f\n', 'RMS Total (in)', cs.RMSM, ls.RMSM, rs.RMSM);
fprintf('  %-20s  %10.5f  %10.5f  %10.5f\n', 'Max X (in)', cs.MAX_X, ls.MAX_X, rs.MAX_X);
fprintf('  %-20s  %10.5f  %10.5f  %10.5f\n', 'Max Y (in)', cs.MAX_Y, ls.MAX_Y, rs.MAX_Y);
fprintf('  %-20s  %10.5f  %10.5f  %10.5f\n', 'Max Total (in)', cs.MMAX, ls.MMAX, rs.MMAX);

fprintf('\n  Avg L/R RMS = %.5f\n', (ls.RMSM + rs.RMSM) / 2);

%% Solved parameters delta
fprintf('\n  Solved Parameter Deltas:\n');
cal_indices = [1 2 7 26 27];  % arkdirslope 5-param
cal_names = {'LIR Theta', 'LIR Phi', 'XGalvo Phi', 'XGalvo K', 'YGalvo K'};
for i = 1:length(cal_indices)
    idx = cal_indices(i);
    fprintf('    [%2d] %-12s  nominal=%+.10f  solved=%+.10f  delta=%+.4e\n', ...
        idx, cal_names{i}, init_modelparams_vec(idx), params_solved(idx), ...
        params_solved(idx) - init_modelparams_vec(idx));
end

%% Save report
report_file = '13016LVC_calibration_report.md';
fid = fopen(report_file, 'w');
fprintf(fid, '# Projector 13016LVC - Iterative Linearization Report\n\n');
fprintf(fid, 'Generated: %s\n\n', datestr(now, 'dd-mmm-yyyy HH:MM:SS'));

fprintf(fid, '## Configuration\n\n');
fprintf(fid, '| Parameter | Value |\n');
fprintf(fid, '|---|---|\n');
fprintf(fid, '| Calibration type | arkdirslope |\n');
fprintf(fid, '| Variable count | %d |\n', var_count);
fprintf(fid, '| Linearization cycles | 20 |\n');
fprintf(fid, '| Smoothing method | LOESS (quadratic, span=0.25 cycles 1-15, 0.20 cycles 16+) |\n');
fprintf(fid, '| 2D LOESS post-refinement | span=0.10 |\n');
fprintf(fid, '| Projector type | Long Throw (e=0.72 in) |\n');
fprintf(fid, '| Initial parameters | data/13016LVC/modelparameters |\n\n');

fprintf(fid, '## Solved Model Parameters\n\n');
fprintf(fid, '| Idx | Parameter | Nominal | Solved | Delta |\n');
fprintf(fid, '|---|---|---|---|---|\n');
for i = 1:length(cal_indices)
    idx = cal_indices(i);
    fprintf(fid, '| %d | %s | %+.10f | %+.10f | %+.4e |\n', ...
        idx, cal_names{i}, init_modelparams_vec(idx), params_solved(idx), ...
        params_solved(idx) - init_modelparams_vec(idx));
end

fprintf(fid, '\n## Discrepancy Summary\n\n');
fprintf(fid, '| Metric | Center | Left | Right |\n');
fprintf(fid, '|---|---|---|---|\n');
fprintf(fid, '| RMS X (in) | %.5f | %.5f | %.5f |\n', cs.RMS_X, ls.RMS_X, rs.RMS_X);
fprintf(fid, '| RMS Y (in) | %.5f | %.5f | %.5f |\n', cs.RMS_Y, ls.RMS_Y, rs.RMS_Y);
fprintf(fid, '| RMS Total (in) | %.5f | %.5f | %.5f |\n', cs.RMSM, ls.RMSM, rs.RMSM);
fprintf(fid, '| Max X (in) | %.5f | %.5f | %.5f |\n', cs.MAX_X, ls.MAX_X, rs.MAX_X);
fprintf(fid, '| Max Y (in) | %.5f | %.5f | %.5f |\n', cs.MAX_Y, ls.MAX_Y, rs.MAX_Y);
fprintf(fid, '| Max Total (in) | %.5f | %.5f | %.5f |\n', cs.MMAX, ls.MMAX, rs.MMAX);

fprintf(fid, '\n## Solved Transform (Center)\n\n');
fprintf(fid, '```\n');
fprintf(fid, 'R = [%+.10f %+.10f %+.10f]\n', rot_matrix(1,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', rot_matrix(2,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', rot_matrix(3,:));
fprintf(fid, 'T = [%+.10f %+.10f %+.10f]\n', offset_vector');
fprintf(fid, '```\n');

fprintf(fid, '\n## Registration Transforms\n\n');
fprintf(fid, '### Left\n\n```\n');
fprintf(fid, 'R = [%+.10f %+.10f %+.10f]\n', R_l(1,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', R_l(2,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', R_l(3,:));
fprintf(fid, 'T = [%+.10f %+.10f %+.10f]\n', T_l');
fprintf(fid, 'RMS error = %.6f\n```\n\n', ls.RMSM);

fprintf(fid, '### Right\n\n```\n');
fprintf(fid, 'R = [%+.10f %+.10f %+.10f]\n', R_r(1,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', R_r(2,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', R_r(3,:));
fprintf(fid, 'T = [%+.10f %+.10f %+.10f]\n', T_r');
fprintf(fid, 'RMS error = %.6f\n```\n', rs.RMSM);

fclose(fid);
fprintf('\nReport saved to: %s\n', report_file);
fprintf('\nDONE.\n');

%% ========================================================================
function [stats, ang] = compute_discrepancies(tar_struct, params, rot_matrix, offset_vector, e)

    xyz_t = tar_struct.xyz;
    numtargets = tar_struct.numtargets;
    xyz_p = (offset_vector + rot_matrix * xyz_t')';

    [dacs_comp, flag] = functional.solve_projection(params, xyz_p, 3, false);
    if flag.value ~= 0
        error('Projection solver failed: %s', flag.desc);
    end

    Hcomp = dacs_comp(:,1) * 2 * 15 * pi / 180 / 32767;
    Vcomp = dacs_comp(:,2) * 2 * 15 * pi / 180 / 32767;
    Hmeas = tar_struct.Hsteer_dacs * 2 * 15 * pi / 180 / 32767;
    Vmeas = tar_struct.Vsteer_dacs * 2 * 15 * pi / 180 / 32767;

    Xgcp = (e*cos(Vcomp) - xyz_p(:,3)) .* tan(Hcomp);
    Ygcp = -xyz_p(:,3) .* tan(Vcomp);
    Xgmp = (e*cos(Vmeas) - xyz_p(:,3)) .* tan(Hmeas);
    Ygmp = -xyz_p(:,3) .* tan(Vmeas);

    P_Origin_vec = -rot_matrix' * offset_vector;
    PZ = P_Origin_vec(3);
    n_p = rot_matrix * [0;0;1];
    nxp = n_p(1); nyp = n_p(2); nzp = n_p(3);

    deltaX = zeros(numtargets, 1);
    deltaY = zeros(numtargets, 1);

    for k = 1:numtargets
        gmp_dp = nxp*Xgmp(k) + nyp*Ygmp(k) + nzp*xyz_p(k,3);
        scale_m = (xyz_t(k,3) - PZ) / gmp_dp;
        Xvmp = scale_m * Xgmp(k);
        Yvmp = scale_m * Ygmp(k);
        Zvmp = scale_m * xyz_p(k,3);

        gcp_dp = nxp*Xgcp(k) + nyp*Ygcp(k) + nzp*xyz_p(k,3);
        scale_c = (xyz_t(k,3) - PZ) / gcp_dp;
        Xvcp = scale_c * Xgcp(k);
        Yvcp = scale_c * Ygcp(k);
        Zvcp = scale_c * xyz_p(k,3);

        Vmt = P_Origin_vec + rot_matrix' * [Xvmp; Yvmp; Zvmp];
        Vct = P_Origin_vec + rot_matrix' * [Xvcp; Yvcp; Zvcp];

        deltaX(k) = Vmt(1) - Vct(1);
        deltaY(k) = Vmt(2) - Vct(2);
    end

    DeltaM = sqrt(deltaX.^2 + deltaY.^2);
    stats.RMS_X = sqrt(mean(deltaX.^2));
    stats.RMS_Y = sqrt(mean(deltaY.^2));
    stats.RMSM  = sqrt(mean(DeltaM.^2));
    stats.MAX_X = max(abs(deltaX));
    stats.MAX_Y = max(abs(deltaY));
    stats.MMAX  = max(DeltaM);
    stats.deltaX = deltaX;
    stats.deltaY = deltaY;
    ang.DH = Hmeas - Hcomp;
    ang.DV = Vmeas - Vcomp;
    ang.Hmeas = Hmeas;
    ang.Vmeas = Vmeas;
end
