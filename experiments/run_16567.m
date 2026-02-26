% run_16567.m - Run iterative linearization on projector 16567 center scan,
%               then registration check on left and right scans.
%
% Outputs results to console and saves report to 16567.md

clear; clc; close all;
ps_root = fileparts(fileparts(mfilename('fullpath')));
cd(ps_root);

%% ========================================================================
%  Configuration
%  ========================================================================

data_dir = 'data/16567';
fit_dir  = fullfile(data_dir, 'Solved_Fitting');

center_file = fullfile(data_dir, 'center_scannedFounddacs.txt');
left_file   = fullfile(data_dir, 'left_scannedFounddacs.txt');
right_file  = fullfile(data_dir, 'right_scannedFounddacs.txt');
params_file = fullfile(data_dir, 'modelparameters_solved.txt');

num_cycles    = 20;
process_number = 1;
cal_type      = 'arkdirslope';  % 5-variable solve
var_count     = 5;

% Projector type for ideal model discrepancy calculation
e = 0.38;  % Short Throw galvo separation (inches)

%% ========================================================================
%  Load model parameters
%  ========================================================================

fprintf('Loading model parameters from %s...\n', params_file);
params_raw = readmatrix(params_file);
init_modelparams_vec = params_raw(1:41, 2)';
fprintf('  Loaded 41-element parameter vector.\n\n');

%% ========================================================================
%  Load fitting lookup tables
%  ========================================================================

fprintf('Loading fitting lookup tables from %s...\n', fit_dir);
meshgrid_x = readmatrix(fullfile(fit_dir, 'meshgrid_x.txt'));
meshgrid_y = readmatrix(fullfile(fit_dir, 'meshgrid_y.txt'));
lookup_x_init = zeros(size(meshgrid_x));  % start from zero correction
lookup_y_init = zeros(size(meshgrid_y));
fprintf('  Meshgrid size: %d x %d\n\n', size(meshgrid_x));

%% ========================================================================
%  Load center scan targets
%  ========================================================================

fprintf('Loading center scan: %s\n', center_file);
tar_struct = get_targets_fd_nofitting(center_file);
if tar_struct.OKflag == 0
    error('Failed to load center targets: %s', tar_struct.error_str);
end
fprintf('  Loaded %d targets.\n\n', tar_struct.numtargets);

target_array = [tar_struct.xyz, tar_struct.Hsteer_dacs, tar_struct.Vsteer_dacs];

%% ========================================================================
%  Run Iterative Linearization (center scan)
%  ========================================================================

fprintf('================================================================\n');
fprintf('  ITERATIVE LINEARIZATION - CENTER SCAN\n');
fprintf('================================================================\n\n');

lin_struct = iter_lin(process_number, var_count, num_cycles, target_array, ...
                      meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, ...
                      init_modelparams_vec);

if lin_struct.OKflag == 0
    error('Iterative linearization failed: %s', lin_struct.error_str);
end

% Extract results
params_solved = lin_struct.final_modelparams_vec;
rot_matrix    = lin_struct.rot_matrix;
offset_vector = lin_struct.offset_vector;
T_center      = lin_struct.final_transform;
lookup_x_solved = lin_struct.lookup_x;
lookup_y_solved = lin_struct.lookup_y;

%% ========================================================================
%  Compute center scan discrepancies
%  ========================================================================

% Apply inverse fitting correction to center scan (same as left/right)
Hsteer_center = tar_struct.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_x_solved, tar_struct.Hsteer_dacs, tar_struct.Vsteer_dacs, 'linear');
Vsteer_center = tar_struct.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_y_solved, tar_struct.Hsteer_dacs, tar_struct.Vsteer_dacs, 'linear');

tar_center_corr = tar_struct;
tar_center_corr.Hsteer_dacs = Hsteer_center;
tar_center_corr.Vsteer_dacs = Vsteer_center;

[center_stats, center_ang] = compute_discrepancies(...
    tar_center_corr, params_solved, rot_matrix, offset_vector, e);

fprintf('\n================================================================\n');
fprintf('  CENTER SCAN DISCREPANCY STATISTICS\n');
fprintf('================================================================\n');
print_stats(center_stats);

%% ========================================================================
%  Registration check - LEFT scan
%  ========================================================================

fprintf('\n================================================================\n');
fprintf('  REGISTRATION CHECK - LEFT SCAN\n');
fprintf('================================================================\n\n');

tar_left = get_targets_fd_nofitting(left_file);
if tar_left.OKflag == 0
    error('Failed to load left targets: %s', tar_left.error_str);
end
fprintf('Loaded %d left targets.\n', tar_left.numtargets);

% Apply inverse fitting correction from solved lookup tables
Hsteer_left = tar_left.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_x_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
Vsteer_left = tar_left.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_y_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');

dacs_left = [Hsteer_left, Vsteer_left];

errorthres = 1e-5;
fprintf('Running registration solver...\n');
[R_left, T_left_vec, rmserror_left, ~] = functional.register(...
    dacs_left, tar_left.xyz, params_solved, errorthres);

