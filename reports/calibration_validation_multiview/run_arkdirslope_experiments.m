% run_arkdirslope_experiments.m
%
% Add SV-center-arkdirslope and MV-CLR-arkdirslope experiments to the
% existing multiview analysis. Loads previous results, runs 2 new
% experiments, validates on all 3 scans, merges, and saves.

clear; clc; close all;

%% Setup paths
[script_dir, ~, ~] = fileparts(mfilename('fullpath'));
proj_root = fullfile(script_dir, '..', '..');
addpath(proj_root);
cd(proj_root);

img_dir = fullfile(script_dir, 'images');

%% Load existing results
fprintf('Loading existing results...\n');
prev = load(fullfile(script_dir, 'multiview_experiment_results.mat'));
fprintf('Loaded %d existing experiments\n\n', length(prev.experiments));

%% Load data (same as original)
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

fit_folder = 'data/16567/Solved_Fitting';
meshgrid_x = utils.rd_dlm_a(fullfile(fit_folder, 'meshgrid_x.txt')).arr;
meshgrid_y = utils.rd_dlm_a(fullfile(fit_folder, 'meshgrid_y.txt')).arr;

params_init = prev.params_init;
dac2optrad = 2 * 15 * pi / 180 / 32767;
dac2mech = 15 / 32767;
errorthres = 1e-6;
num_cycles = prev.num_cycles;

%% Define new experiments
new_experiments = struct('name', {}, 'train_idx', {}, 'cal_type', {}, ...
    'category', {}, 'heldout', {});

new_experiments(1).name = 'SV-center-arkdirslope';
new_experiments(1).train_idx = 1;
new_experiments(1).cal_type = 'arkdirslope';
new_experiments(1).category = 'SV';
new_experiments(1).heldout = 0;

new_experiments(2).name = 'MV-CLR-arkdirslope';
new_experiments(2).train_idx = [1, 2, 3];
new_experiments(2).cal_type = 'arkdirslope';
new_experiments(2).category = 'MV';
new_experiments(2).heldout = 0;

n_new = length(new_experiments);

%% Storage
new_cal_params    = cell(1, n_new);
new_cal_lookup_x  = cell(1, n_new);
new_cal_lookup_y  = cell(1, n_new);
new_cal_R         = cell(1, n_new);
new_cal_T         = cell(1, n_new);
new_cal_mean_err  = zeros(1, n_new);
new_cal_converge  = cell(1, n_new);
new_cal_elapsed   = zeros(1, n_new);
new_lin_ok        = true(1, n_new);
new_val_results   = cell(n_new, 3);

%% Run new experiments
for ei = 1:n_new
    exp = new_experiments(ei);
    fprintf('================================================================\n');
    fprintf(' NEW EXPERIMENT %d/%d: %s\n', ei, n_new, exp.name);
    fprintf('  Training scans: %s | cal_type: %s\n', ...
        strjoin(scan_names(exp.train_idx), '+'), exp.cal_type);
    fprintf('================================================================\n\n');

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
        new_cal_params{ei}   = lin_result.final_modelparams_vec;
        new_cal_lookup_x{ei} = lin_result.lookup_x;
        new_cal_lookup_y{ei} = lin_result.lookup_y;
        new_cal_R{ei}        = lin_result.rot_matrices;
        new_cal_T{ei}        = lin_result.offset_vectors;
        new_cal_mean_err(ei) = lin_result.mean_error;
        new_cal_converge{ei} = lin_result.convergence;
        fprintf('Succeeded. Final mean DAC error: %.4f\n', new_cal_mean_err(ei));
    catch ME
        fprintf('FAILED: %s\n', ME.message);
        fprintf('  at %s line %d\n', ME.stack(1).name, ME.stack(1).line);
        new_lin_ok(ei) = false;
        new_cal_params{ei} = params_init;
        new_cal_lookup_x{ei} = zeros(size(meshgrid_x));
        new_cal_lookup_y{ei} = zeros(size(meshgrid_y));
        new_cal_R{ei} = {};
        new_cal_T{ei} = {};
        new_cal_mean_err(ei) = NaN;
        new_cal_converge{ei} = NaN;
    end
    new_cal_elapsed(ei) = toc;
    fprintf('Elapsed: %.1f sec\n\n', new_cal_elapsed(ei));
end

%% Validate new experiments on all scans
fprintf('================================================================\n');
fprintf(' VALIDATION: New experiments on all scans\n');
fprintf('================================================================\n\n');

