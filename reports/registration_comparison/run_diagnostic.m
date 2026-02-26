% run_diagnostic.m
%
% Diagnostic: verify that B and D actually produce different R,T and
% compute ALL errors in the same raw DAC space for a fair comparison.
%
% The original run_comparison.m had a flaw:
%   B error = ||inverse_fit(measured) - model(R_b,T_b)||  (corrected space)
%   D error = ||measured - apply_fit(model(R_d,T_d))||    (raw space)
%
% This script computes all errors as:
%   raw-space error = ||measured_raw - apply_fit(model(R,T))||
% for all methods, so comparisons are apples-to-apples.

clear; clc; close all;

%% Setup
[script_dir, ~, ~] = fileparts(mfilename('fullpath'));
proj_root = fullfile(script_dir, '..', '..');
addpath(proj_root);
cd(proj_root);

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
dacs_inv = cell(1, 3);
for i = 1:3
    dacs_inv{i} = functional.inverse_fit(dacs_raw{i}, fit_folder);
end

%% Run on center only for detailed inspection
si = 1;
fprintf('=== DIAGNOSTIC: %s scan ===\n\n', upper(scan_names{si}));

% --- A) Baseline ---
[R_a, T_a, ~] = functional.register_lsq(dacs_raw{si}, pts{si}, params_vec, errorthres);

% --- B) Post-hoc inverse ---
[R_b, T_b, ~] = functional.register_lsq(dacs_inv{si}, pts{si}, params_vec, errorthres);

% --- D) Joint LSQ ---
[R_d, T_d, ~] = functional.register_lsq(dacs_raw{si}, pts{si}, params_vec, errorthres, 'FitData', fit_data);

%% Check 1: Are R,T actually different?
fprintf('--- Check 1: R,T comparison ---\n\n');

fprintf('R difference (Frobenius norm):\n');
fprintf('  ||R_a - R_b|| = %.6e\n', norm(R_a - R_b, 'fro'));
fprintf('  ||R_a - R_d|| = %.6e\n', norm(R_a - R_d, 'fro'));
fprintf('  ||R_b - R_d|| = %.6e\n\n', norm(R_b - R_d, 'fro'));

fprintf('T difference (Euclidean):\n');
fprintf('  ||T_a - T_b|| = %.6e\n', norm(T_a - T_b));
fprintf('  ||T_a - T_d|| = %.6e\n', norm(T_a - T_d));
fprintf('  ||T_b - T_d|| = %.6e\n\n', norm(T_b - T_d));

fprintf('T values:\n');
fprintf('  T_a = [%.6f, %.6f, %.6f]\n', T_a);
fprintf('  T_b = [%.6f, %.6f, %.6f]\n', T_b);
fprintf('  T_d = [%.6f, %.6f, %.6f]\n\n', T_d);

