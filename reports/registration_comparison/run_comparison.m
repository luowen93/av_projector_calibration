% run_comparison.m
%
% Compares four registration strategies on 16567 center/left/right scans.
% ALL errors computed in the same raw DAC space for fair comparison:
%   error = ||measured_raw - apply_fit(model(R,T))||
%
% Methods:
%   A) Baseline:      register_lsq (no fit), apply_fit post-hoc
%   B) Post-hoc inv:  inverse_fit measured DACs, register_lsq, apply_fit post-hoc
%   C) Post-hoc fwd:  register on raw DACs (standard register), apply_fit post-hoc
%   D) Joint LSQ:     register_lsq with FitData inside the optimization loop

clear; clc; close all;

%% Setup paths
[script_dir, ~, ~] = fileparts(mfilename('fullpath'));
proj_root = fullfile(script_dir, '..', '..');
addpath(proj_root);
cd(proj_root);

img_dir = fullfile(script_dir, 'images');

%% Load data
params_vec = utils.parse_model('data/16567/modelparameters_solved.txt');
fit_folder = 'data/16567/Solved_Fitting';
fit_data   = functional.load_fit_data(fit_folder);
errorthres = 1e-6;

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
end

% Pre-compute inverse-fitted DACs for approach B
dacs_inv = cell(1, 3);
for i = 1:3
    dacs_inv{i} = functional.inverse_fit(dacs_raw{i}, fit_folder);
end

%% Storage
methods = {'A: LSQ baseline', 'B: Inv-fit + LSQ', 'C: Register + fit', 'D: Joint LSQ'};
n_methods = 4;
n_scans   = 3;

mean_err  = zeros(n_methods, n_scans);
max_err   = zeros(n_methods, n_scans);
med_err   = zeros(n_methods, n_scans);
std_err   = zeros(n_methods, n_scans);
err_vecs  = cell(n_methods, n_scans);
resid_all = cell(n_methods, n_scans);

% Also store R,T for cross-method comparison
R_all = cell(n_methods, n_scans);
T_all = cell(n_methods, n_scans);

%% Helper: compute raw-space error given R, T
% All methods ultimately produce an R,T. The final pipeline is always:
%   model = solve_projection(params, (R*pts'+T)')
%   corrected_model = apply_fit(model)
%   error = measured_raw - corrected_model
compute_raw_error = @(R, T, world_pts, measured) ...
    measured - functional.apply_fit( ...
        functional.solve_projection(params_vec, (R * world_pts' + T)', 4, false), ...
        fit_folder);

%% Run all methods
for si = 1:n_scans
    fprintf('=== %s ===\n', upper(scan_names{si}));

    % --- A) LSQ baseline: register_lsq on raw DACs (no fitting in optimizer) ---
    fprintf('  A) LSQ baseline...\n');
    [R_all{1,si}, T_all{1,si}] = functional.register_lsq( ...
        dacs_raw{si}, pts{si}, params_vec, errorthres);

    % --- B) Inv-fit + LSQ: inverse_fit measured, then register_lsq ---
    fprintf('  B) Inv-fit + LSQ...\n');
    [R_all{2,si}, T_all{2,si}] = functional.register_lsq( ...
        dacs_inv{si}, pts{si}, params_vec, errorthres);

    % --- C) Standard register + fit: uses functional.register (not LSQ) ---
    fprintf('  C) Register + fit...\n');
    [R_all{3,si}, T_all{3,si}] = functional.register( ...
        dacs_raw{si}, pts{si}, params_vec, errorthres);

    % --- D) Joint LSQ: register_lsq with FitData inside loop ---
    fprintf('  D) Joint LSQ...\n');
    [R_all{4,si}, T_all{4,si}] = functional.register_lsq( ...
        dacs_raw{si}, pts{si}, params_vec, errorthres, 'FitData', fit_data);

    % Compute all errors in the SAME raw DAC space
    for mi = 1:n_methods
        resid = compute_raw_error(R_all{mi,si}, T_all{mi,si}, pts{si}, dacs_raw{si});
        pt_err = sqrt(sum(resid.^2, 2));

        resid_all{mi,si} = resid;
        err_vecs{mi,si}  = pt_err;
        mean_err(mi,si)  = mean(pt_err);
        max_err(mi,si)   = max(pt_err);
        med_err(mi,si)   = median(pt_err);
        std_err(mi,si)   = std(pt_err);
    end

    fprintf('\n');
end

%% Print R,T comparison
fprintf('=====================================================================\n');
fprintf(' R,T Comparison (center scan)\n');
fprintf('=====================================================================\n\n');
for mi = 1:n_methods
    fprintf('%s:\n', methods{mi});
    fprintf('  T = [%.6f, %.6f, %.6f]\n', T_all{mi,1});
    fprintf('  R diag = [%.8f, %.8f, %.8f]\n', R_all{mi,1}(1,1), R_all{mi,1}(2,2), R_all{mi,1}(3,3));
end
fprintf('\nPairwise ||T_i - T_j||:\n');
for mi = 1:n_methods
    for mj = mi+1:n_methods
        fprintf('  %s vs %s: %.6e\n', methods{mi}, methods{mj}, norm(T_all{mi,1} - T_all{mj,1}));
    end
end
fprintf('\nPairwise ||R_i - R_j||_F:\n');
for mi = 1:n_methods
    for mj = mi+1:n_methods
        fprintf('  %s vs %s: %.6e\n', methods{mi}, methods{mj}, norm(R_all{mi,1} - R_all{mj,1}, 'fro'));
    end
end
fprintf('\n');

