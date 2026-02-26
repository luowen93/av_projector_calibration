% run_experiments.m
%
% Cross-position calibration and iterative linearization experiments.
%
% Experiments:
%   1. Calibrate + linearize on LEFT  -> validate on CENTER, RIGHT
%   2. Calibrate + linearize on RIGHT -> validate on CENTER, LEFT
%   3. Baseline: use existing center-calibrated params + Solved_Fitting
%
% The iterative linearization pipeline follows the reference iter_lin.m from
% ProjectionSimulation, adapted to use functional.solve_projection instead
% of the MEX compiled version.
%
% For validation, we:
%   - Apply inverse_fit with the experiment's solved lookup tables
%   - Register using solved params to get a new R/T
%   - Forward project using solved params + new R/T
%   - Compute residuals in corrected DAC space and optical radians

clear; clc; close all;

%% Setup paths
[script_dir, ~, ~] = fileparts(mfilename('fullpath'));
proj_root = fullfile(script_dir, '..', '..');
addpath(proj_root);
cd(proj_root);

img_dir = fullfile(script_dir, 'images');
if ~exist(img_dir, 'dir'), mkdir(img_dir); end

%% Load data
scan_names = {'center', 'left', 'right'};
scan_files = {
    'data/16567/center_scannedFounddacs.txt', ...
    'data/16567/left_scannedFounddacs.txt', ...
    'data/16567/right_scannedFounddacs.txt'};

dacs_raw = cell(1, 3);
pts      = cell(1, 3);
for i = 1:3
    s = utils.rd_tarscan(scan_files{i});
    dacs_raw{i} = s.tar_dacs_arr(:, 5:6);
    pts{i}      = s.tar_dacs_arr(:, 2:4);
    fprintf('Loaded %s: %d targets\n', scan_names{i}, size(pts{i}, 1));
end

% Load meshgrid from existing solved fitting (same grid for all experiments)
fit_folder = 'data/16567/Solved_Fitting';
meshgrid_x = utils.rd_dlm_a(fullfile(fit_folder, 'meshgrid_x.txt')).arr;
meshgrid_y = utils.rd_dlm_a(fullfile(fit_folder, 'meshgrid_y.txt')).arr;

% Solved params from center calibration (for baseline)
params_solved = utils.parse_model('data/16567/modelparameters_solved.txt');

% Initial model parameters (nominal) for fresh calibration
params_init = create_nominal_params();

% Conversion constants
dac2mech = 15 / 32767;
dac2optrad = 2 * 15 * pi / 180 / 32767;

errorthres = 1e-6;
cal_type = 'arkslope';   % 7 parameters
num_cycles = 10;          % linearization iterations

fprintf('\n=== Cross-Position Calibration Experiments ===\n');
fprintf('Unit: 16567 | Cal type: %s | Cycles: %d\n', cal_type, num_cycles);
fprintf('Initial params: nominal (same for all experiments)\n\n');

%% Check angular coverage of each scan
fprintf('--- Angular Coverage (mechanical degrees) ---\n');
for i = 1:3
    H_mech = dacs_raw{i}(:,1) * dac2mech;
    V_mech = dacs_raw{i}(:,2) * dac2mech;
    fprintf('  %s: H=[%.1f, %.1f]  V=[%.1f, %.1f]\n', ...
        scan_names{i}, min(H_mech), max(H_mech), min(V_mech), max(V_mech));
end
fprintf('  Required: |H|>=12.5, |V|>=12.5 for polynomial fitting\n\n');

%% Storage for results
exp_names = {'Left-calibrated', 'Right-calibrated', 'Center-baseline'};
n_exp = 3;

val_results = cell(n_exp, 3);   % {exp, scan} -> struct
cal_params  = cell(1, n_exp);
cal_lookup_x = cell(1, n_exp);
cal_lookup_y = cell(1, n_exp);
cal_R = cell(1, n_exp);         % R/T from calibration scan
cal_T = cell(1, n_exp);
cal_mean_err = zeros(1, n_exp); % self-error from calibration
lin_ok = true(1, n_exp);        % did linearization succeed?

%% Experiment 1: Calibrate on LEFT
fprintf('================================================================\n');
fprintf(' EXPERIMENT 1: Calibrate + Linearize on LEFT\n');
fprintf('================================================================\n\n');