%% Check 2: Compute model DACs for each R,T
model_a = functional.solve_projection(params_vec, (R_a * pts{si}' + T_a)', 4, false);
model_b = functional.solve_projection(params_vec, (R_b * pts{si}' + T_b)', 4, false);
model_d = functional.solve_projection(params_vec, (R_d * pts{si}' + T_d)', 4, false);

% Apply fitting to each
model_a_fit = functional.apply_fit(model_a, fit_folder);
model_b_fit = functional.apply_fit(model_b, fit_folder);
model_d_fit = functional.apply_fit(model_d, fit_folder);

%% Check 3: Errors in RAW DAC space (fair comparison)
fprintf('--- Check 2: All errors in RAW DAC space ---\n');
fprintf('  Error = ||measured_raw - apply_fit(model(R,T))||\n\n');

% A: no fitting at all (unfitted model vs raw measured)
err_a_nofit = mean(sqrt(sum((dacs_raw{si} - model_a).^2, 2)));
% A: with post-hoc apply_fit
err_a_fit   = mean(sqrt(sum((dacs_raw{si} - model_a_fit).^2, 2)));

% B: unfitted model vs raw measured (B's R,T was optimized for corrected space)
err_b_nofit = mean(sqrt(sum((dacs_raw{si} - model_b).^2, 2)));
% B: with post-hoc apply_fit
err_b_fit   = mean(sqrt(sum((dacs_raw{si} - model_b_fit).^2, 2)));

% D: unfitted model vs raw measured
err_d_nofit = mean(sqrt(sum((dacs_raw{si} - model_d).^2, 2)));
% D: with post-hoc apply_fit
err_d_fit   = mean(sqrt(sum((dacs_raw{si} - model_d_fit).^2, 2)));

fprintf('%-25s  %12s  %12s\n', 'Method', 'No fit', 'With fit');
fprintf('-----------------------------------------------------------\n');
fprintf('%-25s  %12.4f  %12.4f\n', 'A: Baseline R,T',     err_a_nofit, err_a_fit);
fprintf('%-25s  %12.4f  %12.4f\n', 'B: Post-hoc inv R,T', err_b_nofit, err_b_fit);
fprintf('%-25s  %12.4f  %12.4f\n', 'D: Joint LSQ R,T',    err_d_nofit, err_d_fit);
fprintf('-----------------------------------------------------------\n\n');

%% Check 4: Error in CORRECTED space (what B was optimizing)
fprintf('--- Check 3: All errors in CORRECTED DAC space ---\n');
fprintf('  Error = ||inverse_fit(measured) - model(R,T)||\n\n');

err_a_corr = mean(sqrt(sum((dacs_inv{si} - model_a).^2, 2)));
err_b_corr = mean(sqrt(sum((dacs_inv{si} - model_b).^2, 2)));
err_d_corr = mean(sqrt(sum((dacs_inv{si} - model_d).^2, 2)));

fprintf('%-25s  %12.4f\n', 'A: Baseline R,T',     err_a_corr);
fprintf('%-25s  %12.4f\n', 'B: Post-hoc inv R,T', err_b_corr);
fprintf('%-25s  %12.4f\n', 'D: Joint LSQ R,T',    err_d_corr);
fprintf('-----------------------------------------------------------\n\n');

%% Check 5: What register_lsq internally reports vs what we compute
fprintf('--- Check 4: register_lsq internal error vs recomputed ---\n\n');

[~, ~, internal_a] = functional.register_lsq(dacs_raw{si}, pts{si}, params_vec, errorthres);
[~, ~, internal_b] = functional.register_lsq(dacs_inv{si}, pts{si}, params_vec, errorthres);
[~, ~, internal_d] = functional.register_lsq(dacs_raw{si}, pts{si}, params_vec, errorthres, 'FitData', fit_data);

fprintf('  A internal: %.4f  (optimized: ||raw - model||)\n', internal_a);
fprintf('  B internal: %.4f  (optimized: ||inv(raw) - model||)\n', internal_b);
fprintf('  D internal: %.4f  (optimized: ||raw - fit(model)||)\n\n', internal_d);

%% Full comparison across all scans in raw space
fprintf('=====================================================================\n');
fprintf(' FULL COMPARISON: Raw-space error across all scans\n');
fprintf(' Error = ||measured_raw - apply_fit(model(R,T))||\n');
fprintf('=====================================================================\n\n');

fprintf('%-25s  %10s  %10s  %10s\n', 'Method', 'Center', 'Left', 'Right');
fprintf('---------------------------------------------------------------------\n');
for si = 1:3
    [R_a, T_a] = functional.register_lsq(dacs_raw{si}, pts{si}, params_vec, errorthres);
    [R_b, T_b] = functional.register_lsq(dacs_inv{si}, pts{si}, params_vec, errorthres);
    [R_d, T_d] = functional.register_lsq(dacs_raw{si}, pts{si}, params_vec, errorthres, 'FitData', fit_data);

    m_a = functional.apply_fit(functional.solve_projection(params_vec, (R_a*pts{si}'+T_a)', 4, false), fit_folder);
    m_b = functional.apply_fit(functional.solve_projection(params_vec, (R_b*pts{si}'+T_b)', 4, false), fit_folder);
    m_d = functional.apply_fit(functional.solve_projection(params_vec, (R_d*pts{si}'+T_d)', 4, false), fit_folder);

    e_a(si) = mean(sqrt(sum((dacs_raw{si} - m_a).^2, 2)));
    e_b(si) = mean(sqrt(sum((dacs_raw{si} - m_b).^2, 2)));
    e_d(si) = mean(sqrt(sum((dacs_raw{si} - m_d).^2, 2)));
end
fprintf('%-25s  %10.4f  %10.4f  %10.4f\n', 'A: Baseline + fit',    e_a(1), e_a(2), e_a(3));
fprintf('%-25s  %10.4f  %10.4f  %10.4f\n', 'B: Post-hoc inv + fit', e_b(1), e_b(2), e_b(3));
fprintf('%-25s  %10.4f  %10.4f  %10.4f\n', 'D: Joint LSQ + fit',   e_d(1), e_d(2), e_d(3));
fprintf('---------------------------------------------------------------------\n');
