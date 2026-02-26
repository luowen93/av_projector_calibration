% run_multiview_experiments.m
%
% Multi-view iterative linearization and calibration experiments.
%
% By pooling residuals from multiple scan positions, the polynomial fitting
% strategy gains full angular coverage (H: [-14.2, 14.2]) even when
% individual off-axis scans have insufficient range.
%
% Experiments (16 total):
%   Multi-view (4):  MV-CLR (Center+Left+Right), MV-LR (Left+Right)
%   Leave-one-out (6): LOO-noCenter, LOO-noLeft, LOO-noRight
%   Single-view baselines (6): SV-center, SV-left, SV-right
%   Each with arkdir (3 params) and ark (5 params) cal_types.
%
% Validation: Every experiment is validated on ALL 3 scans using the same
% protocol as run_experiments.m (inverse_fit → register → forward project).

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

% Load meshgrid from existing solved fitting
fit_folder = 'data/16567/Solved_Fitting';
meshgrid_x = utils.rd_dlm_a(fullfile(fit_folder, 'meshgrid_x.txt')).arr;
meshgrid_y = utils.rd_dlm_a(fullfile(fit_folder, 'meshgrid_y.txt')).arr;

% Initial model parameters (nominal)
params_init = create_nominal_params();

% Conversion constants
dac2mech = 15 / 32767;
dac2optrad = 2 * 15 * pi / 180 / 32767;

errorthres = 1e-6;
num_cycles = 10;

fprintf('\n=== Multi-View Calibration Experiments ===\n');
fprintf('Unit: 16567 | Cycles: %d\n', num_cycles);
fprintf('Initial params: nominal (same for all experiments)\n\n');

%% Check angular coverage of each scan
fprintf('--- Angular Coverage (mechanical degrees) ---\n');
for i = 1:3
    H_mech = dacs_raw{i}(:,1) * dac2mech;
    V_mech = dacs_raw{i}(:,2) * dac2mech;
    fprintf('  %s: H=[%.1f, %.1f]  V=[%.1f, %.1f]\n', ...
        scan_names{i}, min(H_mech), max(H_mech), min(V_mech), max(V_mech));
end
fprintf('  Required: |H|>=12.5, |V|>=12.5 for composed polynomial fitting\n\n');

%% Define all 16 experiments
experiments = define_experiments();
n_exp = length(experiments);
fprintf('Defined %d experiments\n\n', n_exp);

%% Storage for results
val_results   = cell(n_exp, 3);   % {exp, scan} -> struct
cal_params    = cell(1, n_exp);
cal_lookup_x  = cell(1, n_exp);
cal_lookup_y  = cell(1, n_exp);
cal_R         = cell(1, n_exp);   % cell of cell arrays (one R per training scan)
cal_T         = cell(1, n_exp);   % cell of cell arrays (one T per training scan)
cal_mean_err  = zeros(1, n_exp);
cal_converge  = cell(1, n_exp);   % convergence history per experiment
cal_elapsed   = zeros(1, n_exp);
lin_ok        = true(1, n_exp);

