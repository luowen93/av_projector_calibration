% test_combined_modes.m
%
% Tests solver modes that include galvo slope (k) parameters:
% 'slopegalvo', 'arkslope', and 'arkdirslope'.
% Verifies parameter recovery using calibrate_joint with synthetic data.

clear; clc; close all;

if ~isdeployed
    addpath('..');
end

fprintf('=== Testing Slope Solver Modes: slopegalvo, arkslope, arkdirslope ===\n\n');

%% 1. Setup synthetic data

GRID_SIZE = 15;
Z_PLANE = -120;
XY_MIN = -50;
XY_MAX = 50;

x_coords = linspace(XY_MIN, XY_MAX, GRID_SIZE);
y_coords = linspace(XY_MIN, XY_MAX, GRID_SIZE);
[X, Y] = meshgrid(x_coords, y_coords);
grid_points_ags = [X(:), Y(:), repmat(Z_PLANE, GRID_SIZE^2, 1)];

fprintf('Grid: %dx%d = %d points at Z=%.0f inches\n\n', ...
    GRID_SIZE, GRID_SIZE, size(grid_points_ags,1), Z_PLANE);

%% 2. Create nominal and perturbed parameters

params_nominal = create_nominal_params_vec();

% Perturb direction AND slope parameters
params_true = params_nominal;
params_true(1) = params_nominal(1) + 0.005;       % LIR theta: +5 mrad
params_true(2) = params_nominal(2) - 0.003;       % LIR phi:   -3 mrad
params_true(4) = params_nominal(4) + 0.010;       % LIR y:     +10 mil
params_true(5) = params_nominal(5) - 0.008;       % LIR z:     -8 mil
params_true(7) = params_nominal(7) + 0.002;       % XGalvo phi: +2 mrad
params_true(26) = params_nominal(26) * 1.02;      % XGalvo k:  +2%
params_true(27) = params_nominal(27) * 0.98;      % YGalvo k:  -2%

fprintf('Parameter perturbations (true - nominal):\n');
fprintf('  LIR Theta (1):   %+.3e rad\n', params_true(1) - params_nominal(1));
fprintf('  LIR Phi   (2):   %+.3e rad\n', params_true(2) - params_nominal(2));
fprintf('  LIR Y     (4):   %+.3e in\n',  params_true(4) - params_nominal(4));
fprintf('  LIR Z     (5):   %+.3e in\n',  params_true(5) - params_nominal(5));
fprintf('  XGalvo Phi(7):   %+.3e rad\n', params_true(7) - params_nominal(7));
fprintf('  XGalvo K (26):   %+.3e rad/ct\n', params_true(26) - params_nominal(26));
fprintf('  YGalvo K (27):   %+.3e rad/ct\n\n', params_true(27) - params_nominal(27));

%% 3. Generate DACs using TRUE parameters

[dacs_true, flag] = functional.solve_projection(params_true, grid_points_ags, 4);
if flag.value ~= 0
    error('DAC generation failed: %s', flag.desc);
end
fprintf('Generated %d DAC measurements using true parameters\n\n', size(dacs_true,1));

%% 4. Apply coordinate transform

angle = deg2rad(2);
R_world = [cos(angle), -sin(angle), 0;
           sin(angle),  cos(angle), 0;
           0,           0,          1];
T_world = [0.5; -0.3; 0.1];

grid_points_world = (R_world' * (grid_points_ags' - T_world))';
fprintf('Coordinate transform: %.1f deg rotation, [%.2f, %.2f, %.2f] in translation\n\n', ...
    rad2deg(angle), T_world);

%% 5. Test slopegalvo (slopes only)

fprintf('=== Test 0: slopegalvo (2 params: XGalvo k, YGalvo k) ===\n\n');

% slopegalvo only optimizes k values
params_true_slope = params_nominal;
params_true_slope(26) = params_nominal(26) * 1.02;
params_true_slope(27) = params_nominal(27) * 0.98;

[dacs_slope, flag] = functional.solve_projection(params_true_slope, grid_points_ags, 4);
if flag.value ~= 0
    error('DAC generation failed: %s', flag.desc);
end
grid_world_slope = (R_world' * (grid_points_ags' - T_world))';

fprintf('Running calibrate_joint with slopegalvo...\n');
tic;
[params_slope, R_slope, T_slope, err_slope] = functional.calibrate_joint(...
    params_nominal, 'slopegalvo', {dacs_slope}, {grid_world_slope});
time_slope = toc;