for ei = 1:n_new
    if ~new_lin_ok(ei)
        fprintf('--- %s --- SKIPPED (failed)\n\n', new_experiments(ei).name);
        continue;
    end

    fprintf('--- %s ---\n', new_experiments(ei).name);
    p  = new_cal_params{ei};
    lx = new_cal_lookup_x{ei};
    ly = new_cal_lookup_y{ei};

    for si = 1:3
        H_corr = dacs_raw{si}(:,1) - interp2(meshgrid_x, meshgrid_y, lx, ...
            dacs_raw{si}(:,1), dacs_raw{si}(:,2), 'linear');
        V_corr = dacs_raw{si}(:,2) - interp2(meshgrid_x, meshgrid_y, ly, ...
            dacs_raw{si}(:,1), dacs_raw{si}(:,2), 'linear');
        dacs_corr = [H_corr, V_corr];

        [R_val, T_val, reg_rms] = functional.register(dacs_corr, pts{si}, p, errorthres);

        xyz_p = (R_val * pts{si}' + T_val)';
        [model_dacs, ~] = functional.solve_projection(p, xyz_p, 4, false);

        resid_dac = dacs_corr - model_dacs;
        pt_err = sqrt(sum(resid_dac.^2, 2));

        DH_optrad = resid_dac(:,1) * dac2optrad;
        DV_optrad = resid_dac(:,2) * dac2optrad;

        model_dacs_fitted = model_dacs;
        model_dacs_fitted(:,1) = model_dacs(:,1) + interp2(meshgrid_x, meshgrid_y, lx, ...
            model_dacs(:,1), model_dacs(:,2), 'linear');
        model_dacs_fitted(:,2) = model_dacs(:,2) + interp2(meshgrid_x, meshgrid_y, ly, ...
            model_dacs(:,1), model_dacs(:,2), 'linear');
        resid_raw = dacs_raw{si} - model_dacs_fitted;
        pt_err_raw = sqrt(sum(resid_raw.^2, 2));

        r = struct();
        r.R = R_val; r.T = T_val; r.reg_rms = reg_rms;
        r.resid_dac = resid_dac; r.pt_err = pt_err;
        r.mean_err = mean(pt_err); r.max_err = max(pt_err); r.med_err = median(pt_err);
        r.rms_DH = rms(DH_optrad); r.rms_DV = rms(DV_optrad);
        r.max_DH = max(abs(DH_optrad)); r.max_DV = max(abs(DV_optrad));
        r.DH_optrad = DH_optrad; r.DV_optrad = DV_optrad;
        r.resid_raw = resid_raw;
        r.mean_err_raw = mean(pt_err_raw); r.max_err_raw = max(pt_err_raw);
        new_val_results{ei, si} = r;

        fprintf('  %s: mean=%.2f max=%.2f DAC (corr), mean=%.2f DAC (raw)\n', ...
            scan_names{si}, r.mean_err, r.max_err, r.mean_err_raw);
    end
    fprintf('\n');
end

%% Merge with existing results
n_prev = length(prev.experiments);
n_total = n_prev + n_new;

experiments = prev.experiments;
for ei = 1:n_new
    experiments(n_prev + ei) = new_experiments(ei);
end

cal_params   = [prev.cal_params,   new_cal_params];
cal_lookup_x = [prev.cal_lookup_x, new_cal_lookup_x];
cal_lookup_y = [prev.cal_lookup_y, new_cal_lookup_y];
cal_R        = [prev.cal_R,        new_cal_R];
cal_T        = [prev.cal_T,        new_cal_T];
cal_mean_err = [prev.cal_mean_err, new_cal_mean_err];
cal_converge = [prev.cal_converge, new_cal_converge];
cal_elapsed  = [prev.cal_elapsed,  new_cal_elapsed];
lin_ok       = [prev.lin_ok,       new_lin_ok];

val_results = cell(n_total, 3);
val_results(1:n_prev, :) = prev.val_results;
val_results(n_prev+1:n_total, :) = new_val_results;

% Rebuild mean_err_mat
mean_err_mat = NaN(n_total, 3);
for ei = 1:n_total
    if lin_ok(ei)
        for si = 1:3
            mean_err_mat(ei, si) = val_results{ei, si}.mean_err;
        end
    end
end

params_init = prev.params_init;
num_cycles = prev.num_cycles;

%% Print full summary
fprintf('=====================================================================\n');
fprintf(' FULL SUMMARY: Mean Corrected DAC Error (all %d experiments)\n', n_total);
fprintf('=====================================================================\n');
fprintf('%-26s  %10s  %10s  %10s  %10s\n', 'Experiment', 'Center', 'Left', 'Right', 'All-Mean');
fprintf('---------------------------------------------------------------------\n');
for ei = 1:n_total
    if ~lin_ok(ei), continue; end
    all_mean = mean(mean_err_mat(ei, :), 'omitnan');
    fprintf('%-26s  %10.2f  %10.2f  %10.2f  %10.2f\n', experiments(ei).name, ...
        mean_err_mat(ei, 1), mean_err_mat(ei, 2), mean_err_mat(ei, 3), all_mean);
end
fprintf('---------------------------------------------------------------------\n\n');

%% Print parameter comparison for arkdirslope vs arkdir
fprintf('=====================================================================\n');
fprintf(' PARAMETER COMPARISON: arkdirslope vs arkdir\n');
fprintf('=====================================================================\n');
param_names_cmp = {'LIR theta(1)', 'LIR phi(2)', 'XGalvo phi(7)', 'XGalvo k(26)', 'YGalvo k(27)'};
param_idx_cmp = [1, 2, 7, 26, 27];

% Find specific experiments
cmp_names = {'MV-CLR-arkdir', 'MV-CLR-arkdirslope', 'SV-center-arkdir', 'SV-center-arkdirslope'};
cmp_idx = zeros(1, length(cmp_names));
for k = 1:length(cmp_names)
    idx = find(strcmp({experiments.name}, cmp_names{k}), 1);
    if ~isempty(idx), cmp_idx(k) = idx; end
end

fprintf('%-16s  %14s', 'Parameter', 'Nominal');
for k = 1:length(cmp_names)
    fprintf('  %20s', cmp_names{k});
end
fprintf('\n');
fprintf('%s\n', repmat('-', 1, 16 + 16 + 22*length(cmp_names)));
for k = 1:length(param_idx_cmp)
    pidx = param_idx_cmp(k);
    fprintf('%-16s  %+14.6e', param_names_cmp{k}, params_init(pidx));
    for ci = 1:length(cmp_idx)
        if cmp_idx(ci) > 0 && lin_ok(cmp_idx(ci))
            fprintf('  %+20.6e', cal_params{cmp_idx(ci)}(pidx));
        else
            fprintf('  %20s', 'N/A');
        end
    end
    fprintf('\n');
end
fprintf('\n');

%% Regenerate plots

% --- Plot 1: Mean error bar chart (all experiments) ---
fig1 = figure('Position', [100 100 1600 500], 'Visible', 'off');
exp_names_list = {experiments.name};
bar(mean_err_mat, 'grouped');
set(gca, 'XTick', 1:n_total, 'XTickLabel', exp_names_list, ...
    'XTickLabelRotation', 45, 'FontSize', 8);
ylabel('Mean DAC Error (corrected space)');
title('All Calibration Experiments - Mean Error');
legend(scan_names, 'Location', 'northwest');
grid on;
exportgraphics(fig1, fullfile(img_dir, 'mv_mean_error_bar.png'), 'Resolution', 150);
fprintf('Saved: mv_mean_error_bar.png\n');

% --- Plot 2: Overall mean error (grouped by cal_type) ---
fig2 = figure('Position', [100 100 1400 600], 'Visible', 'off');
all_scan_mean = mean(mean_err_mat, 2, 'omitnan');

arkdir_mask = cellfun(@(x) strcmp(x, 'arkdir'), {experiments.cal_type});
ark_mask    = cellfun(@(x) strcmp(x, 'ark'), {experiments.cal_type});
arkdirslope_mask = cellfun(@(x) strcmp(x, 'arkdirslope'), {experiments.cal_type});

subplot(1, 3, 1);
idx = find(arkdir_mask);
barh(all_scan_mean(idx));
set(gca, 'YTick', 1:length(idx), 'YTickLabel', exp_names_list(idx), 'FontSize', 9);
xlabel('Mean DAC Error'); title('arkdir (3 params)'); grid on;

subplot(1, 3, 2);
idx = find(ark_mask);
barh(all_scan_mean(idx));
set(gca, 'YTick', 1:length(idx), 'YTickLabel', exp_names_list(idx), 'FontSize', 9);
xlabel('Mean DAC Error'); title('ark (5 params)'); grid on;

subplot(1, 3, 3);
idx = find(arkdirslope_mask);
barh(all_scan_mean(idx));
set(gca, 'YTick', 1:length(idx), 'YTickLabel', exp_names_list(idx), 'FontSize', 9);
xlabel('Mean DAC Error'); title('arkdirslope (5 params)'); grid on;

sgtitle('Overall Mean Error by Experiment and Cal Type', 'FontSize', 14);
exportgraphics(fig2, fullfile(img_dir, 'mv_overall_mean_bar.png'), 'Resolution', 150);
fprintf('Saved: mv_overall_mean_bar.png\n');

% --- Plot 3: Convergence curves (include new experiments) ---
fig3 = figure('Position', [100 100 1400 500], 'Visible', 'off');

subplot(1, 3, 1);
hold on;
for ei = find(arkdir_mask)
    if lin_ok(ei) && length(cal_converge{ei}) > 1
        plot(1:length(cal_converge{ei}), cal_converge{ei}, '-o', ...
            'LineWidth', 1.5, 'MarkerSize', 4, 'DisplayName', experiments(ei).name);
    end
end
xlabel('Cycle'); ylabel('Mean DAC Error'); title('Convergence - arkdir');
legend('Location', 'northeast', 'FontSize', 7); grid on;

subplot(1, 3, 2);
hold on;
for ei = find(ark_mask)
    if lin_ok(ei) && length(cal_converge{ei}) > 1
        plot(1:length(cal_converge{ei}), cal_converge{ei}, '-o', ...
            'LineWidth', 1.5, 'MarkerSize', 4, 'DisplayName', experiments(ei).name);
    end
end
xlabel('Cycle'); ylabel('Mean DAC Error'); title('Convergence - ark');
legend('Location', 'northeast', 'FontSize', 7); grid on;

subplot(1, 3, 3);
hold on;
for ei = find(arkdirslope_mask)
    if lin_ok(ei) && length(cal_converge{ei}) > 1
        plot(1:length(cal_converge{ei}), cal_converge{ei}, '-o', ...
            'LineWidth', 1.5, 'MarkerSize', 4, 'DisplayName', experiments(ei).name);
    end
end
xlabel('Cycle'); ylabel('Mean DAC Error'); title('Convergence - arkdirslope');
legend('Location', 'northeast', 'FontSize', 7); grid on;

sgtitle('Iterative Linearization Convergence', 'FontSize', 14);
exportgraphics(fig3, fullfile(img_dir, 'mv_convergence.png'), 'Resolution', 150);
fprintf('Saved: mv_convergence.png\n');

% --- Plot 4: Error heatmap (all experiments) ---
fig4 = figure('Position', [100 100 900 900], 'Visible', 'off');
imagesc(mean_err_mat);
colorbar;
set(gca, 'XTick', 1:3, 'XTickLabel', scan_names, ...
    'YTick', 1:n_total, 'YTickLabel', exp_names_list, 'FontSize', 8);
title('Mean DAC Error Heatmap (corrected space)');
for ei = 1:n_total
    for si = 1:3
        if ~isnan(mean_err_mat(ei, si))
            text(si, ei, sprintf('%.1f', mean_err_mat(ei,si)), ...
                'HorizontalAlignment', 'center', 'FontSize', 7, 'FontWeight', 'bold');
        end
    end
end
exportgraphics(fig4, fullfile(img_dir, 'mv_error_heatmap.png'), 'Resolution', 150);
fprintf('Saved: mv_error_heatmap.png\n');

% --- Plot 5: LOO bar chart (unchanged, replot from data) ---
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

% --- Plot 6: Lookup table comparison (add arkdirslope) ---
fig6 = figure('Position', [100 100 1100 550], 'Visible', 'off');
H_angles_mech = meshgrid_x(1,:) * dac2mech;
V_angles_mech = meshgrid_y(:,1) * dac2mech;

cmp_plot_names = {'MV-CLR-arkdir', 'SV-center-arkdir', 'MV-CLR-arkdirslope', 'SV-center-arkdirslope'};
cmp_plot_idx = zeros(1, length(cmp_plot_names));
for k = 1:length(cmp_plot_names)
    idx = find(strcmp({experiments.name}, cmp_plot_names{k}), 1);
    if ~isempty(idx), cmp_plot_idx(k) = idx; end
end
colors = {'b', 'k', [0.8 0.2 0], [0 0.6 0]};
styles = {'-', '--', '-', '--'};

subplot(2, 2, 1); hold on;
for k = 1:length(cmp_plot_idx)
    ci = cmp_plot_idx(k);
    if ci > 0 && lin_ok(ci)
        plot(H_angles_mech, cal_lookup_x{ci}(1,:), styles{k}, ...
            'Color', colors{k}, 'LineWidth', 1.5, 'DisplayName', cmp_plot_names{k});
    end
end
xlabel('H Angle (mech deg)'); ylabel('Lookup X (DAC)');
title('H Linearization Correction'); legend('Location', 'best', 'FontSize', 7); grid on;

subplot(2, 2, 2); hold on;
for k = 1:length(cmp_plot_idx)
    ci = cmp_plot_idx(k);
    if ci > 0 && lin_ok(ci)
        plot(V_angles_mech, cal_lookup_y{ci}(:,1), styles{k}, ...
            'Color', colors{k}, 'LineWidth', 1.5, 'DisplayName', cmp_plot_names{k});
    end
end
xlabel('V Angle (mech deg)'); ylabel('Lookup Y (DAC)');
title('V Linearization Correction'); legend('Location', 'best', 'FontSize', 7); grid on;

% Difference vs MV-CLR-arkdir
mv_clr_arkdir = find(strcmp({experiments.name}, 'MV-CLR-arkdir'), 1);
if ~isempty(mv_clr_arkdir) && lin_ok(mv_clr_arkdir)
    subplot(2, 2, 3); hold on;
    for k = 2:length(cmp_plot_idx)
        ci = cmp_plot_idx(k);
        if ci > 0 && lin_ok(ci)
            plot(H_angles_mech, cal_lookup_x{ci}(1,:) - cal_lookup_x{mv_clr_arkdir}(1,:), ...
                styles{k}, 'Color', colors{k}, 'LineWidth', 1.5, 'DisplayName', cmp_plot_names{k});
        end
    end
    xlabel('H Angle (mech deg)'); ylabel('Delta Lookup X (DAC)');
    title('H Correction Diff vs MV-CLR-arkdir'); legend('Location', 'best', 'FontSize', 7); grid on;

    subplot(2, 2, 4); hold on;
    for k = 2:length(cmp_plot_idx)
        ci = cmp_plot_idx(k);
        if ci > 0 && lin_ok(ci)
            plot(V_angles_mech, cal_lookup_y{ci}(:,1) - cal_lookup_y{mv_clr_arkdir}(:,1), ...
                styles{k}, 'Color', colors{k}, 'LineWidth', 1.5, 'DisplayName', cmp_plot_names{k});
        end
    end
    xlabel('V Angle (mech deg)'); ylabel('Delta Lookup Y (DAC)');
    title('V Correction Diff vs MV-CLR-arkdir'); legend('Location', 'best', 'FontSize', 7); grid on;
end

sgtitle('Lookup Table Comparison: arkdir vs arkdirslope', 'FontSize', 14);
exportgraphics(fig6, fullfile(img_dir, 'mv_lookup_comparison.png'), 'Resolution', 150);
fprintf('Saved: mv_lookup_comparison.png\n');

%% Save updated workspace
save(fullfile(script_dir, 'multiview_experiment_results.mat'), ...
    'val_results', 'cal_params', 'cal_lookup_x', 'cal_lookup_y', ...
    'cal_R', 'cal_T', 'cal_mean_err', 'cal_converge', 'cal_elapsed', ...
    'lin_ok', 'experiments', 'scan_names', 'mean_err_mat', ...
    'params_init', 'num_cycles');
fprintf('\nSaved updated workspace (%d total experiments)\n', n_total);

%% Export best arkdirslope results
export_arkdirslope(experiments, cal_params, cal_lookup_x, cal_lookup_y, ...
    meshgrid_x, meshgrid_y, lin_ok);

%% Generate report
generate_report(script_dir, experiments, val_results, cal_params, cal_converge, ...
    cal_elapsed, lin_ok, mean_err_mat, scan_names, params_init, num_cycles, ...
    dacs_raw, dac2mech);

fprintf('\nDone. Total new experiment time: %.1f sec\n', sum(new_cal_elapsed));


%% ========================================================================
%  LOCAL FUNCTIONS
%  ========================================================================

function return_struct = iter_lin_multiview(cal_type, num_cycles, target_arrays, ...
    meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, init_modelparams_vec)
% Same as in run_multiview_experiments.m

Polyfit_order = 9;
buttpoint_lower  = -11.0;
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

    steer_dacs_all = cell(1, n_datasets);
    for d = 1:n_datasets
        Hsteer = Hangles_ls_all{d} - interp2(meshgrid_x, meshgrid_y, ...
            lookup_x, Hangles_ls_all{d}, Vangles_ls_all{d}, 'linear');
        Vsteer = Vangles_ls_all{d} - interp2(meshgrid_x, meshgrid_y, ...
            lookup_y, Hangles_ls_all{d}, Vangles_ls_all{d}, 'linear');
        steer_dacs_all{d} = [Hsteer, Vsteer];
    end

    [params_final, R_final, T_final, mean_error_final] = functional.calibrate_joint(...
        init_modelparams_vec, cal_type, steer_dacs_all, xyz_t_all);

    convergence(cycle) = mean_error_final;
    fprintf('mean_err=%.4f, ', mean_error_final);

    HdH_pooled = [];
    VdV_pooled = [];

    for d = 1:n_datasets
        rot_matrix = R_final{d};
        offset_vector = T_final{d};
        xyz_p = (offset_vector + rot_matrix * xyz_t_all{d}')';

        [dacs_arr, flag] = functional.solve_projection(params_final, xyz_p, 4, false);
        if flag.value ~= 0
            error('solve_projection failed in cycle %d dataset %d: %s', cycle, d, flag.desc);
        end

        Hangles_comp = dacs_arr(:, 1);
        Vangles_comp = dacs_arr(:, 2);

        Hcomp_mech  = Hangles_comp * 15 / 32767;
        Vcomp_mech  = Vangles_comp * 15 / 32767;
        Hsteer_mech = steer_dacs_all{d}(:,1) * 15 / 32767;
        Vsteer_mech = steer_dacs_all{d}(:,2) * 15 / 32767;

        DH = Hsteer_mech - Hcomp_mech;
        DV = Vsteer_mech - Vcomp_mech;

        HdH_pooled = [HdH_pooled; Hsteer_mech, DH];
        VdV_pooled = [VdV_pooled; Vsteer_mech, DV];
    end

    fprintf('rms_DH=%.4f rms_DV=%.4f mech deg (%d pooled pts)\n', ...
        rms(HdH_pooled(:,2)), rms(VdV_pooled(:,2)), size(HdH_pooled,1));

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

    fit_dH_dacs = fit_dH * 32767 / 15;
    fit_dV_dacs = fit_dV * 32767 / 15;

    xraw_new = lookup_x(1, :) + fit_dH_dacs;
    ycolumn_new = lookup_y(:, 1) + fit_dV_dacs(:);

    lookup_x = repmat(xraw_new, Hnum_angles, 1);
    lookup_y = repmat(ycolumn_new, 1, Vnum_angles);
end

return_struct.lookup_x = lookup_x;
return_struct.lookup_y = lookup_y;
return_struct.final_modelparams_vec = params_final;
return_struct.rot_matrices = R_final;
return_struct.offset_vectors = T_final;
return_struct.mean_error = mean_error_final;
return_struct.convergence = convergence;
end


function export_arkdirslope(experiments, cal_params, cal_lookup_x, cal_lookup_y, ...
    meshgrid_x, meshgrid_y, lin_ok)
% Export MV-CLR-arkdirslope and SV-center-arkdirslope

param_names = {
    'LaserInputRayThetaRadians'
    'LaserInputRayPhiRadians'
    'LaserInputRayXMM'
    'LaserInputRayYMM'
    'LaserInputRayZMM'
    'XGalvoAxisThetaRadians'
    'XGalvoAxisPhiRadians'
    'XGalvoAxisPointX'
    'XGalvoAxisPointY'
    'XGalvoAxisPointZ'
    'YGalvoAxisThetaRadians'
    'YGalvoAxisPhiRadians'
    'YGalvoAxisPointX'
    'YGalvoAxisPointZ'
    'XMirrorNormalThetaRadians'
    'XMirrorNormalPhiRadians'
    'XMirrorNormalPointX'
    'XMirrorNormalPointY'
    'XMirrorNormalPointZ'
    'YMirrorNormalThetaRadians'
    'YMirrorNormalPhiRadians'
    'YMirrorNormalPhiRadians'
    'YMirrorNormalPointX'
    'YMirrorNormalPointY'
    'YMirrorNormalPointZ'
    'XGalvoRadiansPerCount'
    'YGalvoRadiansPerCount'
    'WindowIndexOfRefraction'
    'WindowThicknessInches'
    'WindowFace1NormalPointZInches'
    'WindowNormalThetaRadians'
    'WindowNormalPhiRadians'
    'WindowNormalPointX'
    'WindowNormalPointY'
    'WindowNormalPointZ'
    'XCubicFitP1'
    'XCubicFitP2'
    'XCubicFitP3'
    'YCubicFitP1'
    'YCubicFitP2'
    'YCubicFitP3'
};

export_pairs = {
    'MV-CLR-arkdirslope',    'outputs/MV-CLR-arkdirslope_16567';
    'SV-center-arkdirslope', 'outputs/SV-CLR-arkdirslope_16567';
};

for ep = 1:size(export_pairs, 1)
    exp_name = export_pairs{ep, 1};
    out_dir  = export_pairs{ep, 2};
    idx = find(strcmp({experiments.name}, exp_name), 1);
    if isempty(idx) || ~lin_ok(idx)
        fprintf('Skipping export of %s (not found or failed)\n', exp_name);
        continue;
    end

    if ~exist(out_dir, 'dir'), mkdir(out_dir); end
    p  = cal_params{idx};
    lx = cal_lookup_x{idx};
    ly = cal_lookup_y{idx};

    % Ensure CubicFitP1 = 1.0
    p(36) = 1.0;
    p(39) = 1.0;

    fprintf('Exporting %s to %s\n', exp_name, out_dir);

    fid = fopen(fullfile(out_dir, 'modelparameters_solved.txt'), 'w');
    for i = 1:41
        fprintf(fid, '%s %.10f\n', param_names{i}, p(i));
    end
    fclose(fid);

    dlmwrite(fullfile(out_dir, 'lookup_x.txt'), lx, 'delimiter', '\t', 'precision', '%.10f');
    dlmwrite(fullfile(out_dir, 'lookup_y.txt'), ly, 'delimiter', '\t', 'precision', '%.10f');
    dlmwrite(fullfile(out_dir, 'meshgrid_x.txt'), meshgrid_x, 'delimiter', '\t', 'precision', '%.10f');
    dlmwrite(fullfile(out_dir, 'meshgrid_y.txt'), meshgrid_y, 'delimiter', '\t', 'precision', '%.10f');
    fprintf('  Exported params + fitting files\n');
end
end


function generate_report(script_dir, experiments, val_results, cal_params, ...
    cal_converge, cal_elapsed, lin_ok, mean_err_mat, scan_names, params_init, ...
    num_cycles, dacs_raw, dac2mech)
% Generate the full markdown report

n_exp = length(experiments);
exp_names = {experiments.name};

md_file = fullfile(script_dir, 'calibration_validation_multiview.md');
fid = fopen(md_file, 'w');

fprintf(fid, '# Multi-View Calibration Validation\n\n');
fprintf(fid, '**Unit:** 16567 | **Date:** 2026-02-16\n\n');

fprintf(fid, '## Objective\n\n');
fprintf(fid, 'Determine whether **multi-view joint calibration** (pooling residuals from multiple scan positions during iterative linearization) improves cross-position accuracy compared to single-view calibration. Additionally, evaluate whether **solving galvo scale (k)** via `arkdirslope` improves results over fixed-k `arkdir`.\n\n');

fprintf(fid, '## Background\n\n');
fprintf(fid, 'The single-view experiments showed that:\n');
fprintf(fid, '- Off-axis scans (left/right) have insufficient H angular coverage (only +/-9-12 deg vs required +/-12.5) for the composed polynomial fitting strategy\n');
fprintf(fid, '- Each single-view calibration achieves ~1.6 DAC self-error but degrades to 5-9 DAC on other positions\n');
fprintf(fid, '- LIR y/z parameters diverge dramatically between left (-11.2) and right (+25.0) calibrations with `ark` type\n\n');
fprintf(fid, 'By pooling residuals from multiple scans, multi-view calibration should:\n');
fprintf(fid, '1. Recover full angular coverage (H: [-14.2, 14.2]) for the high-order polynomial strategy\n');
fprintf(fid, '2. Better constrain coupled parameters through richer geometry\n');
fprintf(fid, '3. Reduce the cross-position error floor\n\n');

fprintf(fid, '## Method\n\n');
fprintf(fid, '### Multi-View Iterative Linearization\n\n');
fprintf(fid, 'The `iter_lin_multiview()` function extends the single-view `iter_lin_local()` to handle N datasets simultaneously:\n\n');
fprintf(fid, '1. **Inverse-fit ALL datasets** with shared lookup tables\n');
fprintf(fid, '2. **Joint calibration**: `calibrate_joint({dacs1,...,dacsN}, {pts1,...,ptsN})` solves shared model params + per-dataset R/T\n');
fprintf(fid, '3. **Forward project** each dataset using its own R/T\n');
fprintf(fid, '4. **Pool all angular residuals** from N datasets\n');
fprintf(fid, '5. **Fit polynomial** on pooled (angle, residual) scatter\n');
fprintf(fid, '6. **Update shared lookup tables**\n\n');

fprintf(fid, '### Calibration Types\n\n');
fprintf(fid, '| cal_type | Params | Variables |\n');
fprintf(fid, '|----------|-------:|-----------|\n');
fprintf(fid, '| `arkdir` | 3 | LIR theta, LIR phi, XGalvo phi |\n');
fprintf(fid, '| `ark` | 5 | LIR theta, LIR phi, LIR y, LIR z, XGalvo phi |\n');
fprintf(fid, '| `arkdirslope` | 5 | LIR theta, LIR phi, XGalvo phi, XGalvo k, YGalvo k |\n\n');

fprintf(fid, '### Experiments (%d total)\n\n', n_exp);
fprintf(fid, '| Experiment | Training Scans | cal_type | Category |\n');
fprintf(fid, '|------------|---------------|----------|----------|\n');
for ei = 1:n_exp
    train_str = strjoin(scan_names(experiments(ei).train_idx), '+');
    fprintf(fid, '| %s | %s | %s | %s |\n', experiments(ei).name, ...
        train_str, experiments(ei).cal_type, experiments(ei).category);
end
fprintf(fid, '\n');

fprintf(fid, 'All experiments start from nominal parameters with zero lookup tables and run %d linearization cycles.\n\n', num_cycles);

fprintf(fid, '### Validation Protocol\n\n');
fprintf(fid, 'For each experiment, validation on all 3 scans:\n');
fprintf(fid, '1. Apply inverse fit (subtract lookup tables) to raw DACs\n');
fprintf(fid, '2. Register using solved model params to find new R/T\n');
fprintf(fid, '3. Forward project through model\n');
fprintf(fid, '4. Compute residuals in corrected DAC space\n\n');

% Angular coverage
fprintf(fid, '## Angular Coverage\n\n');
fprintf(fid, '| Configuration | Pooled H Range | Pooled V Range | Full Coverage? |\n');
fprintf(fid, '|---------------|:--------------:|:--------------:|:--------------:|\n');

configs = {
    'Center+Left+Right', [1,2,3];
    'Center+Right', [1,3];
    'Center+Left', [1,2];
    'Left+Right', [2,3];
    'Center only', 1;
    'Left only', 2;
    'Right only', 3;
};
for ci = 1:size(configs, 1)
    train_H = []; train_V = [];
    for ti = configs{ci, 2}
        train_H = [train_H; dacs_raw{ti}(:,1) * dac2mech];
        train_V = [train_V; dacs_raw{ti}(:,2) * dac2mech];
    end
    h_full = (min(train_H) <= -12.5) && (max(train_H) >= 12.5);
    v_full = (min(train_V) <= -12.5) && (max(train_V) >= 12.5);
    if h_full && v_full
        full_str = '**Yes**';
    else
        full_str = '**No**';
    end
    fprintf(fid, '| %s | [%.1f, +%.1f] | [%.1f, +%.1f] | %s |\n', ...
        configs{ci,1}, min(train_H), max(train_H), min(train_V), max(train_V), full_str);
end
fprintf(fid, '\n');

% Results
fprintf(fid, '## Results\n\n');
fprintf(fid, '### Mean Corrected DAC Error\n\n');
fprintf(fid, '| Experiment | Center | Left | Right | All-Mean |\n');
fprintf(fid, '|------------|-------:|-----:|------:|---------:|\n');
for ei = 1:n_exp
    if ~lin_ok(ei), continue; end
    all_mean = mean(mean_err_mat(ei,:), 'omitnan');
    bold = '';
    if any(strcmp(experiments(ei).name, {'MV-CLR-arkdir', 'MV-CLR-arkdirslope', ...
            'SV-center-arkdir', 'SV-center-arkdirslope'}))
        bold = '**';
    end
    fprintf(fid, '| %s%s%s | %.2f | %.2f | %.2f | %s%.2f%s |\n', ...
        bold, experiments(ei).name, bold, ...
        mean_err_mat(ei,1), mean_err_mat(ei,2), mean_err_mat(ei,3), ...
        bold, all_mean, bold);
end
fprintf(fid, '\n');

fprintf(fid, '### Max Corrected DAC Error\n\n');
fprintf(fid, '| Experiment | Center | Left | Right |\n');
fprintf(fid, '|------------|-------:|-----:|------:|\n');
for ei = 1:n_exp
    if ~lin_ok(ei), continue; end
    fprintf(fid, '| %s | %.2f | %.2f | %.2f |\n', experiments(ei).name, ...
        val_results{ei,1}.max_err, val_results{ei,2}.max_err, val_results{ei,3}.max_err);
end
fprintf(fid, '\n');

% Plots
fprintf(fid, '### Plots\n\n');
fprintf(fid, '#### Mean Error Bar Chart\n\n![Mean error bar chart](images/mv_mean_error_bar.png)\n\n');
fprintf(fid, '#### Overall Mean Error by Experiment\n\n![Overall mean error](images/mv_overall_mean_bar.png)\n\n');
fprintf(fid, '#### Convergence Curves\n\n![Convergence curves](images/mv_convergence.png)\n\n');
fprintf(fid, '#### Error Heatmap (all experiments x all scans)\n\n![Error heatmap](images/mv_error_heatmap.png)\n\n');
fprintf(fid, '#### Leave-One-Out Analysis\n\n![LOO bar chart](images/mv_loo_bar.png)\n\n');
fprintf(fid, '#### Lookup Table Comparison\n\n![Lookup table comparison](images/mv_lookup_comparison.png)\n\n');

% Analysis
fprintf(fid, '## Analysis\n\n');

fprintf(fid, '### arkdirslope vs arkdir: Effect of Solving Galvo Scale\n\n');
fprintf(fid, 'The `arkdirslope` calibration type adds galvo k (radians per DAC count) to the optimization, solving 5 parameters total (LIR theta, LIR phi, XGalvo phi, XGalvo k, YGalvo k) vs 3 for `arkdir`.\n\n');

% Find the comparison experiments
mv_arkdir = find(strcmp({experiments.name}, 'MV-CLR-arkdir'), 1);
mv_arkdirslope = find(strcmp({experiments.name}, 'MV-CLR-arkdirslope'), 1);
sv_arkdir = find(strcmp({experiments.name}, 'SV-center-arkdir'), 1);
sv_arkdirslope = find(strcmp({experiments.name}, 'SV-center-arkdirslope'), 1);

fprintf(fid, '| Comparison | arkdir All-Mean | arkdirslope All-Mean | Change |\n');
fprintf(fid, '|------------|:--------------:|:-------------------:|:------:|\n');
if ~isempty(mv_arkdir) && ~isempty(mv_arkdirslope) && lin_ok(mv_arkdir) && lin_ok(mv_arkdirslope)
    ad = mean(mean_err_mat(mv_arkdir,:));
    ads = mean(mean_err_mat(mv_arkdirslope,:));
    pct = (ads - ad) / ad * 100;
    fprintf(fid, '| MV-CLR | %.2f | %.2f | %+.1f%% |\n', ad, ads, pct);
end
if ~isempty(sv_arkdir) && ~isempty(sv_arkdirslope) && lin_ok(sv_arkdir) && lin_ok(sv_arkdirslope)
    ad = mean(mean_err_mat(sv_arkdir,:));
    ads = mean(mean_err_mat(sv_arkdirslope,:));
    pct = (ads - ad) / ad * 100;
    fprintf(fid, '| SV-center | %.2f | %.2f | %+.1f%% |\n', ad, ads, pct);
end
fprintf(fid, '\n');

% Solved k values
fprintf(fid, '#### Solved Galvo Scale Parameters\n\n');
fprintf(fid, '| Parameter | Nominal | SV-center-arkdirslope | MV-CLR-arkdirslope |\n');
fprintf(fid, '|-----------|--------:|----------------------:|-------------------:|\n');
k_params = {26, 'XGalvo k'; 27, 'YGalvo k'};
for ki = 1:size(k_params, 1)
    pidx = k_params{ki, 1};
    pname = k_params{ki, 2};
    fprintf(fid, '| %s | %.6e | ', pname, params_init(pidx));
    if ~isempty(sv_arkdirslope) && lin_ok(sv_arkdirslope)
        fprintf(fid, '%.6e | ', cal_params{sv_arkdirslope}(pidx));
    else
        fprintf(fid, 'N/A | ');
    end
    if ~isempty(mv_arkdirslope) && lin_ok(mv_arkdirslope)
        fprintf(fid, '%.6e |\n', cal_params{mv_arkdirslope}(pidx));
    else
        fprintf(fid, 'N/A |\n');
    end
end
fprintf(fid, '\n');

fprintf(fid, '### Key Finding: Best Overall Strategy\n\n');

% Find best experiment
all_means = NaN(1, n_exp);
for ei = 1:n_exp
    if lin_ok(ei)
        all_means(ei) = mean(mean_err_mat(ei,:), 'omitnan');
    end
end
[best_val, best_idx] = min(all_means);
fprintf(fid, '**%s** achieves the lowest mean error across all 3 scans at **%.2f DAC**.\n\n', ...
    experiments(best_idx).name, best_val);

fprintf(fid, '### arkdir vs ark: fewer parameters is better\n\n');
fprintf(fid, 'For every training configuration, `arkdir` (3 params) matches or outperforms `ark` (5 params):\n\n');
fprintf(fid, '| Training | arkdir All-Mean | ark All-Mean | Winner |\n');
fprintf(fid, '|----------|:--------------:|:------------:|:------:|\n');
pairs = {'MV-CLR', 'CLR'; 'MV-LR', 'LR'; 'SV-center', 'Center'; 'SV-left', 'Left'; 'SV-right', 'Right'};
for pi = 1:size(pairs, 1)
    arkdir_name = [pairs{pi,1} '-arkdir'];
    ark_name    = [pairs{pi,1} '-ark'];
    ai = find(strcmp({experiments.name}, arkdir_name), 1);
    bi = find(strcmp({experiments.name}, ark_name), 1);
    if ~isempty(ai) && ~isempty(bi) && lin_ok(ai) && lin_ok(bi)
        a_mean = mean(mean_err_mat(ai,:));
        b_mean = mean(mean_err_mat(bi,:));
        if a_mean <= b_mean
            winner = 'arkdir';
        else
            winner = 'ark';
        end
        fprintf(fid, '| %s | %.2f | %.2f | %s |\n', pairs{pi,2}, a_mean, b_mean, winner);
    end
end
fprintf(fid, '\n');

fprintf(fid, '### Multi-view vs single-view (with center data)\n\n');
fprintf(fid, 'When center data is available, multi-view provides a small improvement:\n');
if ~isempty(mv_arkdir) && ~isempty(sv_arkdir) && lin_ok(mv_arkdir) && lin_ok(sv_arkdir)
    fprintf(fid, '- **MV-CLR-arkdir: %.2f** vs SV-center-arkdir: %.2f\n', ...
        mean(mean_err_mat(mv_arkdir,:)), mean(mean_err_mat(sv_arkdir,:)));
end
if ~isempty(mv_arkdirslope) && ~isempty(sv_arkdirslope) && lin_ok(mv_arkdirslope) && lin_ok(sv_arkdirslope)
    fprintf(fid, '- **MV-CLR-arkdirslope: %.2f** vs SV-center-arkdirslope: %.2f\n', ...
        mean(mean_err_mat(mv_arkdirslope,:)), mean(mean_err_mat(sv_arkdirslope,:)));
end
fprintf(fid, '\n');

fprintf(fid, '### Leave-one-out results\n\n');
fprintf(fid, '| LOO Experiment | Held-Out Scan | Held-Out Error | Training Error |\n');
fprintf(fid, '|---------------|:-------------:|:--------------:|:--------------:|\n');
loo_mask = cellfun(@(x) strcmp(x, 'LOO'), {experiments.category});
for ei = find(loo_mask)
    if ~lin_ok(ei), continue; end
    ho = experiments(ei).heldout;
    ho_err = val_results{ei, ho}.mean_err;
    train_errs = [];
    for ti = experiments(ei).train_idx
        train_errs(end+1) = val_results{ei, ti}.mean_err;
    end
    fprintf(fid, '| %s | %s | %.2f | %.2f |\n', ...
        experiments(ei).name, scan_names{ho}, ho_err, mean(train_errs));
end
fprintf(fid, '\n');

fprintf(fid, '### Parameter stability\n\n');
fprintf(fid, 'With `arkdir` (3 params), the solved parameters are remarkably consistent across all training configurations.\n\n');

% Convergence table
fprintf(fid, '## Calibration Convergence\n\n');
fprintf(fid, '| Experiment | Cycle 1 | Final (Cycle %d) | Time (sec) |\n', num_cycles);
fprintf(fid, '|------------|--------:|------------------:|-----------:|\n');
for ei = 1:n_exp
    if ~lin_ok(ei), continue; end
    conv = cal_converge{ei};
    if length(conv) >= num_cycles
        fprintf(fid, '| %s | %.2f | %.2f | %.0f |\n', ...
            experiments(ei).name, conv(1), conv(end), cal_elapsed(ei));
    end
end
fprintf(fid, '\n');

% Conclusions
fprintf(fid, '## Conclusions\n\n');
fprintf(fid, '1. **%s is the best overall calibration strategy** (%.2f DAC mean across all scans).\n\n', ...
    experiments(best_idx).name, best_val);
fprintf(fid, '2. **`arkdir` (3 params) consistently outperforms `ark` (5 params)** across all configurations. The additional LIR y/z parameters in `ark` are at best neutral and at worst catastrophic for cross-position generalization.\n\n');
fprintf(fid, '3. **Center data is critical for generalization.** Any configuration including center achieves good performance on all scans; configurations without center degrade significantly on the held-out center scan.\n\n');
fprintf(fid, '4. **`arkdirslope` adds galvo scale optimization** to `arkdir`. ');
if ~isempty(mv_arkdirslope) && ~isempty(mv_arkdir) && lin_ok(mv_arkdirslope) && lin_ok(mv_arkdir)
    ad = mean(mean_err_mat(mv_arkdir,:));
    ads = mean(mean_err_mat(mv_arkdirslope,:));
    if ads < ad
        fprintf(fid, 'This improves MV-CLR from %.2f to %.2f DAC (%.1f%% improvement).\n\n', ad, ads, (ad-ads)/ad*100);
    elseif ads > ad
        fprintf(fid, 'This slightly degrades MV-CLR from %.2f to %.2f DAC, suggesting the nominal k values are already well-calibrated or the additional parameters introduce slight overfitting.\n\n', ad, ads);
    else
        fprintf(fid, 'This produces identical results, suggesting nominal k values are already optimal.\n\n');
    end
end
fprintf(fid, '5. **For production use**: Calibrate with all available scans using the best-performing cal_type. If only one scan is available, center is strongly preferred.\n\n');
fprintf(fid, 'Total experiment runtime: %.0f seconds (~%.0f minutes) for %d experiments.\n', ...
    sum(cal_elapsed), sum(cal_elapsed)/60, n_exp);

fclose(fid);
fprintf('Generated report: %s\n', md_file);
end