%% Run all experiments
for ei = 1:n_exp
    exp = experiments(ei);
    fprintf('================================================================\n');
    fprintf(' EXPERIMENT %d/%d: %s\n', ei, n_exp, exp.name);
    fprintf('  Training scans: %s | cal_type: %s\n', ...
        strjoin(scan_names(exp.train_idx), '+'), exp.cal_type);
    fprintf('================================================================\n\n');

    % Build target arrays for training scans
    target_arrays = cell(1, length(exp.train_idx));
    for k = 1:length(exp.train_idx)
        si = exp.train_idx(k);
        target_arrays{k} = [pts{si}, dacs_raw{si}];
    end

    n_train_pts = sum(cellfun(@(x) size(x,1), target_arrays));
    fprintf('Running iterative linearization (%d scans, %d total targets, %d cycles)...\n', ...
        length(exp.train_idx), n_train_pts, num_cycles);

    tic;
    try
        lin_result = iter_lin_multiview(exp.cal_type, num_cycles, target_arrays, ...
            meshgrid_x, meshgrid_y, zeros(size(meshgrid_x)), zeros(size(meshgrid_y)), params_init);
        cal_params{ei}   = lin_result.final_modelparams_vec;
        cal_lookup_x{ei} = lin_result.lookup_x;
        cal_lookup_y{ei} = lin_result.lookup_y;
        cal_R{ei}        = lin_result.rot_matrices;
        cal_T{ei}        = lin_result.offset_vectors;
        cal_mean_err(ei) = lin_result.mean_error;
        cal_converge{ei} = lin_result.convergence;
        fprintf('Succeeded. Final mean DAC error: %.4f\n', cal_mean_err(ei));
    catch ME
        fprintf('FAILED: %s\n', ME.message);
        fprintf('  at %s line %d\n', ME.stack(1).name, ME.stack(1).line);
        lin_ok(ei) = false;
        % Initialize with NaN so validation can detect failure
        cal_params{ei} = params_init;
        cal_lookup_x{ei} = zeros(size(meshgrid_x));
        cal_lookup_y{ei} = zeros(size(meshgrid_y));
        cal_R{ei} = {};
        cal_T{ei} = {};
        cal_mean_err(ei) = NaN;
        cal_converge{ei} = NaN;
    end
    cal_elapsed(ei) = toc;
    fprintf('Elapsed: %.1f sec\n\n', cal_elapsed(ei));
end

%% Validate all experiments on all scans
fprintf('================================================================\n');
fprintf(' VALIDATION: All experiments on all scans\n');
fprintf('================================================================\n\n');

for ei = 1:n_exp
    if ~lin_ok(ei)
        fprintf('--- %s --- SKIPPED (calibration failed)\n\n', experiments(ei).name);
        continue;
    end

    fprintf('--- %s ---\n', experiments(ei).name);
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
exp_names_list = {experiments.name};

fprintf('=====================================================================\n');
fprintf(' SUMMARY: Mean Corrected DAC Error\n');
fprintf('=====================================================================\n');
fprintf('%-24s  %10s  %10s  %10s  %10s\n', 'Experiment', 'Center', 'Left', 'Right', 'All-Mean');
fprintf('---------------------------------------------------------------------\n');
for ei = 1:n_exp
    if ~lin_ok(ei), continue; end
    all_mean = mean([val_results{ei,1}.mean_err, val_results{ei,2}.mean_err, val_results{ei,3}.mean_err]);
    fprintf('%-24s  %10.2f  %10.2f  %10.2f  %10.2f\n', experiments(ei).name, ...
        val_results{ei,1}.mean_err, val_results{ei,2}.mean_err, val_results{ei,3}.mean_err, all_mean);
end
fprintf('---------------------------------------------------------------------\n\n');

fprintf('=====================================================================\n');
fprintf(' SUMMARY: Max Corrected DAC Error\n');
fprintf('=====================================================================\n');
fprintf('%-24s  %10s  %10s  %10s\n', 'Experiment', 'Center', 'Left', 'Right');
fprintf('---------------------------------------------------------------------\n');
for ei = 1:n_exp
    if ~lin_ok(ei), continue; end
    fprintf('%-24s  %10.2f  %10.2f  %10.2f\n', experiments(ei).name, ...
        val_results{ei,1}.max_err, val_results{ei,2}.max_err, val_results{ei,3}.max_err);
end
fprintf('---------------------------------------------------------------------\n\n');

%% Parameter comparison table
fprintf('=====================================================================\n');
fprintf(' PARAMETER COMPARISON (arkdir experiments)\n');
fprintf('=====================================================================\n');
param_names = {'LIR theta(1)', 'LIR phi(2)', 'LIR y(4)', 'LIR z(5)', ...
               'XGalvo phi(7)', 'XGalvo k(26)', 'YGalvo k(27)'};
param_idx = [1, 2, 4, 5, 7, 26, 27];

% Show arkdir experiments
arkdir_mask = cellfun(@(x) strcmp(x, 'arkdir'), {experiments.cal_type});
arkdir_indices = find(arkdir_mask & lin_ok);

fprintf('%-16s  %14s', 'Parameter', 'Nominal');
for ei = arkdir_indices
    fprintf('  %14s', experiments(ei).name);