fprintf('\n--- slopegalvo Results ---\n');
fprintf('Parameter          Nominal         True            Recovered       Error\n');
fprintf('------------------------------------------------------------------------\n');
print_param('XGalvo K (26)', params_nominal(26), params_true_slope(26), params_slope(26));
print_param('YGalvo K (27)', params_nominal(27), params_true_slope(27), params_slope(27));
fprintf('------------------------------------------------------------------------\n');
fprintf('Mean DAC error: %.6f\n', err_slope);
fprintf('Time: %.2f sec\n', time_slope);
fprintf('R recovery error: %.2e\n', norm(R_slope{1} - R_world, 'fro'));
fprintf('T recovery error: %.2e in\n\n', norm(T_slope{1} - T_world));

%% 6. Test arkdirslope (direction + slopes, no position)

fprintf('=== Test 1: arkdirslope (5 params: LIR theta/phi, XGalvo phi, XGalvo k, YGalvo k) ===\n\n');

% arkdirslope does NOT optimize LIR y,z so use params_true without position perturbation
params_true_dirslope = params_nominal;
params_true_dirslope(1) = params_nominal(1) + 0.005;
params_true_dirslope(2) = params_nominal(2) - 0.003;
params_true_dirslope(7) = params_nominal(7) + 0.002;
params_true_dirslope(26) = params_nominal(26) * 1.02;
params_true_dirslope(27) = params_nominal(27) * 0.98;

[dacs_dirslope, flag] = functional.solve_projection(params_true_dirslope, grid_points_ags, 4);
if flag.value ~= 0
    error('DAC generation failed: %s', flag.desc);
end
grid_world_dirslope = (R_world' * (grid_points_ags' - T_world))';

fprintf('Running calibrate_joint with arkdirslope...\n');
tic;
[params_dirslope, R_dirslope, T_dirslope, err_dirslope] = functional.calibrate_joint(...
    params_nominal, 'arkdirslope', {dacs_dirslope}, {grid_world_dirslope});
time_dirslope = toc;

fprintf('\n--- arkdirslope Results ---\n');
fprintf('Parameter          Nominal         True            Recovered       Error\n');
fprintf('------------------------------------------------------------------------\n');
print_param('LIR Theta (1)', params_nominal(1), params_true_dirslope(1), params_dirslope(1));
print_param('LIR Phi   (2)', params_nominal(2), params_true_dirslope(2), params_dirslope(2));
print_param('XGalvo Phi(7)', params_nominal(7), params_true_dirslope(7), params_dirslope(7));
print_param('XGalvo K (26)', params_nominal(26), params_true_dirslope(26), params_dirslope(26));
print_param('YGalvo K (27)', params_nominal(27), params_true_dirslope(27), params_dirslope(27));
fprintf('------------------------------------------------------------------------\n');
fprintf('Mean DAC error: %.6f\n', err_dirslope);
fprintf('Time: %.2f sec\n', time_dirslope);
fprintf('R recovery error: %.2e\n', norm(R_dirslope{1} - R_world, 'fro'));
fprintf('T recovery error: %.2e in\n\n', norm(T_dirslope{1} - T_world));

%% 6. Test arkslope (direction + position + slopes)

fprintf('=== Test 2: arkslope (7 params: LIR theta/phi/y/z, XGalvo phi, XGalvo k, YGalvo k) ===\n\n');

% arkslope uses all perturbations including LIR y,z
[dacs_arkslope, flag] = functional.solve_projection(params_true, grid_points_ags, 4);
if flag.value ~= 0
    error('DAC generation failed: %s', flag.desc);
end
grid_world_arkslope = (R_world' * (grid_points_ags' - T_world))';

fprintf('Running calibrate_joint with arkslope...\n');
tic;
[params_arkslope, R_arkslope, T_arkslope, err_arkslope] = functional.calibrate_joint(...
    params_nominal, 'arkslope', {dacs_arkslope}, {grid_world_arkslope});
time_arkslope = toc;

fprintf('\n--- arkslope Results ---\n');
fprintf('Parameter          Nominal         True            Recovered       Error\n');
fprintf('------------------------------------------------------------------------\n');
print_param('LIR Theta (1)', params_nominal(1), params_true(1), params_arkslope(1));
print_param('LIR Phi   (2)', params_nominal(2), params_true(2), params_arkslope(2));
print_param('LIR Y     (4)', params_nominal(4), params_true(4), params_arkslope(4));
print_param('LIR Z     (5)', params_nominal(5), params_true(5), params_arkslope(5));
print_param('XGalvo Phi(7)', params_nominal(7), params_true(7), params_arkslope(7));
print_param('XGalvo K (26)', params_nominal(26), params_true(26), params_arkslope(26));
print_param('YGalvo K (27)', params_nominal(27), params_true(27), params_arkslope(27));
fprintf('------------------------------------------------------------------------\n');
fprintf('Mean DAC error: %.6f\n', err_arkslope);
fprintf('Time: %.2f sec\n', time_arkslope);
fprintf('R recovery error: %.2e\n', norm(R_arkslope{1} - R_world, 'fro'));
fprintf('T recovery error: %.2e in\n\n', norm(T_arkslope{1} - T_world));

