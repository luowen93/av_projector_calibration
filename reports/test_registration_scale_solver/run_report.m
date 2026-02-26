% run_report.m
%
% Scale Recovery Report for register_lsq_scale
%
% Investigates the joint R/T + galvo-scale solver under realistic
% conditions (non-identity R/T) and characterizes failure modes.
%
% Sections:
%   1. Baseline recovery at a single perturbed R/T and dk
%   2. Sweep: dk magnitude vs recovery error (fixed R/T perturbation)
%   3. Sweep: R/T perturbation magnitude vs recovery error (fixed dk)
%   4. Cross-coupling: error when one scale is held wrong (Test D)
%   5. Grid density: effect of number of points on recovery

clear; clc; close all;

[script_dir, ~, ~] = fileparts(mfilename('fullpath'));
proj_root = fullfile(script_dir, '..', '..');
addpath(proj_root);
cd(proj_root);

img_dir = fullfile(script_dir, 'images');
if ~exist(img_dir, 'dir'), mkdir(img_dir); end

fprintf('==============================================================\n');
fprintf(' Scale Recovery Report: register_lsq_scale\n');
fprintf(' %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
fprintf('==============================================================\n\n');

%% Common setup
params_nom = utils.parse_model('data/default_params/lg2_nominal.txt');
kx_nom = params_nom(26);
ky_nom = params_nom(27);
errorthres = 1e-6;

% 10x10 grid at Z=0
[Xg, Yg] = meshgrid(linspace(-40, 40, 10), linspace(-40, 40, 10));
pts_world = [Xg(:), Yg(:), zeros(100, 1)];

% Helper: build R/T from rotation angles (deg) and translation offsets
build_RT = @(ax, ay, az, tx, ty, tz) deal( ...
    quat.Rq(quat.q_mult(quat.q_mult( ...
        quat.q_gen(deg2rad(az), [0,0,1]), ...
        quat.q_gen(deg2rad(ay), [0,1,0])), ...
        quat.q_gen(deg2rad(ax), [1,0,0]))), ...
    [tx; ty; tz]);

%% ================================================================
%  Section 1: Baseline Recovery (single perturbed R/T + dk)
%  ================================================================
fprintf('--- Section 1: Baseline Recovery ---\n\n');

[R_true, T_true] = build_RT(4, -3, 5, 6, -4, -120);
dk = 0.050e-6;
kx_true = kx_nom - dk;
ky_true = ky_nom + dk;

fprintf('  R/T perturbation: Rx=+4 deg, Ry=-3 deg, Rz=+5 deg, T=[6, -4, -120]\n');
fprintf('  dk = %.3e rad/count (%.2f%% of nominal)\n', dk, abs(dk/kx_nom)*100);
fprintf('  kx_true = %.10e, ky_true = %.10e\n\n', kx_true, ky_true);

modes = {'x', 'y', 'xy'};
mode_labels = {'k_x only', 'k_y only', 'k_x + k_y'};
baseline = struct();

for mi = 1:3
    mode = modes{mi};
    pv_gen = params_nom;
    if contains(mode, 'x'), pv_gen(26) = kx_true; end
    if contains(mode, 'y'), pv_gen(27) = ky_true; end

    [dacs, gflag] = functional.solve_projection(pv_gen, (R_true * pts_world' + T_true)', 4, false);
    assert(gflag.value == 0, 'DAC generation failed');

    [R_rec, T_rec, err, pv_rec, ~] = functional.register_lsq_scale( ...
        dacs, pts_world, params_nom, errorthres, mode);

    R_err = norm(R_rec - R_true, 'fro');
    T_err = norm(T_rec - T_true);
    kx_err = abs(pv_rec(26) - kx_true);
    ky_err = abs(pv_rec(27) - ky_true);

    baseline(mi).mode = mode;
    baseline(mi).R_err = R_err;
    baseline(mi).T_err = T_err;
    baseline(mi).kx_err = kx_err;
    baseline(mi).ky_err = ky_err;
    baseline(mi).dac_err = err;

    fprintf('  Mode ''%s'' (%s):\n', mode, mode_labels{mi});
    fprintf('    k_x error: %.3e    k_y error: %.3e\n', kx_err, ky_err);
    fprintf('    R error (Frob): %.3e    T error (norm): %.3e\n', R_err, T_err);
    fprintf('    Mean DAC error: %.6f\n\n', err);
end

%% ================================================================
%  Section 2: Sweep dk magnitude (fixed R/T)
%  ================================================================
fprintf('--- Section 2: dk Magnitude Sweep ---\n\n');

dk_values = [0.001, 0.005, 0.010, 0.025, 0.050, 0.100, 0.200, 0.500, 1.000] * 1e-6;
n_dk = length(dk_values);

sweep_dk = struct();
sweep_dk.dk = dk_values;
sweep_dk.kx_err = zeros(1, n_dk);
sweep_dk.ky_err = zeros(1, n_dk);
sweep_dk.R_err  = zeros(1, n_dk);
sweep_dk.T_err  = zeros(1, n_dk);
sweep_dk.dac_err = zeros(1, n_dk);

for di = 1:n_dk
    dk_i = dk_values(di);
    pv_gen = params_nom;
    pv_gen(26) = kx_nom - dk_i;
    pv_gen(27) = ky_nom + dk_i;

    [dacs, ~] = functional.solve_projection(pv_gen, (R_true * pts_world' + T_true)', 4, false);
    [R_rec, T_rec, err, pv_rec, ~] = functional.register_lsq_scale( ...
        dacs, pts_world, params_nom, errorthres, 'xy');

    sweep_dk.kx_err(di) = abs(pv_rec(26) - pv_gen(26));
    sweep_dk.ky_err(di) = abs(pv_rec(27) - pv_gen(27));
    sweep_dk.R_err(di)  = norm(R_rec - R_true, 'fro');
    sweep_dk.T_err(di)  = norm(T_rec - T_true);
    sweep_dk.dac_err(di) = err;

    fprintf('  dk=%.3e: kx_err=%.2e  ky_err=%.2e  R_err=%.2e  T_err=%.2e  DAC=%.4f\n', ...
        dk_i, sweep_dk.kx_err(di), sweep_dk.ky_err(di), ...
        sweep_dk.R_err(di), sweep_dk.T_err(di), err);
end
fprintf('\n');

% Plot: dk sweep
fig1 = figure('Position', [100 100 900 400], 'Visible', 'off');
dk_pct = dk_values / abs(kx_nom) * 100;

subplot(1,2,1);
loglog(dk_pct, sweep_dk.kx_err, 'bo-', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
loglog(dk_pct, sweep_dk.ky_err, 'rs-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('dk perturbation (% of nominal k)');
ylabel('Recovery error (rad/count)');
title('Scale Recovery vs dk Magnitude');
legend('k_x error', 'k_y error', 'Location', 'best');
grid on;

subplot(1,2,2);
loglog(dk_pct, sweep_dk.R_err, 'bo-', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
loglog(dk_pct, sweep_dk.T_err, 'rs-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('dk perturbation (% of nominal k)');
ylabel('Recovery error');
title('R/T Recovery vs dk Magnitude');
legend('R error (Frob)', 'T error (in)', 'Location', 'best');
grid on;

sgtitle('Section 2: dk Magnitude Sweep (mode=''xy'', R/T perturbed)', 'FontSize', 13);
exportgraphics(fig1, fullfile(img_dir, 'dk_sweep.png'), 'Resolution', 150);
fprintf('Saved: dk_sweep.png\n\n');

%% ================================================================
%  Section 3: Sweep R/T perturbation magnitude (fixed dk)
%  ================================================================
fprintf('--- Section 3: R/T Perturbation Sweep ---\n\n');

rot_mags = [0, 1, 2, 5, 10, 15, 20];  % degrees (applied equally to all axes)
t_offsets = [0, 2, 4, 10, 20, 30, 40]; % inches (xy offset)
n_rt = length(rot_mags);

dk_fixed = 0.050e-6;

sweep_rt = struct();
sweep_rt.rot_mag = rot_mags;
sweep_rt.t_offset = t_offsets;
sweep_rt.kx_err = zeros(1, n_rt);
sweep_rt.ky_err = zeros(1, n_rt);
sweep_rt.R_err  = zeros(1, n_rt);
sweep_rt.T_err  = zeros(1, n_rt);
sweep_rt.dac_err = zeros(1, n_rt);
sweep_rt.converged = true(1, n_rt);

pv_gen = params_nom;
pv_gen(26) = kx_nom - dk_fixed;
pv_gen(27) = ky_nom + dk_fixed;

for ri = 1:n_rt
    rmag = rot_mags(ri);
    toff = t_offsets(ri);
    [R_i, T_i] = build_RT(rmag, -0.75*rmag, 1.25*rmag, toff, -0.5*toff, -120);

    [dacs, gflag] = functional.solve_projection(pv_gen, (R_i * pts_world' + T_i)', 4, false);
    if gflag.value ~= 0
        fprintf('  rot=%.0f deg, t_xy=%.0f in: DAC generation FAILED\n', rmag, toff);
        sweep_rt.converged(ri) = false;
        continue;
    end

    [R_rec, T_rec, err, pv_rec, rflag] = functional.register_lsq_scale( ...
        dacs, pts_world, params_nom, errorthres, 'xy');

    if rflag.value ~= 0
        fprintf('  rot=%.0f deg, t_xy=%.0f in: solver FAILED\n', rmag, toff);
        sweep_rt.converged(ri) = false;
        continue;
    end

    sweep_rt.kx_err(ri) = abs(pv_rec(26) - pv_gen(26));
    sweep_rt.ky_err(ri) = abs(pv_rec(27) - pv_gen(27));
    sweep_rt.R_err(ri)  = norm(R_rec - R_i, 'fro');
    sweep_rt.T_err(ri)  = norm(T_rec - T_i);
    sweep_rt.dac_err(ri) = err;

    fprintf('  rot=%.0f deg, t_xy=%.0f in: kx_err=%.2e  ky_err=%.2e  R_err=%.2e  T_err=%.2e\n', ...
        rmag, toff, sweep_rt.kx_err(ri), sweep_rt.ky_err(ri), ...
        sweep_rt.R_err(ri), sweep_rt.T_err(ri));
end
fprintf('\n');

% Plot: R/T sweep
fig2 = figure('Position', [100 100 900 400], 'Visible', 'off');
ok = sweep_rt.converged;

subplot(1,2,1);
semilogy(rot_mags(ok), sweep_rt.kx_err(ok), 'bo-', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
semilogy(rot_mags(ok), sweep_rt.ky_err(ok), 'rs-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('Rotation perturbation (deg per axis)');
ylabel('Recovery error (rad/count)');
title('Scale Recovery vs R/T Perturbation');
legend('k_x error', 'k_y error', 'Location', 'best');
grid on;

subplot(1,2,2);
semilogy(rot_mags(ok), sweep_rt.R_err(ok), 'bo-', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
semilogy(rot_mags(ok), sweep_rt.T_err(ok), 'rs-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('Rotation perturbation (deg per axis)');
ylabel('Recovery error');
title('R/T Recovery vs Perturbation Magnitude');
legend('R error (Frob)', 'T error (in)', 'Location', 'best');
grid on;

sgtitle('Section 3: R/T Perturbation Sweep (mode=''xy'', dk=0.050e-6)', 'FontSize', 13);
exportgraphics(fig2, fullfile(img_dir, 'rt_sweep.png'), 'Resolution', 150);
fprintf('Saved: rt_sweep.png\n\n');

%% ================================================================
%  Section 4: Cross-coupling — holding one scale wrong
%  ================================================================
fprintf('--- Section 4: Cross-Coupling (holding one k wrong) ---\n\n');

dk_cross = [0.010, 0.025, 0.050, 0.100, 0.200, 0.500] * 1e-6;
n_cross = length(dk_cross);

cross = struct();
cross.dk = dk_cross;
cross.kx_err_solve_x  = zeros(1, n_cross);
cross.ky_held_err     = zeros(1, n_cross);
cross.dac_err_solve_x = zeros(1, n_cross);
cross.dac_err_solve_xy = zeros(1, n_cross);

for ci = 1:n_cross
    dk_i = dk_cross(ci);
    pv_gen = params_nom;
    pv_gen(26) = kx_nom - dk_i;
    pv_gen(27) = ky_nom + dk_i;

    [dacs, ~] = functional.solve_projection(pv_gen, (R_true * pts_world' + T_true)', 4, false);

    % Solve 'x' only (k_y held at nominal = wrong)
    [~, ~, err_x, pv_x, ~] = functional.register_lsq_scale( ...
        dacs, pts_world, params_nom, errorthres, 'x');
    cross.kx_err_solve_x(ci) = abs(pv_x(26) - pv_gen(26));
    cross.ky_held_err(ci) = abs(params_nom(27) - pv_gen(27));  % error from holding wrong
    cross.dac_err_solve_x(ci) = err_x;

    % Solve 'xy' (both free) for comparison
    [~, ~, err_xy, ~, ~] = functional.register_lsq_scale( ...
        dacs, pts_world, params_nom, errorthres, 'xy');
    cross.dac_err_solve_xy(ci) = err_xy;

    fprintf('  dk=%.3e: solve ''x'': kx_err=%.2e, DAC=%.4f | solve ''xy'': DAC=%.6f\n', ...
        dk_i, cross.kx_err_solve_x(ci), err_x, err_xy);
end
fprintf('\n');

% Plot: cross-coupling
fig3 = figure('Position', [100 100 900 400], 'Visible', 'off');
dk_cross_pct = dk_cross / abs(kx_nom) * 100;

subplot(1,2,1);
semilogy(dk_cross_pct, cross.dac_err_solve_x, 'ro-', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
semilogy(dk_cross_pct, cross.dac_err_solve_xy, 'b^-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('dk perturbation (% of nominal k)');
ylabel('Mean DAC error');
title('Residual DAC Error');
legend('solve ''x'' (k_y wrong)', 'solve ''xy'' (both free)', 'Location', 'best');
grid on;

subplot(1,2,2);
semilogy(dk_cross_pct, cross.kx_err_solve_x, 'ro-', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
semilogy(dk_cross_pct, cross.ky_held_err, 'ks--', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('dk perturbation (% of nominal k)');
ylabel('Scale error (rad/count)');
title('Scale Errors When k_y Held Wrong');
legend('k_x recovery error', 'k_y held-wrong error', 'Location', 'best');
grid on;

sgtitle('Section 4: Cross-Coupling (one scale held at wrong value)', 'FontSize', 13);
exportgraphics(fig3, fullfile(img_dir, 'cross_coupling.png'), 'Resolution', 150);
fprintf('Saved: cross_coupling.png\n\n');

%% ================================================================
%  Section 5: Grid density effect
%  ================================================================
fprintf('--- Section 5: Grid Density Effect ---\n\n');

grid_sizes = [4, 6, 8, 10, 15, 20];
n_grid = length(grid_sizes);

grid_sweep = struct();
grid_sweep.n = grid_sizes;
grid_sweep.kx_err = zeros(1, n_grid);
grid_sweep.ky_err = zeros(1, n_grid);
grid_sweep.R_err  = zeros(1, n_grid);
grid_sweep.T_err  = zeros(1, n_grid);

pv_gen = params_nom;
pv_gen(26) = kx_nom - dk;
pv_gen(27) = ky_nom + dk;

for gi = 1:n_grid
    ng = grid_sizes(gi);
    [Xgi, Ygi] = meshgrid(linspace(-40, 40, ng), linspace(-40, 40, ng));
    pts_i = [Xgi(:), Ygi(:), zeros(ng^2, 1)];

    [dacs, ~] = functional.solve_projection(pv_gen, (R_true * pts_i' + T_true)', 4, false);
    [R_rec, T_rec, ~, pv_rec, ~] = functional.register_lsq_scale( ...
        dacs, pts_i, params_nom, errorthres, 'xy');

    grid_sweep.kx_err(gi) = abs(pv_rec(26) - pv_gen(26));
    grid_sweep.ky_err(gi) = abs(pv_rec(27) - pv_gen(27));
    grid_sweep.R_err(gi)  = norm(R_rec - R_true, 'fro');
    grid_sweep.T_err(gi)  = norm(T_rec - T_true);

    fprintf('  %dx%d (%d pts): kx_err=%.2e  ky_err=%.2e  R_err=%.2e  T_err=%.2e\n', ...
        ng, ng, ng^2, grid_sweep.kx_err(gi), grid_sweep.ky_err(gi), ...
        grid_sweep.R_err(gi), grid_sweep.T_err(gi));
end
fprintf('\n');

% Plot: grid density
fig4 = figure('Position', [100 100 900 400], 'Visible', 'off');

subplot(1,2,1);
semilogy(grid_sizes.^2, grid_sweep.kx_err, 'bo-', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
semilogy(grid_sizes.^2, grid_sweep.ky_err, 'rs-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('Number of grid points');
ylabel('Recovery error (rad/count)');
title('Scale Recovery vs Grid Density');
legend('k_x error', 'k_y error', 'Location', 'best');
grid on;

subplot(1,2,2);
semilogy(grid_sizes.^2, grid_sweep.R_err, 'bo-', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
semilogy(grid_sizes.^2, grid_sweep.T_err, 'rs-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('Number of grid points');
ylabel('Recovery error');
title('R/T Recovery vs Grid Density');
legend('R error (Frob)', 'T error (in)', 'Location', 'best');
grid on;

sgtitle('Section 5: Grid Density Effect (mode=''xy'', dk=0.050e-6)', 'FontSize', 13);
exportgraphics(fig4, fullfile(img_dir, 'grid_density.png'), 'Resolution', 150);
fprintf('Saved: grid_density.png\n\n');

%% ================================================================
%  Save results
%  ================================================================
save(fullfile(script_dir, 'report_results.mat'), ...
    'baseline', 'sweep_dk', 'sweep_rt', 'cross', 'grid_sweep', ...
    'params_nom', 'kx_nom', 'ky_nom', 'R_true', 'T_true');
fprintf('Saved: report_results.mat\n');

fprintf('\n==============================================================\n');
fprintf(' Report complete. Figures saved to:\n');
fprintf('   %s\n', img_dir);
fprintf('==============================================================\n');