end
fprintf('\n');
fprintf('%s\n', repmat('-', 1, 16 + 16 + 16*length(arkdir_indices)));
for k = 1:length(param_idx)
    pidx = param_idx(k);
    fprintf('%-16s  %+14.6e', param_names{k}, params_init(pidx));
    for ei = arkdir_indices
        fprintf('  %+14.6e', cal_params{ei}(pidx));
    end
    fprintf('\n');
end
fprintf('\n');

%% Plots

% --- Plot 1: Mean error bar chart (all experiments) ---
fig1 = figure('Position', [100 100 1400 500], 'Visible', 'off');
mean_err_mat = NaN(n_exp, 3);
for ei = 1:n_exp
    if ~lin_ok(ei), continue; end
    for si = 1:3
        mean_err_mat(ei, si) = val_results{ei, si}.mean_err;
    end
end

% Group by category for cleaner visualization
bar(mean_err_mat, 'grouped');
set(gca, 'XTick', 1:n_exp, 'XTickLabel', exp_names_list, ...
    'XTickLabelRotation', 45, 'FontSize', 9);
ylabel('Mean DAC Error (corrected space)');
title('Multi-View vs Single-View Calibration - Mean Error');
legend(scan_names, 'Location', 'northwest');
grid on;
exportgraphics(fig1, fullfile(img_dir, 'mv_mean_error_bar.png'), 'Resolution', 150);
fprintf('Saved: mv_mean_error_bar.png\n');

% --- Plot 2: All-scan mean error comparison (grouped by cal_type) ---
fig2 = figure('Position', [100 100 1200 500], 'Visible', 'off');
all_scan_mean = nanmean(mean_err_mat, 2);

% Separate arkdir and ark
arkdir_mask = cellfun(@(x) strcmp(x, 'arkdir'), {experiments.cal_type});
ark_mask    = cellfun(@(x) strcmp(x, 'ark'), {experiments.cal_type});

subplot(1, 2, 1);
arkdir_idx = find(arkdir_mask);
barh(all_scan_mean(arkdir_idx));
set(gca, 'YTick', 1:length(arkdir_idx), 'YTickLabel', exp_names_list(arkdir_idx), 'FontSize', 10);
xlabel('Mean DAC Error (avg over all 3 scans)');
title('arkdir (3 params)');
grid on;

subplot(1, 2, 2);
ark_idx = find(ark_mask);
barh(all_scan_mean(ark_idx));
set(gca, 'YTick', 1:length(ark_idx), 'YTickLabel', exp_names_list(ark_idx), 'FontSize', 10);
xlabel('Mean DAC Error (avg over all 3 scans)');
title('ark (5 params)');
grid on;

sgtitle('Overall Mean Error by Experiment', 'FontSize', 14);
exportgraphics(fig2, fullfile(img_dir, 'mv_overall_mean_bar.png'), 'Resolution', 150);
fprintf('Saved: mv_overall_mean_bar.png\n');

% --- Plot 3: Convergence curves ---
fig3 = figure('Position', [100 100 1200 500], 'Visible', 'off');

subplot(1, 2, 1);
hold on;
for ei = find(arkdir_mask)
    if lin_ok(ei) && length(cal_converge{ei}) > 1
        plot(1:length(cal_converge{ei}), cal_converge{ei}, '-o', ...
            'LineWidth', 1.5, 'MarkerSize', 4, 'DisplayName', experiments(ei).name);
    end
end
xlabel('Cycle');
ylabel('Mean DAC Error');
title('Convergence - arkdir');
legend('Location', 'northeast', 'FontSize', 8);
grid on;

subplot(1, 2, 2);
hold on;
for ei = find(ark_mask)
    if lin_ok(ei) && length(cal_converge{ei}) > 1
        plot(1:length(cal_converge{ei}), cal_converge{ei}, '-o', ...
            'LineWidth', 1.5, 'MarkerSize', 4, 'DisplayName', experiments(ei).name);
    end
end
xlabel('Cycle');
ylabel('Mean DAC Error');
title('Convergence - ark');
legend('Location', 'northeast', 'FontSize', 8);
grid on;

sgtitle('Iterative Linearization Convergence', 'FontSize', 14);
exportgraphics(fig3, fullfile(img_dir, 'mv_convergence.png'), 'Resolution', 150);
fprintf('Saved: mv_convergence.png\n');