cal_idx = 2;  % left
target_array = [pts{cal_idx}, dacs_raw{cal_idx}];

fprintf('Running iterative linearization on LEFT (%d targets, %d cycles)...\n', ...
    size(target_array, 1), num_cycles);

tic;
try
    lin_result = iter_lin_local(cal_type, num_cycles, target_array, ...
        meshgrid_x, meshgrid_y, zeros(size(meshgrid_x)), zeros(size(meshgrid_y)), params_init);
    cal_params{1}   = lin_result.final_modelparams_vec;
    cal_lookup_x{1} = lin_result.lookup_x;
    cal_lookup_y{1} = lin_result.lookup_y;
    cal_R{1}        = lin_result.rot_matrix;
    cal_T{1}        = lin_result.offset_vector;
    cal_mean_err(1) = lin_result.mean_error;
    fprintf('Left calibration succeeded. Mean DAC error: %.4f\n', cal_mean_err(1));
catch ME
    fprintf('Left calibration FAILED: %s\n', ME.message);
    lin_ok(1) = false;
    % Fall back to just calibrate_joint without linearization
    dacs_inv_left = functional.inverse_fit(dacs_raw{cal_idx}, fit_folder);
    [cal_params{1}, R_out, T_out, cal_mean_err(1)] = functional.calibrate_joint(...
        params_init, cal_type, {dacs_inv_left}, {pts{cal_idx}});
    cal_lookup_x{1} = utils.rd_dlm_a(fullfile(fit_folder, 'lookup_x.txt')).arr;
    cal_lookup_y{1} = utils.rd_dlm_a(fullfile(fit_folder, 'lookup_y.txt')).arr;
    cal_R{1} = R_out{1};
    cal_T{1} = T_out{1};
    fprintf('Fell back to calibrate_joint without linearization. Mean err: %.4f\n', cal_mean_err(1));
end
elapsed_left = toc;
fprintf('Elapsed: %.1f sec\n\n', elapsed_left);

%% Experiment 2: Calibrate on RIGHT
fprintf('================================================================\n');
fprintf(' EXPERIMENT 2: Calibrate + Linearize on RIGHT\n');
fprintf('================================================================\n\n');

cal_idx = 3;  % right
target_array = [pts{cal_idx}, dacs_raw{cal_idx}];

fprintf('Running iterative linearization on RIGHT (%d targets, %d cycles)...\n', ...
    size(target_array, 1), num_cycles);

tic;
try
    lin_result = iter_lin_local(cal_type, num_cycles, target_array, ...
        meshgrid_x, meshgrid_y, zeros(size(meshgrid_x)), zeros(size(meshgrid_y)), params_init);
    cal_params{2}   = lin_result.final_modelparams_vec;
    cal_lookup_x{2} = lin_result.lookup_x;
    cal_lookup_y{2} = lin_result.lookup_y;
    cal_R{2}        = lin_result.rot_matrix;
    cal_T{2}        = lin_result.offset_vector;
    cal_mean_err(2) = lin_result.mean_error;
    fprintf('Right calibration succeeded. Mean DAC error: %.4f\n', cal_mean_err(2));
catch ME
    fprintf('Right calibration FAILED: %s\n', ME.message);
    lin_ok(2) = false;
    dacs_inv_right = functional.inverse_fit(dacs_raw{cal_idx}, fit_folder);
    [cal_params{2}, R_out, T_out, cal_mean_err(2)] = functional.calibrate_joint(...
        params_init, cal_type, {dacs_inv_right}, {pts{cal_idx}});
    cal_lookup_x{2} = utils.rd_dlm_a(fullfile(fit_folder, 'lookup_x.txt')).arr;
    cal_lookup_y{2} = utils.rd_dlm_a(fullfile(fit_folder, 'lookup_y.txt')).arr;
    cal_R{2} = R_out{1};
    cal_T{2} = T_out{1};
    fprintf('Fell back to calibrate_joint without linearization. Mean err: %.4f\n', cal_mean_err(2));
end
elapsed_right = toc;
fprintf('Elapsed: %.1f sec\n\n', elapsed_right);

%% Experiment 3: Center baseline (use existing solved params + fitting)
fprintf('================================================================\n');
fprintf(' EXPERIMENT 3: Center Baseline (pre-calibrated)\n');
fprintf('================================================================\n\n');

