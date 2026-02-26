% run_16567_sweep.m - Compare all three fitting methods in iter_lin
%
% Runs piecewise (original), loess1d, and loess1d2d side-by-side.

clear; clc; close all;
ps_root = fileparts(fileparts(mfilename('fullpath')));
cd(ps_root);

%% Configuration
data_dir = 'data/16567';
fit_dir  = fullfile(data_dir, 'Solved_Fitting');
center_file = fullfile(data_dir, 'center_scannedFounddacs.txt');
left_file   = fullfile(data_dir, 'left_scannedFounddacs.txt');
right_file  = fullfile(data_dir, 'right_scannedFounddacs.txt');
params_file = fullfile(data_dir, 'modelparameters_solved.txt');
e = 0.38;

%% Load data (shared across all runs)
fprintf('Loading data...\n');
params_raw = readmatrix(params_file);
init_modelparams_vec = params_raw(1:41, 2)';

meshgrid_x = readmatrix(fullfile(fit_dir, 'meshgrid_x.txt'));
meshgrid_y = readmatrix(fullfile(fit_dir, 'meshgrid_y.txt'));

tar_center = get_targets_fd_nofitting(center_file);
tar_left   = get_targets_fd_nofitting(left_file);
tar_right  = get_targets_fd_nofitting(right_file);

target_array = [tar_center.xyz, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs];
fprintf('Data loaded: %d center, %d left, %d right targets.\n\n', ...
    tar_center.numtargets, tar_left.numtargets, tar_right.numtargets);

%% Define experiments
configs = struct([]);

% 1. Original piecewise polynomial (Arkady), 15 cycles
configs(1).name = 'piecewise (original)';
configs(1).fit_method = 'piecewise';
configs(1).var_count = 7;
configs(1).num_cycles = 15;
configs(1).span_phase1 = NaN;
configs(1).span_phase2 = NaN;
configs(1).method = '';
configs(1).loess2d_span = 0;
configs(1).use_lsq = false;

% 2. 1D LOESS only, 20 cycles, no post-2D
configs(2).name = 'loess1d';
configs(2).fit_method = 'loess1d';
configs(2).var_count = 7;
configs(2).num_cycles = 20;
configs(2).span_phase1 = 0.30;
configs(2).span_phase2 = 0.15;
configs(2).method = 'quadratic';
configs(2).loess2d_span = 0;
configs(2).use_lsq = false;

% 3. 1D LOESS + post-loop 2D LOESS (span=0.10), 20 cycles
configs(3).name = 'loess1d2d (0.10)';
configs(3).fit_method = 'loess1d2d';
configs(3).var_count = 7;
configs(3).num_cycles = 20;
configs(3).span_phase1 = 0.30;
configs(3).span_phase2 = 0.15;
configs(3).method = 'quadratic';
configs(3).loess2d_span = 0.10;
configs(3).use_lsq = false;

num_configs = length(configs);
phase2_start = 16;
process_number = 1;
errorthres = 1e-5;

%% Storage for results
results = struct([]);