% --- Plot 4: Error heatmap (all experiments x all scans) ---
fig4 = figure('Position', [100 100 900 800], 'Visible', 'off');
imagesc(mean_err_mat);
colorbar;
set(gca, 'XTick', 1:3, 'XTickLabel', scan_names, ...
    'YTick', 1:n_exp, 'YTickLabel', exp_names_list, 'FontSize', 9);
title('Mean DAC Error Heatmap (corrected space)');
for ei = 1:n_exp
    for si = 1:3
        if ~isnan(mean_err_mat(ei, si))
            text(si, ei, sprintf('%.1f', mean_err_mat(ei,si)), ...
                'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold');
        end
    end
end
exportgraphics(fig4, fullfile(img_dir, 'mv_error_heatmap.png'), 'Resolution', 150);
fprintf('Saved: mv_error_heatmap.png\n');

% --- Plot 5: LOO held-out error comparison ---
fig5 = figure('Position', [100 100 900 400], 'Visible', 'off');
loo_mask = cellfun(@(x) strcmp(x, 'LOO'), {experiments.category});
loo_idx = find(loo_mask);
loo_names = exp_names_list(loo_idx);
loo_heldout_err = zeros(1, length(loo_idx));
loo_train_err   = zeros(1, length(loo_idx));
for k = 1:length(loo_idx)
    ei = loo_idx(k);
    if ~lin_ok(ei), continue; end
    ho = experiments(ei).heldout;
    loo_heldout_err(k) = val_results{ei, ho}.mean_err;
    train_errs = [];
    for ti = experiments(ei).train_idx
        train_errs(end+1) = val_results{ei, ti}.mean_err;
    end
    loo_train_err(k) = mean(train_errs);
end

bar_data = [loo_train_err; loo_heldout_err]';
bar(bar_data);
set(gca, 'XTick', 1:length(loo_idx), 'XTickLabel', loo_names, ...
    'XTickLabelRotation', 30, 'FontSize', 10);
ylabel('Mean DAC Error');
title('Leave-One-Out: Training vs Held-Out Error');
legend({'Training (avg)', 'Held-out'}, 'Location', 'northwest');
grid on;
exportgraphics(fig5, fullfile(img_dir, 'mv_loo_bar.png'), 'Resolution', 150);
fprintf('Saved: mv_loo_bar.png\n');

% --- Plot 6: Lookup table comparison (MV-CLR vs SV baselines, arkdir) ---
fig6 = figure('Position', [100 100 1100 550], 'Visible', 'off');
H_angles_mech = meshgrid_x(1,:) * dac2mech;
V_angles_mech = meshgrid_y(:,1) * dac2mech;

% Find specific experiments for comparison
mv_clr_arkdir = find_experiment(experiments, 'MV-CLR-arkdir');
sv_center_arkdir = find_experiment(experiments, 'SV-center-arkdir');
sv_left_arkdir = find_experiment(experiments, 'SV-left-arkdir');
sv_right_arkdir = find_experiment(experiments, 'SV-right-arkdir');

compare_idx = [mv_clr_arkdir, sv_center_arkdir, sv_left_arkdir, sv_right_arkdir];
compare_names = exp_names_list(compare_idx);
colors = {'b', 'k', 'r', [0 0.6 0]};
styles = {'-', '--', '-.', ':'};

subplot(2, 2, 1);
hold on;
for k = 1:length(compare_idx)
    ci = compare_idx(k);
    if lin_ok(ci)
        plot(H_angles_mech, cal_lookup_x{ci}(1,:), styles{k}, ...
            'Color', colors{k}, 'LineWidth', 1.5, 'DisplayName', compare_names{k});
    end
end
xlabel('H Angle (mech deg)');
ylabel('Lookup X (DAC)');
title('H Linearization Correction');
legend('Location', 'best', 'FontSize', 8);
grid on;

subplot(2, 2, 2);
hold on;
for k = 1:length(compare_idx)
    ci = compare_idx(k);
    if lin_ok(ci)
        plot(V_angles_mech, cal_lookup_y{ci}(:,1), styles{k}, ...
            'Color', colors{k}, 'LineWidth', 1.5, 'DisplayName', compare_names{k});
    end
end
xlabel('V Angle (mech deg)');
ylabel('Lookup Y (DAC)');
title('V Linearization Correction');
legend('Location', 'best', 'FontSize', 8);
grid on;

