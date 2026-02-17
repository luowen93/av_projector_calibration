% test_calibrate_joint.m
%
% Tests the joint R/T + parameter optimization (calibrate_joint) against
% the alternating approach (calibrate) to verify it solves the compensation
% artifact problem.

clear; clc; close all;

if ~isdeployed
    addpath('..');
end

fprintf('=== Testing Joint R/T + Parameter Optimization ===\n\n');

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

% Perturb LIR theta and phi (the problematic case)
PERTURBATION = 5e-3;  % 5 milliradians
params_true = params_nominal;
params_true(1) = params_nominal(1) + PERTURBATION;  % LIR theta
params_true(2) = params_nominal(2) - PERTURBATION;  % LIR phi

fprintf('Parameter perturbations:\n');
fprintf('  LIR Theta: %.6f -> %.6f (delta = %+.3e rad)\n', ...
    params_nominal(1), params_true(1), PERTURBATION);
fprintf('  LIR Phi:   %.6f -> %.6f (delta = %+.3e rad)\n\n', ...
    params_nominal(2), params_true(2), -PERTURBATION);

%% 3. Generate DACs using TRUE parameters (in AGS frame)

[dacs_true, flag] = functional.solve_projection(params_true, grid_points_ags, 4);
if flag.value ~= 0
    error('DAC generation failed: %s', flag.desc);
end
fprintf('Generated %d DAC measurements using true parameters\n\n', size(dacs_true,1));

%% 4. Transform world points to simulate different coordinate system

% Create a small rotation and translation (simulating real-world offset)
angle = deg2rad(2);  % 2 degree rotation around Z
R_world = [cos(angle), -sin(angle), 0;
           sin(angle),  cos(angle), 0;
           0,           0,          1];
T_world = [0.5; -0.3; 0.1];  % Small translation in inches

% Transform points: world_pts = R_world' * (ags_pts - T_world)
% So: ags_pts = R_world * world_pts + T_world
grid_points_world = (R_world' * (grid_points_ags' - T_world))';

fprintf('Applied coordinate transform:\n');
fprintf('  Rotation: %.1f degrees around Z\n', rad2deg(angle));
fprintf('  Translation: [%.2f, %.2f, %.2f] inches\n\n', T_world);

%% 5. Test Case A: Identity transform (should work for both methods)

fprintf('=== Test A: Identity Transform (AGS frame data) ===\n\n');

% Test alternating method
fprintf('Running alternating calibrate (5 iterations)...\n');
tic;
[params_alt_A, R_alt_A, T_alt_A, err_alt_A] = functional.calibrate(...
    params_nominal, 'arkdir', {dacs_true}, {grid_points_ags}, 5);
time_alt_A = toc;

% Test joint method
fprintf('\nRunning joint calibrate_joint...\n');
tic;
[params_joint_A, R_joint_A, T_joint_A, err_joint_A] = functional.calibrate_joint(...
    params_nominal, 'arkdir', {dacs_true}, {grid_points_ags});
time_joint_A = toc;

% Report results
fprintf('\n--- Test A Results (Identity Transform) ---\n');
fprintf('                    Alternating      Joint          True\n');
fprintf('LIR Theta:          %+.6f       %+.6f       %+.6f\n', ...
    params_alt_A(1), params_joint_A(1), params_true(1));
fprintf('LIR Phi:            %+.6f       %+.6f       %+.6f\n', ...
    params_alt_A(2), params_joint_A(2), params_true(2));
fprintf('XGalvo Phi:         %+.6f       %+.6f       %+.6f\n', ...
    params_alt_A(7), params_joint_A(7), params_true(7));
fprintf('Mean DAC Error:     %.6f         %.6f\n', err_alt_A, err_joint_A);
fprintf('Time (sec):         %.2f             %.2f\n', time_alt_A, time_joint_A);

% Parameter recovery errors
err_theta_alt_A = params_alt_A(1) - params_true(1);
err_phi_alt_A = params_alt_A(2) - params_true(2);
err_theta_joint_A = params_joint_A(1) - params_true(1);
err_phi_joint_A = params_joint_A(2) - params_true(2);

fprintf('\nParameter Recovery Errors:\n');
fprintf('  Alternating: theta=%.2e, phi=%.2e\n', err_theta_alt_A, err_phi_alt_A);
fprintf('  Joint:       theta=%.2e, phi=%.2e\n', err_theta_joint_A, err_phi_joint_A);

%% 6. Test Case B: Non-identity transform (alternating should fail, joint should work)

fprintf('\n\n=== Test B: Non-Identity Transform (World frame data) ===\n\n');

% Test alternating method
fprintf('Running alternating calibrate (5 iterations)...\n');
tic;
[params_alt_B, R_alt_B, T_alt_B, err_alt_B] = functional.calibrate(...
    params_nominal, 'arkdir', {dacs_true}, {grid_points_world}, 5);