%% Run experiments
for c = 1:num_configs
    cfg = configs(c);
    fprintf('================================================================\n');
    fprintf('  RUN %d/%d: %s\n', c, num_configs, cfg.name);
    fprintf('================================================================\n\n');

    smooth_opts = struct();
    smooth_opts.fit_method = cfg.fit_method;
    smooth_opts.span_phase1 = cfg.span_phase1;
    smooth_opts.span_phase2 = cfg.span_phase2;
    smooth_opts.phase2_start = phase2_start;
    smooth_opts.method = cfg.method;
    smooth_opts.loess2d_span = cfg.loess2d_span;

    lookup_x_init = zeros(size(meshgrid_x));
    lookup_y_init = zeros(size(meshgrid_y));

    try
        lin_struct = iter_lin(process_number, cfg.var_count, cfg.num_cycles, target_array, ...
                              meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, ...
                              init_modelparams_vec, smooth_opts);

        if lin_struct.OKflag == 0
            fprintf('  FAILED: %s\n\n', lin_struct.error_str);
            results(c).name = cfg.name;
            results(c).status = 'FAILED';
            results(c).center_rms = NaN;
            results(c).left_rms = NaN;
            results(c).right_rms = NaN;
            continue
        end

        params_solved = lin_struct.final_modelparams_vec;
        rot_matrix = lin_struct.rot_matrix;
        offset_vector = lin_struct.offset_vector;
        lookup_x_solved = lin_struct.lookup_x;
        lookup_y_solved = lin_struct.lookup_y;

        % Center discrepancies (with lookup correction)
        Hc = tar_center.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_x_solved, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
        Vc = tar_center.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_y_solved, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
        tar_c = tar_center;
        tar_c.Hsteer_dacs = Hc;
        tar_c.Vsteer_dacs = Vc;
        [cs, ~] = compute_discrepancies(tar_c, params_solved, rot_matrix, offset_vector, e);

        % Left registration
        Hl = tar_left.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_x_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
        Vl = tar_left.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_y_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
        if cfg.use_lsq
            fit_data.meshgrid_x = meshgrid_x;
            fit_data.meshgrid_y = meshgrid_y;
            fit_data.lookup_x = lookup_x_solved;
            fit_data.lookup_y = lookup_y_solved;
            [R_l, T_l, ~, ~] = functional.register_lsq( ...
                [tar_left.Hsteer_dacs, tar_left.Vsteer_dacs], tar_left.xyz, ...
                params_solved, errorthres, 'FitData', fit_data);
        else
            [R_l, T_l, ~, ~] = functional.register([Hl, Vl], tar_left.xyz, params_solved, errorthres);
        end
        tar_l = tar_left; tar_l.Hsteer_dacs = Hl; tar_l.Vsteer_dacs = Vl;
        [ls, ~] = compute_discrepancies(tar_l, params_solved, R_l, T_l, e);

        % Right registration
        Hr = tar_right.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_x_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
        Vr = tar_right.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_y_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
        if cfg.use_lsq
            [R_r, T_r, ~, ~] = functional.register_lsq( ...
                [tar_right.Hsteer_dacs, tar_right.Vsteer_dacs], tar_right.xyz, ...
                params_solved, errorthres, 'FitData', fit_data);
        else
            [R_r, T_r, ~, ~] = functional.register([Hr, Vr], tar_right.xyz, params_solved, errorthres);
        end
        tar_r = tar_right; tar_r.Hsteer_dacs = Hr; tar_r.Vsteer_dacs = Vr;
        [rs, ~] = compute_discrepancies(tar_r, params_solved, R_r, T_r, e);

        results(c).name = cfg.name;
        results(c).status = 'OK';
        results(c).center_rms = cs.RMSM;
        results(c).center_rms_x = cs.RMS_X;
        results(c).center_rms_y = cs.RMS_Y;
        results(c).center_max = cs.MMAX;
        results(c).left_rms = ls.RMSM;
        results(c).left_max = ls.MMAX;
        results(c).right_rms = rs.RMSM;
        results(c).right_max = rs.MMAX;
        results(c).avg_lr = (ls.RMSM + rs.RMSM) / 2;

    catch ME
        fprintf('  ERROR: %s\n\n', ME.message);
        results(c).name = cfg.name;
        results(c).status = ['ERROR: ' ME.message];
        results(c).center_rms = NaN;
        results(c).left_rms = NaN;
        results(c).right_rms = NaN;
    end

    close all;
end

%% Print summary table
fprintf('\n\n');
fprintf('================================================================\n');
fprintf('  FITTING METHOD COMPARISON\n');
fprintf('================================================================\n\n');
fprintf('  %-25s  %8s  %8s  %8s  %8s  %8s  %8s  %8s  %8s\n', ...
    'Config', 'Status', 'Ctr RMS', 'Ctr X', 'Ctr Y', 'Ctr Max', 'Lft RMS', 'Rgt RMS', 'Avg L/R');
fprintf('  %s\n', repmat('-', 1, 108));

for c = 1:length(results)
    r = results(c);
    if strcmp(r.status, 'OK')
        fprintf('  %-25s  %8s  %8.5f  %8.5f  %8.5f  %8.5f  %8.5f  %8.5f  %8.5f\n', ...
            r.name, r.status, r.center_rms, r.center_rms_x, r.center_rms_y, ...
            r.center_max, r.left_rms, r.right_rms, r.avg_lr);
    else
        fprintf('  %-25s  %8s  %8s  %8s  %8s  %8s  %8s  %8s  %8s\n', ...
            r.name, 'FAIL', 'N/A', 'N/A', 'N/A', 'N/A', 'N/A', 'N/A', 'N/A');
    end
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