% Difference from MV-CLR
if lin_ok(mv_clr_arkdir)
    subplot(2, 2, 3);
    hold on;
    for k = 2:length(compare_idx)
        ci = compare_idx(k);
        if lin_ok(ci)
            plot(H_angles_mech, cal_lookup_x{ci}(1,:) - cal_lookup_x{mv_clr_arkdir}(1,:), ...
                styles{k}, 'Color', colors{k}, 'LineWidth', 1.5, 'DisplayName', compare_names{k});
        end
    end
    xlabel('H Angle (mech deg)');
    ylabel('Delta Lookup X (DAC)');
    title('H Correction Difference vs MV-CLR');
    legend('Location', 'best', 'FontSize', 8);
    grid on;

    subplot(2, 2, 4);
    hold on;
    for k = 2:length(compare_idx)
        ci = compare_idx(k);
        if lin_ok(ci)
            plot(V_angles_mech, cal_lookup_y{ci}(:,1) - cal_lookup_y{mv_clr_arkdir}(:,1), ...
                styles{k}, 'Color', colors{k}, 'LineWidth', 1.5, 'DisplayName', compare_names{k});
        end
    end
    xlabel('V Angle (mech deg)');
    ylabel('Delta Lookup Y (DAC)');
    title('V Correction Difference vs MV-CLR');
    legend('Location', 'best', 'FontSize', 8);
    grid on;
end

sgtitle('Lookup Table Comparison: Multi-View vs Single-View (arkdir)', 'FontSize', 14);
exportgraphics(fig6, fullfile(img_dir, 'mv_lookup_comparison.png'), 'Resolution', 150);
fprintf('Saved: mv_lookup_comparison.png\n');

%% Print MV vs SV comparison summary
fprintf('=====================================================================\n');
fprintf(' MV vs SV COMPARISON: Mean Error Across All Validation Scans\n');
fprintf('=====================================================================\n');
fprintf('%-24s  %10s  %10s  %10s  %10s  %8s\n', ...
    'Experiment', 'Center', 'Left', 'Right', 'All-Mean', 'cal_type');
fprintf('---------------------------------------------------------------------\n');
% Sort by category: MV first, then LOO, then SV
for cat = {'MV', 'LOO', 'SV'}
    cat_mask = cellfun(@(x) strcmp(x, cat{1}), {experiments.category});
    for ei = find(cat_mask)
        if ~lin_ok(ei), continue; end
        all_mean = mean([val_results{ei,1}.mean_err, val_results{ei,2}.mean_err, val_results{ei,3}.mean_err]);
        fprintf('%-24s  %10.2f  %10.2f  %10.2f  %10.2f  %8s\n', experiments(ei).name, ...
            val_results{ei,1}.mean_err, val_results{ei,2}.mean_err, ...
            val_results{ei,3}.mean_err, all_mean, experiments(ei).cal_type);
    end
end
fprintf('---------------------------------------------------------------------\n\n');

%% Angular coverage analysis
fprintf('=====================================================================\n');
fprintf(' ANGULAR COVERAGE: Pooled vs Individual\n');
fprintf('=====================================================================\n');
for ei = 1:n_exp
    if ~lin_ok(ei), continue; end
    train_H = [];
    train_V = [];
    for ti = experiments(ei).train_idx
        train_H = [train_H; dacs_raw{ti}(:,1) * dac2mech];
        train_V = [train_V; dacs_raw{ti}(:,2) * dac2mech];
    end
    h_full = (min(train_H) <= -12.5) && (max(train_H) >= 12.5);
    v_full = (min(train_V) <= -12.5) && (max(train_V) >= 12.5);
    fprintf('  %-24s  H=[%+6.1f, %+6.1f]  V=[%+6.1f, %+6.1f]  %s\n', ...
        experiments(ei).name, min(train_H), max(train_H), min(train_V), max(train_V), ...
        ternary(h_full && v_full, 'FULL', 'PARTIAL'));
end
fprintf('\n');