time_alt_B = toc;

% Test joint method
fprintf('\nRunning joint calibrate_joint...\n');
tic;
[params_joint_B, R_joint_B, T_joint_B, err_joint_B] = functional.calibrate_joint(...
    params_nominal, 'arkdir', {dacs_true}, {grid_points_world});
time_joint_B = toc;

% Report results
fprintf('\n--- Test B Results (Non-Identity Transform) ---\n');
fprintf('                    Alternating      Joint          True\n');
fprintf('LIR Theta:          %+.6f       %+.6f       %+.6f\n', ...
    params_alt_B(1), params_joint_B(1), params_true(1));
fprintf('LIR Phi:            %+.6f       %+.6f       %+.6f\n', ...
    params_alt_B(2), params_joint_B(2), params_true(2));
fprintf('XGalvo Phi:         %+.6f       %+.6f       %+.6f\n', ...
    params_alt_B(7), params_joint_B(7), params_true(7));
fprintf('Mean DAC Error:     %.6f         %.6f\n', err_alt_B, err_joint_B);
fprintf('Time (sec):         %.2f             %.2f\n', time_alt_B, time_joint_B);

% Parameter recovery errors
err_theta_alt_B = params_alt_B(1) - params_true(1);
err_phi_alt_B = params_alt_B(2) - params_true(2);
err_theta_joint_B = params_joint_B(1) - params_true(1);
err_phi_joint_B = params_joint_B(2) - params_true(2);

fprintf('\nParameter Recovery Errors:\n');
fprintf('  Alternating: theta=%.2e, phi=%.2e\n', err_theta_alt_B, err_phi_alt_B);
fprintf('  Joint:       theta=%.2e, phi=%.2e\n', err_theta_joint_B, err_phi_joint_B);

% Check recovered transforms
fprintf('\nRecovered Transform (Joint):\n');
fprintf('  R deviation from true: %.6f (Frobenius norm)\n', ...
    norm(R_joint_B{1} - R_world, 'fro'));
fprintf('  T deviation from true: %.6f inches\n', ...
    norm(T_joint_B{1} - T_world));

%% 7. Summary

fprintf('\n\n=== SUMMARY ===\n');
fprintf('Test A (Identity): Both methods should recover parameters well\n');
fprintf('Test B (Transform): Joint should recover parameters; Alternating may fail\n\n');

% Success criteria
PARAM_TOL = 1e-4;  % Tolerance for parameter recovery

pass_alt_A = abs(err_theta_alt_A) < PARAM_TOL && abs(err_phi_alt_A) < PARAM_TOL;
pass_joint_A = abs(err_theta_joint_A) < PARAM_TOL && abs(err_phi_joint_A) < PARAM_TOL;
pass_joint_B = abs(err_theta_joint_B) < PARAM_TOL && abs(err_phi_joint_B) < PARAM_TOL;

fprintf('Results (tolerance = %.0e):\n', PARAM_TOL);
fprintf('  Test A Alternating: %s\n', bool2str(pass_alt_A));
fprintf('  Test A Joint:       %s\n', bool2str(pass_joint_A));
fprintf('  Test B Joint:       %s\n', bool2str(pass_joint_B));

if pass_joint_A && pass_joint_B
    fprintf('\n*** Joint optimization PASSED all tests ***\n');
else
    fprintf('\n*** Some tests FAILED ***\n');
end

%% Helper functions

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
    params_vec(3) = 0;        % x
    params_vec(4) = 0;        % y
    params_vec(5) = 0;        % z

    % xGalvo
    params_vec(6) = 0;                    % theta
    params_vec(7) = pi;                   % phi
    params_vec(8) = 1.1938/sqrt(2);       % x
    params_vec(9) = -1.1938/sqrt(2);      % y
    params_vec(10) = 0;                   % z
    params_vec(26) = -8.0e-06;            % k

    % yGalvo
    params_vec(11) = 0;                   % theta
    params_vec(12) = pi/2;                % phi
    params_vec(13) = 0;                   % x
    params_vec(14) = 15.500756;           % y
    params_vec(15) = -0.710099;           % z
    params_vec(27) = -8.0e-06;            % k

    % xMirror
    params_vec(16) = 3/4*pi;              % theta
    params_vec(17) = pi/2;                % phi
    params_vec(18) = 0;                   % x
    params_vec(19) = 0;                   % y
    params_vec(20) = 0;                   % z

    % yMirror
    params_vec(21) = 3/2*pi;              % theta
    params_vec(22) = deg2rad(53.5);       % phi
    params_vec(23) = 0;                   % x
    params_vec(24) = 14.5411115;          % y
    params_vec(25) = 0;                   % z

    % cubic terms
    params_vec(36:38) = [0, 0, 0];
    params_vec(39:41) = [0, 0, 0];
end