%% 7. Summary

fprintf('=== SUMMARY ===\n\n');

PARAM_TOL = 1e-4;
K_TOL = 1e-12;  % k values are ~1e-6 so relative tolerance

% slopegalvo checks
errs_slope = [...
    abs(params_slope(26) - params_true_slope(26)), ...
    abs(params_slope(27) - params_true_slope(27))];
pass_slope = all(errs_slope < K_TOL);

% arkdirslope checks
errs_dirslope = [...
    abs(params_dirslope(1) - params_true_dirslope(1)), ...
    abs(params_dirslope(2) - params_true_dirslope(2)), ...
    abs(params_dirslope(7) - params_true_dirslope(7)), ...
    abs(params_dirslope(26) - params_true_dirslope(26)), ...
    abs(params_dirslope(27) - params_true_dirslope(27))];

pass_dirslope_angles = all(errs_dirslope(1:3) < PARAM_TOL);
pass_dirslope_k = all(errs_dirslope(4:5) < K_TOL);
pass_dirslope = pass_dirslope_angles && pass_dirslope_k;

% arkslope checks
errs_arkslope = [...
    abs(params_arkslope(1) - params_true(1)), ...
    abs(params_arkslope(2) - params_true(2)), ...
    abs(params_arkslope(4) - params_true(4)), ...
    abs(params_arkslope(5) - params_true(5)), ...
    abs(params_arkslope(7) - params_true(7)), ...
    abs(params_arkslope(26) - params_true(26)), ...
    abs(params_arkslope(27) - params_true(27))];

pass_arkslope_angles = all(errs_arkslope([1,2,5]) < PARAM_TOL);
pass_arkslope_pos = all(errs_arkslope(3:4) < PARAM_TOL);
pass_arkslope_k = all(errs_arkslope(6:7) < K_TOL);
pass_arkslope = pass_arkslope_angles && pass_arkslope_pos && pass_arkslope_k;

fprintf('Tolerances: angles/position < %.0e, k < %.0e\n\n', PARAM_TOL, K_TOL);
fprintf('  slopegalvo:  %s  (max error = %.2e)\n', bool2str(pass_slope), max(errs_slope));
fprintf('  arkdirslope: %s  (max error = %.2e)\n', bool2str(pass_dirslope), max(errs_dirslope));
fprintf('  arkslope:    %s  (max error = %.2e)\n\n', bool2str(pass_arkslope), max(errs_arkslope));

if pass_slope && pass_dirslope && pass_arkslope
    fprintf('*** All slope mode tests PASSED ***\n');
else
    fprintf('*** Some tests FAILED ***\n');
end

%% Helper functions

function print_param(name, nominal, true_val, recovered)
    err = recovered - true_val;
    fprintf('%-18s %+.8e  %+.8e  %+.8e  %+.2e\n', name, nominal, true_val, recovered, err);
end

function s = bool2str(b)
    if b
        s = 'PASS';
    else
        s = 'FAIL';
    end
end

function params_vec = create_nominal_params_vec()
    params_vec = zeros(1, 41);

    % inputRay
    params_vec(1) = 0;        % theta
    params_vec(2) = pi/2;     % phi
    params_vec(3:5) = [0, 0, 0];

    % xGalvo
    params_vec(6) = 0;
    params_vec(7) = pi;
    params_vec(8:10) = [1.1938/sqrt(2), -1.1938/sqrt(2), 0];
    params_vec(26) = -8.0e-06;

    % yGalvo
    params_vec(11) = 0;
    params_vec(12) = pi/2;
    params_vec(13:15) = [0, 15.500756, -0.710099];
    params_vec(27) = -8.0e-06;

    % xMirror
    params_vec(16) = 3/4*pi;
    params_vec(17) = pi/2;
    params_vec(18:20) = [0, 0, 0];

    % yMirror
    params_vec(21) = 3/2*pi;
    params_vec(22) = deg2rad(53.5);
    params_vec(23:25) = [0, 14.5411115, 0];

    % cubic terms
    params_vec(36:41) = 0;
end