%% Save workspace
save(fullfile(script_dir, 'multiview_experiment_results.mat'), ...
    'val_results', 'cal_params', 'cal_lookup_x', 'cal_lookup_y', ...
    'cal_R', 'cal_T', 'cal_mean_err', 'cal_converge', 'cal_elapsed', ...
    'lin_ok', 'experiments', 'scan_names', 'mean_err_mat', ...
    'params_init', 'num_cycles');
fprintf('Saved workspace to multiview_experiment_results.mat\n');

fprintf('\nDone. Total elapsed: %.1f sec\n', sum(cal_elapsed));
fprintf('All figures saved to: %s\n', img_dir);


%% ========================================================================
%  LOCAL FUNCTIONS
%  ========================================================================

function return_struct = iter_lin_multiview(cal_type, num_cycles, target_arrays, ...
    meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, init_modelparams_vec)
% ITER_LIN_MULTIVIEW - Multi-view iterative linearization
%
% Like iter_lin_local but accepts multiple datasets (cell array of Mx5
% target arrays). Each cycle: inverse-fit ALL datasets with shared lookup
% tables, pass cell arrays to calibrate_joint (shared params, per-dataset
% R/T), forward-project each dataset, POOL all residuals, fit polynomial,
% update lookup tables.
%
% Inputs:
%   cal_type             - calibration type string ('arkdir', 'ark', etc.)
%   num_cycles           - number of linearization iterations
%   target_arrays        - cell array of Mx5 matrices [X Y Z dacH dacV]
%   meshgrid_x/y         - 2D meshgrid arrays for lookup interpolation
%   lookup_x/y_init      - initial lookup tables (typically zeros)
%   init_modelparams_vec - 41-element initial parameter vector
%
% Outputs:
%   return_struct with fields:
%     .lookup_x, .lookup_y    - final lookup tables
%     .final_modelparams_vec  - solved 41-element params
%     .rot_matrices           - cell array of 3x3 R per dataset
%     .offset_vectors         - cell array of 3x1 T per dataset
%     .mean_error             - final mean DAC error (all datasets)
%     .convergence            - mean error per cycle

% Linearization constants (from reference iter_lin.m)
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

n_datasets = length(target_arrays);

% Parse each target array
xyz_t_all      = cell(1, n_datasets);
Hangles_ls_all = cell(1, n_datasets);
Vangles_ls_all = cell(1, n_datasets);
for d = 1:n_datasets
    xyz_t_all{d}      = target_arrays{d}(:, 1:3);
    Hangles_ls_all{d} = target_arrays{d}(:, 4);
    Vangles_ls_all{d} = target_arrays{d}(:, 5);
end

lookup_x = lookup_x_init;
lookup_y = lookup_y_init;

Hangle_dacs = meshgrid_x(1, :);
Hangle_mechdegrees = Hangle_dacs * 15 / 32767;
Hnum_angles = length(Hangle_mechdegrees);

Vangle_dacs = (meshgrid_y(:, 1))';
Vangle_mechdegrees = Vangle_dacs * 15 / 32767;
Vnum_angles = length(Vangle_mechdegrees);

convergence = zeros(1, num_cycles);