T_left = [R_left; T_left_vec'];
fprintf('Registration RMS error: %.6f\n', rmserror_left);

tar_left_for_disc = tar_left;
tar_left_for_disc.Hsteer_dacs = Hsteer_left;
tar_left_for_disc.Vsteer_dacs = Vsteer_left;

[left_stats, left_ang] = compute_discrepancies(...
    tar_left_for_disc, params_solved, R_left, T_left_vec, e);

print_stats(left_stats);

%% ========================================================================
%  Registration check - RIGHT scan
%  ========================================================================

fprintf('\n================================================================\n');
fprintf('  REGISTRATION CHECK - RIGHT SCAN\n');
fprintf('================================================================\n\n');

tar_right = get_targets_fd_nofitting(right_file);
if tar_right.OKflag == 0
    error('Failed to load right targets: %s', tar_right.error_str);
end
fprintf('Loaded %d right targets.\n', tar_right.numtargets);

% Apply inverse fitting correction from solved lookup tables
Hsteer_right = tar_right.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_x_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
Vsteer_right = tar_right.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_y_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');

dacs_right = [Hsteer_right, Vsteer_right];

fprintf('Running registration solver...\n');
[R_right, T_right_vec, rmserror_right, ~] = functional.register(...
    dacs_right, tar_right.xyz, params_solved, errorthres);

T_right = [R_right; T_right_vec'];
fprintf('Registration RMS error: %.6f\n', rmserror_right);

tar_right_for_disc = tar_right;
tar_right_for_disc.Hsteer_dacs = Hsteer_right;
tar_right_for_disc.Vsteer_dacs = Vsteer_right;

[right_stats, right_ang] = compute_discrepancies(...
    tar_right_for_disc, params_solved, R_right, T_right_vec, e);

print_stats(right_stats);

%% ========================================================================
%  Generate report
%  ========================================================================

fprintf('\n\nGenerating report...\n');

report_file = '16567.md';
fid = fopen(report_file, 'wt');

fprintf(fid, '# Projector 16567 - Iterative Linearization Report\n\n');
fprintf(fid, 'Generated: %s\n\n', datestr(now)); %#ok<TNOW1,DATST>
fprintf(fid, '## Configuration\n\n');
fprintf(fid, '| Parameter | Value |\n');
fprintf(fid, '|---|---|\n');
fprintf(fid, '| Calibration type | %s |\n', cal_type);
fprintf(fid, '| Variable count | %d |\n', var_count);
fprintf(fid, '| Linearization cycles | %d |\n', num_cycles);
fprintf(fid, '| Smoothing method | LOESS (quadratic, span=0.30 cycles 1-15, 0.15 cycles 16+) |\n');
fprintf(fid, '| Projector type | Short Throw (e=%.2f in) |\n\n', e);

fprintf(fid, '## Solved Model Parameters\n\n');
fprintf(fid, '| Idx | Parameter | Nominal | Solved | Delta |\n');
fprintf(fid, '|---|---|---|---|---|\n');

short_names = {'LIR Theta', 'LIR Phi', 'LIR X', 'LIR Y', 'LIR Z', ...
    'XGalvo Theta', 'XGalvo Phi', 'XGalvo X', 'XGalvo Y', 'XGalvo Z', ...
    'YGalvo Theta', 'YGalvo Phi', 'YGalvo X', 'YGalvo Y', 'YGalvo Z', ...
    'XMirror Theta', 'XMirror Phi', 'XMirror X', 'XMirror Y', 'XMirror Z', ...
    'YMirror Theta', 'YMirror Phi', 'YMirror X', 'YMirror Y', 'YMirror Z', ...
    'XGalvo K', 'YGalvo K'};

param_indices = [1,2,7,26,27]; % arkdirslope
for k = 1:length(param_indices)
    i = param_indices(k);
    delta = params_solved(i) - init_modelparams_vec(i);
    fprintf(fid, '| %d | %s | %+.10f | %+.10f | %+.4e |\n', ...
        i, short_names{i}, init_modelparams_vec(i), params_solved(i), delta);
end

fprintf(fid, '\n## Solved Transform (Center)\n\n');
fprintf(fid, '```\n');
fprintf(fid, 'R = [%+.10f %+.10f %+.10f]\n', T_center(1,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', T_center(2,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', T_center(3,:));
fprintf(fid, 'T = [%+.10f %+.10f %+.10f]\n', T_center(4,:));
fprintf(fid, '```\n\n');

fprintf(fid, '## Discrepancy Summary\n\n');
fprintf(fid, '| Metric | Center | Left | Right |\n');
fprintf(fid, '|---|---|---|---|\n');
fprintf(fid, '| RMS X (in) | %.5f | %.5f | %.5f |\n', center_stats.RMS_X, left_stats.RMS_X, right_stats.RMS_X);
fprintf(fid, '| RMS Y (in) | %.5f | %.5f | %.5f |\n', center_stats.RMS_Y, left_stats.RMS_Y, right_stats.RMS_Y);
fprintf(fid, '| RMS Total (in) | %.5f | %.5f | %.5f |\n', center_stats.RMSM, left_stats.RMSM, right_stats.RMSM);
fprintf(fid, '| Max X (in) | %.5f | %.5f | %.5f |\n', center_stats.MAX_X, left_stats.MAX_X, right_stats.MAX_X);
fprintf(fid, '| Max Y (in) | %.5f | %.5f | %.5f |\n', center_stats.MAX_Y, left_stats.MAX_Y, right_stats.MAX_Y);
fprintf(fid, '| Max Total (in) | %.5f | %.5f | %.5f |\n', center_stats.MMAX, left_stats.MMAX, right_stats.MMAX);

fprintf(fid, '\n## Registration Transforms\n\n');
fprintf(fid, '### Left\n\n');
fprintf(fid, '```\n');
fprintf(fid, 'R = [%+.10f %+.10f %+.10f]\n', T_left(1,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', T_left(2,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', T_left(3,:));
fprintf(fid, 'T = [%+.10f %+.10f %+.10f]\n', T_left(4,:));
fprintf(fid, 'RMS error = %.6f\n', rmserror_left);
fprintf(fid, '```\n\n');

fprintf(fid, '### Right\n\n');
fprintf(fid, '```\n');
fprintf(fid, 'R = [%+.10f %+.10f %+.10f]\n', T_right(1,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', T_right(2,:));
fprintf(fid, '    [%+.10f %+.10f %+.10f]\n', T_right(3,:));
fprintf(fid, 'T = [%+.10f %+.10f %+.10f]\n', T_right(4,:));
fprintf(fid, 'RMS error = %.6f\n', rmserror_right);
fprintf(fid, '```\n');

fclose(fid);
fprintf('Report saved to %s\n', report_file);
fprintf('\nDONE.\n');

%% ========================================================================
%  Local functions
%  ========================================================================

function [stats, ang] = compute_discrepancies(tar_struct, params, rot_matrix, offset_vector, e)
% COMPUTE_DISCREPANCIES - compute linear and angular discrepancies

    xyz_t = tar_struct.xyz;
    numtargets = tar_struct.numtargets;

    % Transform to projector frame
    xyz_p = (offset_vector + rot_matrix * xyz_t')';

    % Get model-predicted DACs
    [dacs_comp, flag] = functional.solve_projection(params, xyz_p, 3, false);
    if flag.value ~= 0
        error('Projection solver failed: %s', flag.desc);
    end

    % To optical radians
    Hcomp = dacs_comp(:,1) * 2 * 15 * pi / 180 / 32767;
    Vcomp = dacs_comp(:,2) * 2 * 15 * pi / 180 / 32767;

    Hmeas = tar_struct.Hsteer_dacs * 2 * 15 * pi / 180 / 32767;
    Vmeas = tar_struct.Vsteer_dacs * 2 * 15 * pi / 180 / 32767;

    % Ideal model image points
    Xgcp = (e*cos(Vcomp) - xyz_p(:,3)) .* tan(Hcomp);
    Ygcp = -xyz_p(:,3) .* tan(Vcomp);

    Xgmp = (e*cos(Vmeas) - xyz_p(:,3)) .* tan(Hmeas);
    Ygmp = -xyz_p(:,3) .* tan(Vmeas);

    Zgcp = xyz_p(:,3);
    Zgmp = xyz_p(:,3);

    P_Origin_vec = -rot_matrix' * offset_vector;
    PZ = P_Origin_vec(3);

    n_p = rot_matrix * [0;0;1];
    nxp = n_p(1); nyp = n_p(2); nzp = n_p(3);

    deltaX = zeros(numtargets, 1);
    deltaY = zeros(numtargets, 1);

    for k = 1:numtargets
        gmp_dp = nxp*Xgmp(k) + nyp*Ygmp(k) + nzp*Zgmp(k);
        scale_m = (xyz_t(k,3) - PZ) / gmp_dp;
        Xvmp = scale_m * Xgmp(k);
        Yvmp = scale_m * Ygmp(k);
        Zvmp = scale_m * Zgmp(k);

        gcp_dp = nxp*Xgcp(k) + nyp*Ygcp(k) + nzp*Zgcp(k);
        scale_c = (xyz_t(k,3) - PZ) / gcp_dp;
        Xvcp = scale_c * Xgcp(k);
        Yvcp = scale_c * Ygcp(k);
        Zvcp = scale_c * Zgcp(k);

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

function print_stats(stats)
    fprintf('\n  RMS X:     %.5f inches\n', stats.RMS_X);
    fprintf('  RMS Y:     %.5f inches\n', stats.RMS_Y);
    fprintf('  RMS Total: %.5f inches\n', stats.RMSM);
    fprintf('  Max X:     %.5f inches\n', stats.MAX_X);
    fprintf('  Max Y:     %.5f inches\n', stats.MAX_Y);
    fprintf('  Max Total: %.5f inches\n', stats.MMAX);
end