cal_params{3}   = params_solved;
cal_lookup_x{3} = utils.rd_dlm_a(fullfile(fit_folder, 'lookup_x.txt')).arr;
cal_lookup_y{3} = utils.rd_dlm_a(fullfile(fit_folder, 'lookup_y.txt')).arr;

% For baseline, register on center to get its R/T
dacs_inv_center = functional.inverse_fit(dacs_raw{1}, fit_folder);
[cal_R{3}, cal_T{3}, cal_mean_err(3)] = functional.register(...
    dacs_inv_center, pts{1}, params_solved, errorthres);
fprintf('Using center-calibrated params and Solved_Fitting tables.\n');
fprintf('Center self-registration error: %.4f DAC\n\n', cal_mean_err(3));

%% Validate all experiments on all scans
fprintf('================================================================\n');
fprintf(' VALIDATION: All experiments on all scans\n');
fprintf('================================================================\n\n');

for ei = 1:n_exp
    fprintf('--- %s ---\n', exp_names{ei});
    p  = cal_params{ei};
    lx = cal_lookup_x{ei};
    ly = cal_lookup_y{ei};

    for si = 1:3
        % Step 1: Inverse fit measured DACs using this experiment's lookup tables
        H_corr = dacs_raw{si}(:,1) - interp2(meshgrid_x, meshgrid_y, lx, ...
            dacs_raw{si}(:,1), dacs_raw{si}(:,2), 'linear');
        V_corr = dacs_raw{si}(:,2) - interp2(meshgrid_x, meshgrid_y, ly, ...
            dacs_raw{si}(:,1), dacs_raw{si}(:,2), 'linear');
        dacs_corr = [H_corr, V_corr];

        % Step 2: Register to get R/T using solved params
        [R_val, T_val, reg_rms] = functional.register(dacs_corr, pts{si}, p, errorthres);

        % Step 3: Forward project
        xyz_p = (R_val * pts{si}' + T_val)';
        [model_dacs, ~] = functional.solve_projection(p, xyz_p, 4, false);

        % Step 4: Residuals in corrected DAC space
        resid_dac = dacs_corr - model_dacs;
        pt_err = sqrt(sum(resid_dac.^2, 2));

        % Step 5: Convert to optical radians
        DH_optrad = resid_dac(:,1) * dac2optrad;
        DV_optrad = resid_dac(:,2) * dac2optrad;

        % Also compute raw-space error (apply_fit on model, compare to raw measured)
        model_dacs_fitted = model_dacs;
        model_dacs_fitted(:,1) = model_dacs(:,1) + interp2(meshgrid_x, meshgrid_y, lx, ...
            model_dacs(:,1), model_dacs(:,2), 'linear');
        model_dacs_fitted(:,2) = model_dacs(:,2) + interp2(meshgrid_x, meshgrid_y, ly, ...
            model_dacs(:,1), model_dacs(:,2), 'linear');
        resid_raw = dacs_raw{si} - model_dacs_fitted;
        pt_err_raw = sqrt(sum(resid_raw.^2, 2));

        % Store results
        r = struct();
        r.R = R_val;
        r.T = T_val;
        r.reg_rms = reg_rms;
        r.resid_dac = resid_dac;
        r.pt_err = pt_err;
        r.mean_err = mean(pt_err);
        r.max_err = max(pt_err);
        r.med_err = median(pt_err);
        r.rms_DH = rms(DH_optrad);
        r.rms_DV = rms(DV_optrad);
        r.max_DH = max(abs(DH_optrad));
        r.max_DV = max(abs(DV_optrad));
        r.DH_optrad = DH_optrad;
        r.DV_optrad = DV_optrad;
        r.resid_raw = resid_raw;
        r.mean_err_raw = mean(pt_err_raw);
        r.max_err_raw = max(pt_err_raw);
        val_results{ei, si} = r;

        fprintf('  %s: mean=%.2f max=%.2f DAC (corr), mean=%.2f DAC (raw)\n', ...
            scan_names{si}, r.mean_err, r.max_err, r.mean_err_raw);
    end
    fprintf('\n');
end

%% Print summary tables
fprintf('=====================================================================\n');
fprintf(' SUMMARY: Mean Corrected DAC Error\n');
fprintf('=====================================================================\n');
fprintf('%-22s  %10s  %10s  %10s\n', 'Experiment', 'Center', 'Left', 'Right');
fprintf('---------------------------------------------------------------------\n');
for ei = 1:n_exp
    fprintf('%-22s  %10.2f  %10.2f  %10.2f\n', exp_names{ei}, ...
        val_results{ei,1}.mean_err, val_results{ei,2}.mean_err, val_results{ei,3}.mean_err);
end
fprintf('---------------------------------------------------------------------\n\n');

fprintf('=====================================================================\n');
fprintf(' SUMMARY: Max Corrected DAC Error\n');
fprintf('=====================================================================\n');
fprintf('%-22s  %10s  %10s  %10s\n', 'Experiment', 'Center', 'Left', 'Right');
fprintf('---------------------------------------------------------------------\n');
for ei = 1:n_exp
    fprintf('%-22s  %10.2f  %10.2f  %10.2f\n', exp_names{ei}, ...
        val_results{ei,1}.max_err, val_results{ei,2}.max_err, val_results{ei,3}.max_err);
end
fprintf('---------------------------------------------------------------------\n\n');

fprintf('=====================================================================\n');
fprintf(' SUMMARY: Mean Raw DAC Error\n');
fprintf('=====================================================================\n');
fprintf('%-22s  %10s  %10s  %10s\n', 'Experiment', 'Center', 'Left', 'Right');
fprintf('---------------------------------------------------------------------\n');
for ei = 1:n_exp
    fprintf('%-22s  %10.2f  %10.2f  %10.2f\n', exp_names{ei}, ...
        val_results{ei,1}.mean_err_raw, val_results{ei,2}.mean_err_raw, val_results{ei,3}.mean_err_raw);
end
fprintf('---------------------------------------------------------------------\n\n');

fprintf('=====================================================================\n');
fprintf(' SUMMARY: RMS Optical Radian Residuals\n');
fprintf('=====================================================================\n');
fprintf('%-22s  %12s  %12s  %12s\n', 'Experiment', 'Center', 'Left', 'Right');
fprintf('---------------------------------------------------------------------\n');
for ei = 1:n_exp
    fprintf('%-22s  ', exp_names{ei});
    for si = 1:3
        fprintf('DH=%.1e/DV=%.1e  ', val_results{ei,si}.rms_DH, val_results{ei,si}.rms_DV);
    end
    fprintf('\n');
end
fprintf('---------------------------------------------------------------------\n\n');

%% Parameter comparison
fprintf('=====================================================================\n');
fprintf(' PARAMETER COMPARISON\n');
fprintf('=====================================================================\n');
param_names = {'LIR theta(1)', 'LIR phi(2)', 'LIR y(4)', 'LIR z(5)', ...
               'XGalvo phi(7)', 'XGalvo k(26)', 'YGalvo k(27)'};
param_idx = [1, 2, 4, 5, 7, 26, 27];

fprintf('%-16s  %14s  %14s  %14s  %14s\n', 'Parameter', 'Nominal', ...
    'Left-cal', 'Right-cal', 'Center-cal');
fprintf('------------------------------------------------------------------------\n');
for k = 1:length(param_idx)
    i = param_idx(k);
    fprintf('%-16s  %+14.6e  %+14.6e  %+14.6e  %+14.6e\n', param_names{k}, ...
        params_init(i), cal_params{1}(i), cal_params{2}(i), cal_params{3}(i));
end
fprintf('------------------------------------------------------------------------\n\n');

%% Plot 1: Mean error bar chart (corrected space)
fig1 = figure('Position', [100 100 900 400], 'Visible', 'off');
mean_err_mat = zeros(n_exp, 3);
for ei = 1:n_exp
    for si = 1:3
        mean_err_mat(ei, si) = val_results{ei, si}.mean_err;
    end
end
b = bar(mean_err_mat');
set(gca, 'XTickLabel', scan_names, 'FontSize', 12);
ylabel('Mean DAC Error (corrected space)');
title('Cross-Position Calibration - Mean Error');
legend(exp_names, 'Location', 'northwest', 'FontSize', 9);
grid on;
exportgraphics(fig1, fullfile(img_dir, 'mean_error_bar.png'), 'Resolution', 150);
fprintf('Saved: mean_error_bar.png\n');

%% Plot 2: Max error bar chart
fig2 = figure('Position', [100 100 900 400], 'Visible', 'off');
max_err_mat = zeros(n_exp, 3);
for ei = 1:n_exp
    for si = 1:3
        max_err_mat(ei, si) = val_results{ei, si}.max_err;
    end
end
bar(max_err_mat');
set(gca, 'XTickLabel', scan_names, 'FontSize', 12);
ylabel('Max DAC Error (corrected space)');
title('Cross-Position Calibration - Max Error');
legend(exp_names, 'Location', 'northwest', 'FontSize', 9);
grid on;
exportgraphics(fig2, fullfile(img_dir, 'max_error_bar.png'), 'Resolution', 150);
fprintf('Saved: max_error_bar.png\n');

%% Plot 3: Error histograms per experiment
for ei = 1:n_exp
    fig = figure('Position', [100 100 1000 350], 'Visible', 'off');
    for si = 1:3
        subplot(1, 3, si);
        histogram(val_results{ei, si}.pt_err, 30, 'FaceAlpha', 0.7);
        xlabel('DAC Error');
        ylabel('Count');
        title(sprintf('%s (mean=%.2f)', scan_names{si}, val_results{ei,si}.mean_err));
        grid on;
    end
    sgtitle(sprintf('%s - Error Distribution', exp_names{ei}), 'FontSize', 14);
    fname = sprintf('histogram_%s.png', lower(strrep(exp_names{ei}, '-', '_')));
    exportgraphics(fig, fullfile(img_dir, fname), 'Resolution', 150);
    fprintf('Saved: %s\n', fname);
end

%% Plot 4: Spatial residual quiver plots (one figure per experiment)
for ei = 1:n_exp
    fig = figure('Position', [100 100 1200 400], 'Visible', 'off');
    for si = 1:3
        subplot(1, 3, si);
        xy = pts{si}(:, 1:2);
        quiver(xy(:,1), xy(:,2), ...
            val_results{ei,si}.resid_dac(:,1), val_results{ei,si}.resid_dac(:,2), 1);
        xlabel('X (in)');
        ylabel('Y (in)');
        title(sprintf('%s (mean=%.2f)', scan_names{si}, val_results{ei,si}.mean_err));
        axis equal; grid on;
    end
    sgtitle(sprintf('%s - Spatial Residuals', exp_names{ei}), 'FontSize', 14);
    fname = sprintf('quiver_%s.png', lower(strrep(exp_names{ei}, '-', '_')));
    exportgraphics(fig, fullfile(img_dir, fname), 'Resolution', 150);
    fprintf('Saved: %s\n', fname);
end

%% Plot 5: Linearization lookup table comparison
fig5 = figure('Position', [100 100 1000 500], 'Visible', 'off');
H_angles_mech = meshgrid_x(1,:) * dac2mech;

subplot(2, 2, 1);
plot(H_angles_mech, cal_lookup_x{1}(1,:), 'b-', 'LineWidth', 1.5); hold on;
plot(H_angles_mech, cal_lookup_x{2}(1,:), 'r-', 'LineWidth', 1.5);
plot(H_angles_mech, cal_lookup_x{3}(1,:), 'k--', 'LineWidth', 1.5);
xlabel('H Angle (mech deg)');
ylabel('Lookup X (DAC)');
title('H Linearization Correction');
legend('Left-cal', 'Right-cal', 'Center-cal', 'Location', 'best');
grid on;

V_angles_mech = meshgrid_y(:,1) * dac2mech;

subplot(2, 2, 2);
plot(V_angles_mech, cal_lookup_y{1}(:,1), 'b-', 'LineWidth', 1.5); hold on;
plot(V_angles_mech, cal_lookup_y{2}(:,1), 'r-', 'LineWidth', 1.5);
plot(V_angles_mech, cal_lookup_y{3}(:,1), 'k--', 'LineWidth', 1.5);
xlabel('V Angle (mech deg)');
ylabel('Lookup Y (DAC)');
title('V Linearization Correction');
legend('Left-cal', 'Right-cal', 'Center-cal', 'Location', 'best');
grid on;

% Difference between left/right cal and center baseline
subplot(2, 2, 3);
plot(H_angles_mech, cal_lookup_x{1}(1,:) - cal_lookup_x{3}(1,:), 'b-', 'LineWidth', 1.5); hold on;
plot(H_angles_mech, cal_lookup_x{2}(1,:) - cal_lookup_x{3}(1,:), 'r-', 'LineWidth', 1.5);
xlabel('H Angle (mech deg)');
ylabel('Delta Lookup X (DAC)');
title('H Correction Difference vs Center');
legend('Left-cal', 'Right-cal', 'Location', 'best');
grid on;

subplot(2, 2, 4);
plot(V_angles_mech, cal_lookup_y{1}(:,1) - cal_lookup_y{3}(:,1), 'b-', 'LineWidth', 1.5); hold on;
plot(V_angles_mech, cal_lookup_y{2}(:,1) - cal_lookup_y{3}(:,1), 'r-', 'LineWidth', 1.5);
xlabel('V Angle (mech deg)');
ylabel('Delta Lookup Y (DAC)');
title('V Correction Difference vs Center');
legend('Left-cal', 'Right-cal', 'Location', 'best');
grid on;

sgtitle('Linearization Lookup Table Comparison', 'FontSize', 14);
exportgraphics(fig5, fullfile(img_dir, 'lookup_comparison.png'), 'Resolution', 150);
fprintf('Saved: lookup_comparison.png\n');

%% Plot 6: Cross-validation summary heatmap
fig6 = figure('Position', [100 100 700 500], 'Visible', 'off');
imagesc(mean_err_mat);
colorbar;
set(gca, 'XTick', 1:3, 'XTickLabel', scan_names, ...
    'YTick', 1:3, 'YTickLabel', exp_names, 'FontSize', 11);
title('Mean DAC Error Heatmap (corrected space)');
% Add text annotations
for ei = 1:n_exp
    for si = 1:3
        text(si, ei, sprintf('%.2f', mean_err_mat(ei,si)), ...
            'HorizontalAlignment', 'center', 'FontSize', 12, 'FontWeight', 'bold');
    end
end
exportgraphics(fig6, fullfile(img_dir, 'error_heatmap.png'), 'Resolution', 150);
fprintf('Saved: error_heatmap.png\n');

fprintf('\nDone. All figures saved to: %s\n', img_dir);

%% Save workspace for report generation
save(fullfile(script_dir, 'experiment_results.mat'), ...
    'val_results', 'cal_params', 'cal_lookup_x', 'cal_lookup_y', ...
    'cal_R', 'cal_T', 'cal_mean_err', 'lin_ok', 'exp_names', ...
    'scan_names', 'mean_err_mat', 'max_err_mat', 'params_init', ...
    'params_solved', 'num_cycles', 'cal_type');
fprintf('Saved workspace to experiment_results.mat\n');


%% ========================================================================
%  LOCAL FUNCTIONS
%  ========================================================================

function return_struct = iter_lin_local(cal_type, num_cycles, target_array, ...
    meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, init_modelparams_vec)
% ITER_LIN_LOCAL - Iterative linearization (adapted from reference iter_lin.m)
%
% Adapted to use functional.solve_projection instead of MEX.
% Interactive pauses and figure windows removed for batch operation.

% Linearization constants (from reference)
Polyfit_order = 9;
buttpoint_lower  = -11.0;  % mech degrees
buttpoint_upper  =  11.0;
low_fit_edge_lower = -9.0;
low_fit_edge_upper =  9.0;
low_order_ends = 2;
H_min_margin = -12.5;
H_max_margin = +12.5;
V_min_margin = -12.5;
V_max_margin = +12.5;
cycle_threshold = 4;
low_order_whole = 4;

% Parse target array: [X, Y, Z, dacH, dacV]
xyz_t      = target_array(:, 1:3);
Hangles_ls = target_array(:, 4);
Vangles_ls = target_array(:, 5);
num_targets = size(target_array, 1);

lookup_x = lookup_x_init;
lookup_y = lookup_y_init;

Hangle_dacs = meshgrid_x(1, :);
Hangle_mechdegrees = Hangle_dacs * 15 / 32767;
Hnum_angles = length(Hangle_mechdegrees);

Vangle_dacs = (meshgrid_y(:, 1))';
Vangle_mechdegrees = Vangle_dacs * 15 / 32767;
Vnum_angles = length(Vangle_mechdegrees);

mean_error_final = Inf;

for cycle = 1:num_cycles
    fprintf('  Cycle %d/%d: ', cycle, num_cycles);

    % Apply inverse non-linearity correction
    Hsteer_dacs = Hangles_ls - interp2(meshgrid_x, meshgrid_y, ...
        lookup_x, Hangles_ls, Vangles_ls, 'linear');
    Vsteer_dacs = Vangles_ls - interp2(meshgrid_x, meshgrid_y, ...
        lookup_y, Hangles_ls, Vangles_ls, 'linear');
    steer_dacs = [Hsteer_dacs, Vsteer_dacs];

    % Run calibration solver
    [params_final, R_final, T_final, mean_error_final] = functional.calibrate_joint(...
        init_modelparams_vec, cal_type, {steer_dacs}, {xyz_t});

    rot_matrix = R_final{1};
    offset_vector = T_final{1};

    fprintf('mean_err=%.4f, ', mean_error_final);

    % Transform points to projector frame
    xyz_p = (offset_vector + rot_matrix * xyz_t')';

    % Forward project using solved params
    [dacs_arr, flag] = functional.solve_projection(params_final, xyz_p, 4, false);
    if flag.value ~= 0
        error('solve_projection failed in cycle %d: %s', cycle, flag.desc);
    end

    Hangles_ls_comp = dacs_arr(:, 1);
    Vangles_ls_comp = dacs_arr(:, 2);

    % Convert to mechanical degrees
    Hcomp_mech = Hangles_ls_comp * 15 / 32767;
    Vcomp_mech = Vangles_ls_comp * 15 / 32767;
    Hsteer_mech = Hsteer_dacs * 15 / 32767;
    Vsteer_mech = Vsteer_dacs * 15 / 32767;

    % Convert to optical radians (for output)
    Hcomp = Hcomp_mech * 2 * pi / 180;
    Vcomp = Vcomp_mech * 2 * pi / 180;
    Hmeas = Hsteer_mech * 2 * pi / 180;
    Vmeas = Vsteer_mech * 2 * pi / 180;

    % Angular residuals in mechanical degrees
    DH = Hsteer_mech - Hcomp_mech;
    DV = Vsteer_mech - Vcomp_mech;
    HdH_arr = [Hsteer_mech, DH];
    VdV_arr = [Vsteer_mech, DV];

    fprintf('rms_DH=%.4f rms_DV=%.4f mech deg\n', rms(DH), rms(DV));

    % Check angular coverage
    H_min = min(HdH_arr(:,1));
    H_max = max(HdH_arr(:,1));
    V_min = min(VdV_arr(:,1));
    V_max = max(VdV_arr(:,1));

    if (H_min > H_min_margin) || (H_max < H_max_margin) || ...
       (V_min > V_min_margin) || (V_max < V_max_margin)
        warning('Insufficient angular coverage: H=[%.1f,%.1f] V=[%.1f,%.1f]. Using low-order fit only.', ...
            H_min, H_max, V_min, V_max);
        % Force low-order fit for all cycles when coverage is insufficient
        use_low_order_only = true;
    else
        use_low_order_only = false;
    end

    % Compose lower/upper subarrays for low order fits
    HdH_lower = HdH_arr(HdH_arr(:,1) < low_fit_edge_lower, :);
    HdH_upper = HdH_arr(HdH_arr(:,1) > low_fit_edge_upper, :);
    VdV_lower = VdV_arr(VdV_arr(:,1) < low_fit_edge_lower, :);
    VdV_upper = VdV_arr(VdV_arr(:,1) > low_fit_edge_upper, :);

    % Polynomial fits
    warning('off', 'all');
    p_whole_H = polyfit(HdH_arr(:,1), HdH_arr(:,2), Polyfit_order);
    second_p_whole_H = polyfit(HdH_arr(:,1), HdH_arr(:,2), low_order_whole);
    p_whole_V = polyfit(VdV_arr(:,1), VdV_arr(:,2), Polyfit_order);
    second_p_whole_V = polyfit(VdV_arr(:,1), VdV_arr(:,2), low_order_whole);
    warning('on', 'all');

    % Low order fits for edges (may be empty if insufficient coverage)
    if ~isempty(HdH_lower) && size(HdH_lower,1) > low_order_ends
        p_lower_H = polyfit(HdH_lower(:,1), HdH_lower(:,2), low_order_ends);
    else
        p_lower_H = [0, 0, 0];  % fallback: zero correction
    end
    if ~isempty(HdH_upper) && size(HdH_upper,1) > low_order_ends
        p_upper_H = polyfit(HdH_upper(:,1), HdH_upper(:,2), low_order_ends);
    else
        p_upper_H = [0, 0, 0];
    end
    if ~isempty(VdV_lower) && size(VdV_lower,1) > low_order_ends
        p_lower_V = polyfit(VdV_lower(:,1), VdV_lower(:,2), low_order_ends);
    else
        p_lower_V = [0, 0, 0];
    end
    if ~isempty(VdV_upper) && size(VdV_upper,1) > low_order_ends
        p_upper_V = polyfit(VdV_upper(:,1), VdV_upper(:,2), low_order_ends);
    else
        p_upper_V = [0, 0, 0];
    end

    % Compose fitting vectors
    fit_dH = zeros(1, Hnum_angles);
    for ii = 1:Hnum_angles
        if use_low_order_only || cycle > cycle_threshold
            fit_dH(ii) = polyval(second_p_whole_H, Hangle_mechdegrees(ii));
        else
            if Hangle_mechdegrees(ii) <= buttpoint_lower
                fit_dH(ii) = polyval(p_lower_H, Hangle_mechdegrees(ii));
            elseif Hangle_mechdegrees(ii) <= buttpoint_upper
                fit_dH(ii) = polyval(p_whole_H, Hangle_mechdegrees(ii));
            else
                fit_dH(ii) = polyval(p_upper_H, Hangle_mechdegrees(ii));
            end
        end
    end

    fit_dV = zeros(1, Vnum_angles);
    for kk = 1:Vnum_angles
        if use_low_order_only || cycle > cycle_threshold
            fit_dV(kk) = polyval(second_p_whole_V, Vangle_mechdegrees(kk));
        else
            if Vangle_mechdegrees(kk) <= buttpoint_lower
                fit_dV(kk) = polyval(p_lower_V, Vangle_mechdegrees(kk));
            elseif Vangle_mechdegrees(kk) <= buttpoint_upper
                fit_dV(kk) = polyval(p_whole_V, Vangle_mechdegrees(kk));
            else
                fit_dV(kk) = polyval(p_upper_V, Vangle_mechdegrees(kk));
            end
        end
    end

    % Convert to DACs and update lookup tables
    fit_dH_dacs = fit_dH * 32767 / 15;
    fit_dV_dacs = fit_dV * 32767 / 15;

    xraw_new = lookup_x(1, :) + fit_dH_dacs;
    ycolumn_new = lookup_y(:, 1) + fit_dV_dacs(:);

    lookup_x = repmat(xraw_new, Hnum_angles, 1);
    lookup_y = repmat(ycolumn_new, 1, Vnum_angles);
end

% Compose return struct
return_struct.lookup_x = lookup_x;
return_struct.lookup_y = lookup_y;
return_struct.Hcomp = Hcomp;
return_struct.Vcomp = Vcomp;
return_struct.Hmeas = Hmeas;
return_struct.Vmeas = Vmeas;
return_struct.xyz_t = xyz_t;
return_struct.xyz_p = xyz_p;
return_struct.final_transform = [rot_matrix; offset_vector'];
return_struct.rot_matrix = rot_matrix;
return_struct.offset_vector = offset_vector;
return_struct.final_modelparams_vec = params_final;
return_struct.mean_error = mean_error_final;
return_struct.OKflag = 1;
end


function params = create_nominal_params()
% CREATE_NOMINAL_PARAMS - Create 41-element parameter vector with nominal values
params = zeros(1, 41);

% inputRay
params(1) = 0;        % theta
params(2) = pi/2;     % phi
params(3:5) = [0, 0, 0];

% xGalvo
params(6) = 0;
params(7) = pi;
params(8:10) = [1.1938/sqrt(2), -1.1938/sqrt(2), 0];
params(26) = -8.0e-06;  % k (rad/count)

% yGalvo
params(11) = 0;
params(12) = pi/2;
params(13:15) = [0, 15.500756, -0.710099];
params(27) = -8.0e-06;  % k (rad/count)

% xMirror
params(16) = 3/4*pi;
params(17) = pi/2;
params(18:20) = [0, 0, 0];

% yMirror
params(21) = 3/2*pi;
params(22) = deg2rad(53.5);
params(23:25) = [0, 14.5411115, 0];

% Cubic correction terms (zero)
params(36:41) = 0;
end
