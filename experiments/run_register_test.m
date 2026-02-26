% run_register_test.m - Compare register vs register_lsq with various settings
%
% Runs iter_lin ONCE, then tests multiple registration approaches on
% left/right using the same calibration output.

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
errorthres = 1e-5;

%% Load data
fprintf('Loading data...\n');
params_raw = readmatrix(params_file);
init_modelparams_vec = params_raw(1:41, 2)';

meshgrid_x = readmatrix(fullfile(fit_dir, 'meshgrid_x.txt'));
meshgrid_y = readmatrix(fullfile(fit_dir, 'meshgrid_y.txt'));

tar_center = get_targets_fd_nofitting(center_file);
tar_left   = get_targets_fd_nofitting(left_file);
tar_right  = get_targets_fd_nofitting(right_file);

target_array = [tar_center.xyz, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs];

%% Run iter_lin ONCE (quad 0.30->0.15, arkslope, post-2D 0.10)
fprintf('Running iterative linearization...\n');
smooth_opts.span_phase1 = 0.30;
smooth_opts.span_phase2 = 0.15;
smooth_opts.phase2_start = 16;
smooth_opts.method = 'quadratic';
smooth_opts.loess2d_span = 0.10;

lookup_x_init = zeros(size(meshgrid_x));
lookup_y_init = zeros(size(meshgrid_y));

lin_struct = iter_lin(1, 7, 20, target_array, ...
    meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, ...
    init_modelparams_vec, smooth_opts);

close all;

params_solved = lin_struct.final_modelparams_vec;
rot_matrix = lin_struct.rot_matrix;
offset_vector = lin_struct.offset_vector;
lookup_x_solved = lin_struct.lookup_x;
lookup_y_solved = lin_struct.lookup_y;

fprintf('Calibration complete.\n\n');

%% Prepare corrected DACs and FitData struct
% Center (for reference)
Hc = tar_center.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_x_solved, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
Vc = tar_center.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_y_solved, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
tar_c = tar_center; tar_c.Hsteer_dacs = Hc; tar_c.Vsteer_dacs = Vc;
[cs, ~] = compute_discrepancies(tar_c, params_solved, rot_matrix, offset_vector, e);
fprintf('Center RMS: %.5f\n\n', cs.RMSM);

% Pre-correct left/right DACs (for register path)
Hl = tar_left.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_x_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
Vl = tar_left.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_y_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');

Hr = tar_right.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_x_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
Vr = tar_right.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
    lookup_y_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');

fit_data.meshgrid_x = meshgrid_x;
fit_data.meshgrid_y = meshgrid_y;
fit_data.lookup_x = lookup_x_solved;
fit_data.lookup_y = lookup_y_solved;

%% Define registration experiments
regs = struct([]);

regs(1).name = 'register (baseline)';
regs(1).method = 'register';
regs(1).step_size = NaN;
regs(1).fd_type = '';

% Vary FiniteDifferenceStepSize
steps = [1e-3, 1e-4, 1e-5, 1e-6, 1e-7, 1e-8];
for i = 1:length(steps)
    idx = 1 + i;
    regs(idx).name = sprintf('lsq step=%.0e central', steps(i));
    regs(idx).method = 'lsq';
    regs(idx).step_size = steps(i);
    regs(idx).fd_type = 'central';
end

% Also try forward differences at a couple step sizes
fwd_steps = [1e-5, 1e-6, 1e-7];
for i = 1:length(fwd_steps)
    idx = length(regs) + 1;
    regs(idx).name = sprintf('lsq step=%.0e forward', fwd_steps(i));
    regs(idx).method = 'lsq';
    regs(idx).step_size = fwd_steps(i);
    regs(idx).fd_type = 'forward';
end

%% Run all registration experiments
num_regs = length(regs);
results = struct([]);

for r = 1:num_regs
    reg = regs(r);
    fprintf('  %-30s ... ', reg.name);

    if strcmp(reg.method, 'register')
        % Baseline: original register with corrected DACs
        [R_l, T_l, ~, ~] = functional.register([Hl, Vl], tar_left.xyz, params_solved, errorthres);
        [R_r, T_r, ~, ~] = functional.register([Hr, Vr], tar_right.xyz, params_solved, errorthres);
    else
        % register_lsq with specific options
        opts = optimoptions('lsqcurvefit', ...
            'Algorithm', 'levenberg-marquardt', ...
            'MaxFunctionEvaluations', 100000, ...
            'FunctionTolerance', 1e-14, ...
            'StepTolerance', 1e-14, ...
            'OptimalityTolerance', 1e-10, ...
            'FiniteDifferenceStepSize', reg.step_size, ...
            'FiniteDifferenceType', reg.fd_type, ...
            'MaxIterations', 2000, ...
            'Display', 'off');

        [R_l, T_l, ~, ~] = functional.register_lsq( ...
            [tar_left.Hsteer_dacs, tar_left.Vsteer_dacs], tar_left.xyz, ...
            params_solved, errorthres, 'FitData', fit_data, 'Options', opts);
        [R_r, T_r, ~, ~] = functional.register_lsq( ...
            [tar_right.Hsteer_dacs, tar_right.Vsteer_dacs], tar_right.xyz, ...
            params_solved, errorthres, 'FitData', fit_data, 'Options', opts);
    end

    % Compute discrepancies (always using corrected DACs)
    tar_l = tar_left; tar_l.Hsteer_dacs = Hl; tar_l.Vsteer_dacs = Vl;
    [ls, ~] = compute_discrepancies(tar_l, params_solved, R_l, T_l, e);

    tar_r = tar_right; tar_r.Hsteer_dacs = Hr; tar_r.Vsteer_dacs = Vr;
    [rs, ~] = compute_discrepancies(tar_r, params_solved, R_r, T_r, e);

    results(r).name = reg.name;
    results(r).left_rms = ls.RMSM;
    results(r).left_max = ls.MMAX;
    results(r).right_rms = rs.RMSM;
    results(r).right_max = rs.MMAX;
    results(r).avg_lr = (ls.RMSM + rs.RMSM) / 2;

    fprintf('L=%.5f  R=%.5f  avg=%.5f\n', ls.RMSM, rs.RMSM, results(r).avg_lr);
end

%% Summary
fprintf('\n');
fprintf('================================================================\n');
fprintf('  REGISTRATION COMPARISON (same calibration, post-2D=0.10)\n');
fprintf('================================================================\n');
fprintf('  Center RMS: %.5f\n\n', cs.RMSM);
fprintf('  %-30s  %8s  %8s  %8s  %8s  %8s\n', ...
    'Method', 'Lft RMS', 'Lft Max', 'Rgt RMS', 'Rgt Max', 'Avg L/R');
fprintf('  %s\n', repmat('-', 1, 85));

for r = 1:length(results)
    res = results(r);
    fprintf('  %-30s  %8.5f  %8.5f  %8.5f  %8.5f  %8.5f\n', ...
        res.name, res.left_rms, res.left_max, res.right_rms, res.right_max, res.avg_lr);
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