%% Print summary tables
fprintf('=====================================================================\n');
fprintf(' Mean DAC Error (raw space, all methods use apply_fit on model)\n');
fprintf('=====================================================================\n');
fprintf('%-22s  %10s  %10s  %10s\n', 'Method', 'Center', 'Left', 'Right');
fprintf('---------------------------------------------------------------------\n');
for mi = 1:n_methods
    fprintf('%-22s  %10.4f  %10.4f  %10.4f\n', methods{mi}, ...
        mean_err(mi,1), mean_err(mi,2), mean_err(mi,3));
end
fprintf('---------------------------------------------------------------------\n\n');

fprintf('=====================================================================\n');
fprintf(' Max DAC Error (raw space)\n');
fprintf('=====================================================================\n');
fprintf('%-22s  %10s  %10s  %10s\n', 'Method', 'Center', 'Left', 'Right');
fprintf('---------------------------------------------------------------------\n');
for mi = 1:n_methods
    fprintf('%-22s  %10.4f  %10.4f  %10.4f\n', methods{mi}, ...
        max_err(mi,1), max_err(mi,2), max_err(mi,3));
end
fprintf('---------------------------------------------------------------------\n\n');

fprintf('=====================================================================\n');
fprintf(' Median DAC Error (raw space)\n');
fprintf('=====================================================================\n');
fprintf('%-22s  %10s  %10s  %10s\n', 'Method', 'Center', 'Left', 'Right');
fprintf('---------------------------------------------------------------------\n');
for mi = 1:n_methods
    fprintf('%-22s  %10.4f  %10.4f  %10.4f\n', methods{mi}, ...
        med_err(mi,1), med_err(mi,2), med_err(mi,3));
end
fprintf('---------------------------------------------------------------------\n\n');

%% Plot 1: Mean error bar chart
fig1 = figure('Position', [100 100 900 400], 'Visible', 'off');
b = bar(mean_err');
set(gca, 'XTickLabel', scan_names, 'FontSize', 12);
ylabel('Mean DAC Error (raw space)');
title('Registration Strategy Comparison - Mean Error');
legend(methods, 'Location', 'northwest', 'FontSize', 9);
grid on;
exportgraphics(fig1, fullfile(img_dir, 'mean_error_bar.png'), 'Resolution', 150);
fprintf('Saved: mean_error_bar.png\n');

%% Plot 2: Max error bar chart
fig2 = figure('Position', [100 100 900 400], 'Visible', 'off');
bar(max_err');
set(gca, 'XTickLabel', scan_names, 'FontSize', 12);
ylabel('Max DAC Error (raw space)');
title('Registration Strategy Comparison - Max Error');
legend(methods, 'Location', 'northwest', 'FontSize', 9);
grid on;
exportgraphics(fig2, fullfile(img_dir, 'max_error_bar.png'), 'Resolution', 150);
fprintf('Saved: max_error_bar.png\n');

%% Plot 3: Error histograms per scan
for si = 1:n_scans
    fig = figure('Position', [100 100 900 500], 'Visible', 'off');
    edges = linspace(0, max(cellfun(@max, err_vecs(:,si))), 40);
    for mi = 1:n_methods
        subplot(2, 2, mi);
        histogram(err_vecs{mi,si}, edges, 'FaceAlpha', 0.7);
        xlabel('DAC Error');
        ylabel('Count');
        title(sprintf('%s (mean=%.2f)', methods{mi}, mean_err(mi,si)));
        xlim([0, edges(end)]);
        grid on;
    end
    sgtitle(sprintf('%s - Per-Point Error Distribution (raw space)', upper(scan_names{si})), 'FontSize', 14);
    fname = sprintf('histogram_%s.png', scan_names{si});
    exportgraphics(fig, fullfile(img_dir, fname), 'Resolution', 150);
    fprintf('Saved: %s\n', fname);
end

%% Plot 4: Spatial residual quiver plots
for si = 1:n_scans
    fig = figure('Position', [100 100 1000 800], 'Visible', 'off');
    xy = pts{si}(:, 1:2);
    for mi = 1:n_methods
        subplot(2, 2, mi);
        quiver(xy(:,1), xy(:,2), resid_all{mi,si}(:,1), resid_all{mi,si}(:,2), 1);
        xlabel('X (in)');
        ylabel('Y (in)');
        title(sprintf('%s (mean=%.2f)', methods{mi}, mean_err(mi,si)));
        axis equal; grid on;
    end
    sgtitle(sprintf('%s - Spatial Residual Map (raw space)', upper(scan_names{si})), 'FontSize', 14);
    fname = sprintf('quiver_%s.png', scan_names{si});
    exportgraphics(fig, fullfile(img_dir, fname), 'Resolution', 150);
    fprintf('Saved: %s\n', fname);
end

%% Plot 5: Improvement ratio (baseline / method)
fig5 = figure('Position', [100 100 900 400], 'Visible', 'off');
ratio = mean_err(1,:) ./ mean_err;
ratio(1,:) = 1;
bar(ratio');
set(gca, 'XTickLabel', scan_names, 'FontSize', 12);
ylabel('Improvement Factor (vs A: Baseline)');
title('Error Reduction Factor Relative to Baseline');
legend(methods, 'Location', 'northwest', 'FontSize', 9);
yline(1, '--k', 'Baseline');
grid on;
exportgraphics(fig5, fullfile(img_dir, 'improvement_ratio.png'), 'Resolution', 150);
fprintf('Saved: improvement_ratio.png\n');

fprintf('\nDone. All figures saved to: %s\n', img_dir);