for cycle = 1:num_cycles
    fprintf('  Cycle %d/%d: ', cycle, num_cycles);

    % === Step 1: Inverse-fit ALL datasets with shared lookup tables ===
    steer_dacs_all = cell(1, n_datasets);
    for d = 1:n_datasets
        Hsteer = Hangles_ls_all{d} - interp2(meshgrid_x, meshgrid_y, ...
            lookup_x, Hangles_ls_all{d}, Vangles_ls_all{d}, 'linear');
        Vsteer = Vangles_ls_all{d} - interp2(meshgrid_x, meshgrid_y, ...
            lookup_y, Hangles_ls_all{d}, Vangles_ls_all{d}, 'linear');
        steer_dacs_all{d} = [Hsteer, Vsteer];
    end

    % === Step 2: Joint calibration (shared params, per-dataset R/T) ===
    [params_final, R_final, T_final, mean_error_final] = functional.calibrate_joint(...
        init_modelparams_vec, cal_type, steer_dacs_all, xyz_t_all);

    convergence(cycle) = mean_error_final;
    fprintf('mean_err=%.4f, ', mean_error_final);

    % === Step 3: Forward project each dataset with its own R/T ===
    HdH_pooled = [];
    VdV_pooled = [];

    for d = 1:n_datasets
        rot_matrix = R_final{d};
        offset_vector = T_final{d};

        % Transform points to projector frame
        xyz_p = (offset_vector + rot_matrix * xyz_t_all{d}')';

        % Forward project using solved params
        [dacs_arr, flag] = functional.solve_projection(params_final, xyz_p, 4, false);
        if flag.value ~= 0
            error('solve_projection failed in cycle %d dataset %d: %s', cycle, d, flag.desc);
        end

        Hangles_comp = dacs_arr(:, 1);
        Vangles_comp = dacs_arr(:, 2);

        % Convert to mechanical degrees
        Hcomp_mech  = Hangles_comp * 15 / 32767;
        Vcomp_mech  = Vangles_comp * 15 / 32767;
        Hsteer_mech = steer_dacs_all{d}(:,1) * 15 / 32767;
        Vsteer_mech = steer_dacs_all{d}(:,2) * 15 / 32767;

        % Angular residuals in mechanical degrees
        DH = Hsteer_mech - Hcomp_mech;
        DV = Vsteer_mech - Vcomp_mech;

        % Pool residuals from all datasets
        HdH_pooled = [HdH_pooled; Hsteer_mech, DH];
        VdV_pooled = [VdV_pooled; Vsteer_mech, DV];
    end

    fprintf('rms_DH=%.4f rms_DV=%.4f mech deg (%d pooled pts)\n', ...
        rms(HdH_pooled(:,2)), rms(VdV_pooled(:,2)), size(HdH_pooled,1));

    % === Step 4: Check angular coverage of POOLED data ===
    H_min = min(HdH_pooled(:,1));
    H_max = max(HdH_pooled(:,1));
    V_min = min(VdV_pooled(:,1));
    V_max = max(VdV_pooled(:,1));

    if (H_min > H_min_margin) || (H_max < H_max_margin) || ...
       (V_min > V_min_margin) || (V_max < V_max_margin)
        warning('Insufficient angular coverage: H=[%.1f,%.1f] V=[%.1f,%.1f]. Using low-order fit only.', ...
            H_min, H_max, V_min, V_max);
        use_low_order_only = true;
    else
        use_low_order_only = false;
    end

    % === Step 5: Polynomial fitting on pooled residuals ===
    HdH_lower = HdH_pooled(HdH_pooled(:,1) < low_fit_edge_lower, :);
    HdH_upper = HdH_pooled(HdH_pooled(:,1) > low_fit_edge_upper, :);
    VdV_lower = VdV_pooled(VdV_pooled(:,1) < low_fit_edge_lower, :);
    VdV_upper = VdV_pooled(VdV_pooled(:,1) > low_fit_edge_upper, :);

    warning('off', 'all');
    p_whole_H = polyfit(HdH_pooled(:,1), HdH_pooled(:,2), Polyfit_order);
    second_p_whole_H = polyfit(HdH_pooled(:,1), HdH_pooled(:,2), low_order_whole);
    p_whole_V = polyfit(VdV_pooled(:,1), VdV_pooled(:,2), Polyfit_order);
    second_p_whole_V = polyfit(VdV_pooled(:,1), VdV_pooled(:,2), low_order_whole);
    warning('on', 'all');

    % Low order fits for edges
    if ~isempty(HdH_lower) && size(HdH_lower,1) > low_order_ends
        p_lower_H = polyfit(HdH_lower(:,1), HdH_lower(:,2), low_order_ends);
    else
        p_lower_H = [0, 0, 0];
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
return_struct.final_modelparams_vec = params_final;
return_struct.rot_matrices = R_final;
return_struct.offset_vectors = T_final;
return_struct.mean_error = mean_error_final;
return_struct.convergence = convergence;
end


function experiments = define_experiments()
% DEFINE_EXPERIMENTS - Define all 16 multi-view experiments

experiments = struct('name', {}, 'train_idx', {}, 'cal_type', {}, ...
    'category', {}, 'heldout', {});

idx = 0;

% Multi-view experiments (4)
idx = idx + 1;
experiments(idx).name = 'MV-CLR-arkdir';
experiments(idx).train_idx = [1, 2, 3];
experiments(idx).cal_type = 'arkdir';
experiments(idx).category = 'MV';
experiments(idx).heldout = 0;

idx = idx + 1;
experiments(idx).name = 'MV-CLR-ark';
experiments(idx).train_idx = [1, 2, 3];
experiments(idx).cal_type = 'ark';
experiments(idx).category = 'MV';
experiments(idx).heldout = 0;

idx = idx + 1;
experiments(idx).name = 'MV-LR-arkdir';
experiments(idx).train_idx = [2, 3];
experiments(idx).cal_type = 'arkdir';
experiments(idx).category = 'MV';
experiments(idx).heldout = 0;

idx = idx + 1;
experiments(idx).name = 'MV-LR-ark';
experiments(idx).train_idx = [2, 3];
experiments(idx).cal_type = 'ark';
experiments(idx).category = 'MV';
experiments(idx).heldout = 0;

% Leave-one-out experiments (6)
idx = idx + 1;
experiments(idx).name = 'LOO-noCenter-arkdir';
experiments(idx).train_idx = [2, 3];
experiments(idx).cal_type = 'arkdir';
experiments(idx).category = 'LOO';
experiments(idx).heldout = 1;

idx = idx + 1;
experiments(idx).name = 'LOO-noCenter-ark';
experiments(idx).train_idx = [2, 3];
experiments(idx).cal_type = 'ark';
experiments(idx).category = 'LOO';
experiments(idx).heldout = 1;

idx = idx + 1;
experiments(idx).name = 'LOO-noLeft-arkdir';
experiments(idx).train_idx = [1, 3];
experiments(idx).cal_type = 'arkdir';
experiments(idx).category = 'LOO';
experiments(idx).heldout = 2;

idx = idx + 1;
experiments(idx).name = 'LOO-noLeft-ark';
experiments(idx).train_idx = [1, 3];
experiments(idx).cal_type = 'ark';
experiments(idx).category = 'LOO';
experiments(idx).heldout = 2;

idx = idx + 1;
experiments(idx).name = 'LOO-noRight-arkdir';
experiments(idx).train_idx = [1, 2];
experiments(idx).cal_type = 'arkdir';
experiments(idx).category = 'LOO';
experiments(idx).heldout = 3;

idx = idx + 1;
experiments(idx).name = 'LOO-noRight-ark';
experiments(idx).train_idx = [1, 2];
experiments(idx).cal_type = 'ark';
experiments(idx).category = 'LOO';
experiments(idx).heldout = 3;

% Single-view baselines (6)
idx = idx + 1;
experiments(idx).name = 'SV-center-arkdir';
experiments(idx).train_idx = 1;
experiments(idx).cal_type = 'arkdir';
experiments(idx).category = 'SV';
experiments(idx).heldout = 0;

idx = idx + 1;
experiments(idx).name = 'SV-center-ark';
experiments(idx).train_idx = 1;
experiments(idx).cal_type = 'ark';
experiments(idx).category = 'SV';
experiments(idx).heldout = 0;

idx = idx + 1;
experiments(idx).name = 'SV-left-arkdir';
experiments(idx).train_idx = 2;
experiments(idx).cal_type = 'arkdir';
experiments(idx).category = 'SV';
experiments(idx).heldout = 0;

idx = idx + 1;
experiments(idx).name = 'SV-left-ark';
experiments(idx).train_idx = 2;
experiments(idx).cal_type = 'ark';
experiments(idx).category = 'SV';
experiments(idx).heldout = 0;

idx = idx + 1;
experiments(idx).name = 'SV-right-arkdir';
experiments(idx).train_idx = 3;
experiments(idx).cal_type = 'arkdir';
experiments(idx).category = 'SV';
experiments(idx).heldout = 0;

idx = idx + 1;
experiments(idx).name = 'SV-right-ark';
experiments(idx).train_idx = 3;
experiments(idx).cal_type = 'ark';
experiments(idx).category = 'SV';
experiments(idx).heldout = 0;
end


function idx = find_experiment(experiments, name)
% FIND_EXPERIMENT - Find experiment index by name
idx = find(strcmp({experiments.name}, name), 1);
if isempty(idx)
    error('Experiment "%s" not found', name);
end
end


function result = ternary(condition, true_val, false_val)
% TERNARY - Inline conditional
if condition
    result = true_val;
else
    result = false_val;
end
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
