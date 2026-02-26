% test_ygalvo_fix.m - A/B test: solved params (19.15) vs ST Nominal start (10.15)
%
% Run 1: Original modelparameters_solved.txt (YGalvo PtY = 19.15)
% Run 2: Start from ST Nominal file (YGalvo PtY = 10.15), solve fresh

clear; clc; close all;
ps_root = fileparts(fileparts(mfilename('fullpath')));
cd(ps_root);

%% Configuration
data_dir = 'data/16567';
fit_dir  = fullfile(data_dir, 'Solved_Fitting');
center_file = fullfile(data_dir, 'center_scannedFounddacs.txt');
left_file   = fullfile(data_dir, 'left_scannedFounddacs.txt');
right_file  = fullfile(data_dir, 'right_scannedFounddacs.txt');
params_file_solved = fullfile(data_dir, 'modelparameters_solved.txt');
params_file_st     = fullfile(data_dir, 'SHORTTHROW NOMINAL modelparameters.txt');
e = 0.38;

%% Load data
fprintf('Loading data...\n');
params_raw_solved = readmatrix(params_file_solved);
params_original = params_raw_solved(1:41, 2)';

params_raw_st = readmatrix(params_file_st);
params_st_nominal = params_raw_st(1:41, 2)';

meshgrid_x = readmatrix(fullfile(fit_dir, 'meshgrid_x.txt'));
meshgrid_y = readmatrix(fullfile(fit_dir, 'meshgrid_y.txt'));

tar_center = get_targets_fd_nofitting(center_file);
tar_left   = get_targets_fd_nofitting(left_file);
tar_right  = get_targets_fd_nofitting(right_file);

target_array = [tar_center.xyz, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs];

%% Define two runs: original solved vs fresh from ST Nominal
run_labels = {'ORIGINAL (solved, PtY=19.15)', 'ST NOMINAL START (PtY=10.15)'};
run_params = {params_original, params_st_nominal};

fprintf('  Run 1 param(14) = %.6f  (from modelparameters_solved.txt)\n', run_params{1}(14));
fprintf('  Run 2 param(14) = %.6f  (from ST Nominal)\n\n', run_params{2}(14));

%% Shared settings (loess1d2d only for speed)
smooth_opts = struct();
smooth_opts.fit_method = 'loess1d2d';
smooth_opts.span_phase1 = 0.30;
smooth_opts.span_phase2 = 0.15;
smooth_opts.phase2_start = 16;
smooth_opts.method = 'quadratic';
smooth_opts.loess2d_span = 0.10;

var_count = 7;
num_cycles = 20;
process_number = 1;
errorthres = 1e-5;

%% Storage
results = struct([]);

%% Run both
for r = 1:2
    fprintf('================================================================\n');
    fprintf('  RUN %d/2: %s\n', r, run_labels{r});
    fprintf('================================================================\n\n');

    init_pv = run_params{r};

    lookup_x_init = zeros(size(meshgrid_x));
    lookup_y_init = zeros(size(meshgrid_y));

    lin_struct = iter_lin(process_number, var_count, num_cycles, target_array, ...
                          meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, ...
                          init_pv, smooth_opts);

    if lin_struct.OKflag == 0
        fprintf('  FAILED: %s\n\n', lin_struct.error_str);
        results(r).name = run_labels{r};
        results(r).status = 'FAILED';
        continue
    end

    params_solved = lin_struct.final_modelparams_vec;
    rot_matrix = lin_struct.rot_matrix;
    offset_vector = lin_struct.offset_vector;
    lookup_x_solved = lin_struct.lookup_x;
    lookup_y_solved = lin_struct.lookup_y;

    % Center
    Hc = tar_center.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
        lookup_x_solved, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
    Vc = tar_center.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
        lookup_y_solved, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
    tar_c = tar_center;
    tar_c.Hsteer_dacs = Hc;
    tar_c.Vsteer_dacs = Vc;
    [cs, ~] = compute_discrepancies(tar_c, params_solved, rot_matrix, offset_vector, e);

    % Left
    Hl = tar_left.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
        lookup_x_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
    Vl = tar_left.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
        lookup_y_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
    [R_l, T_l, ~, ~] = functional.register([Hl, Vl], tar_left.xyz, params_solved, errorthres);
    tar_l = tar_left; tar_l.Hsteer_dacs = Hl; tar_l.Vsteer_dacs = Vl;
    [ls, ~] = compute_discrepancies(tar_l, params_solved, R_l, T_l, e);

    % Right
    Hr = tar_right.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
        lookup_x_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
    Vr = tar_right.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
        lookup_y_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
    [R_r, T_r, ~, ~] = functional.register([Hr, Vr], tar_right.xyz, params_solved, errorthres);
    tar_r = tar_right; tar_r.Hsteer_dacs = Hr; tar_r.Vsteer_dacs = Vr;
    [rs, ~] = compute_discrepancies(tar_r, params_solved, R_r, T_r, e);

    results(r).name = run_labels{r};
    results(r).status = 'OK';
    results(r).center_rms = cs.RMSM;
    results(r).center_rms_x = cs.RMS_X;
    results(r).center_rms_y = cs.RMS_Y;
    results(r).center_max = cs.MMAX;
    results(r).left_rms = ls.RMSM;
    results(r).left_max = ls.MMAX;
    results(r).right_rms = rs.RMSM;
    results(r).right_max = rs.MMAX;
    results(r).avg_lr = (ls.RMSM + rs.RMSM) / 2;

    % Store solved params for comparison
    results(r).params_solved = params_solved;
    results(r).params_solved_14 = params_solved(14);

    close all;
end

%% Print comparison
fprintf('\n\n');
fprintf('================================================================\n');
fprintf('  YGalvo PtY A/B TEST RESULTS\n');
fprintf('================================================================\n\n');
fprintf('  %-35s  %8s  %8s  %8s  %8s  %8s  %8s  %8s\n', ...
    'Config', 'Ctr RMS', 'Ctr Max', 'Lft RMS', 'Lft Max', 'Rgt RMS', 'Rgt Max', 'Avg L/R');
fprintf('  %s\n', repmat('-', 1, 108));

for r = 1:length(results)
    res = results(r);
    if strcmp(res.status, 'OK')
        fprintf('  %-35s  %8.5f  %8.5f  %8.5f  %8.5f  %8.5f  %8.5f  %8.5f\n', ...
            res.name, res.center_rms, res.center_max, ...
            res.left_rms, res.left_max, res.right_rms, res.right_max, res.avg_lr);
    else
        fprintf('  %-35s  FAILED\n', res.name);
    end
end

% Print deltas
if length(results) == 2 && strcmp(results(1).status, 'OK') && strcmp(results(2).status, 'OK')
    fprintf('\n  %-35s  %+8.5f  %+8.5f  %+8.5f  %+8.5f  %+8.5f  %+8.5f  %+8.5f\n', ...
        'DELTA (corrected - original)', ...
        results(2).center_rms - results(1).center_rms, ...
        results(2).center_max - results(1).center_max, ...
        results(2).left_rms - results(1).left_rms, ...
        results(2).left_max - results(1).left_max, ...
        results(2).right_rms - results(1).right_rms, ...
        results(2).right_max - results(1).right_max, ...
        results(2).avg_lr - results(1).avg_lr);
    fprintf('\n  Solved param(14) - original: %.6f, corrected: %.6f\n', ...
        results(1).params_solved_14, results(2).params_solved_14);
end

fprintf('\nDONE.\n');

%% ========================================================================
%  Local functions
%  ========================================================================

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
