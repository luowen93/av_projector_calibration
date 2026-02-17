% test_ark_solver_functional.m
%
% This script verifies the 'ark' calibration method using the joint optimization
% (calibrate_joint). It tests the solver's ability to recover known parameter
% perturbations using synthetically generated data with a non-identity coordinate
% transform, demonstrating the joint solver's advantage over alternating methods.

clear; clc; close all;

% Add project root to path to access packages, assuming script is in 'tests'
if ~isdeployed
    addpath('..');
end

fprintf('=== Functional ARK Calibration Solver Test (Joint Optimization) ===\n\n');

%% 1. Define Synthetic Data and Test Parameters

% Grid parameters for synthetic data
GRID_SIZE = 20;
Z_PLANE = -120; % inches
XY_MIN = -60;   % inches
XY_MAX = 60;    % inches

% Perturbation values for testing
ANGULAR_PERTURBATION = 5e-3; % 5 milliradians
LINEAR_PERTURBATION = 0.05;  % 0.05 inches (approx 1.27 mm)

% Create the grid of points in AGS (projector) frame
x_coords = linspace(XY_MIN, XY_MAX, GRID_SIZE);
y_coords = linspace(XY_MIN, XY_MAX, GRID_SIZE);
[X, Y] = meshgrid(x_coords, y_coords);
grid_points_ags = [X(:), Y(:), repmat(Z_PLANE, GRID_SIZE^2, 1)];

fprintf('Generated a %d x %d grid of %d synthetic points at Z = %d inches.\n', ...
    GRID_SIZE, GRID_SIZE, size(grid_points_ags, 1), Z_PLANE);

% Create coordinate transform (simulates real-world measurement frame offset)
angle = deg2rad(3);  % 3 degree rotation around Z
R_true = [cos(angle), -sin(angle), 0;
    sin(angle),  cos(angle), 0;
    0,           0,          1];
T_true = [0.8; -100.5; 0.2];  % Translation in inches

% Transform points to "world" frame: world_pts = R' * (ags_pts - T)
grid_points_world = (R_true' * (grid_points_ags' - T_true))';

fprintf('Applied coordinate transform: %.1f deg rotation, [%.2f, %.2f, %.2f] inch translation\n\n', ...
    rad2deg(angle), T_true(1), T_true(2), T_true(3));

% Define ALL parameters to test for 'ark' calibration method
% Format: {Name, params_vec_index, Perturbation, Unit}
% Mapping:
%   inputRay(1) theta -> params_vec(1)
%   inputRay(2) phi   -> params_vec(2)
%   inputRay(4) y     -> params_vec(4)
%   inputRay(5) z     -> params_vec(5)
%   xGalvo(2) phi     -> params_vec(7)
params_to_test = {
    {'LaserInputRayTheta', 1, ANGULAR_PERTURBATION, 'rad'}, ...
    {'LaserInputRayPhi',   2, ANGULAR_PERTURBATION, 'rad'}, ...
    {'LaserInputRayY',     4, LINEAR_PERTURBATION,  'in'}, ...
    {'LaserInputRayZ',     5, LINEAR_PERTURBATION,  'in'}, ...
    {'XGalvoAxisPhi',      7, ANGULAR_PERTURBATION, 'rad'}, ...
    };

% Define the parameter indices that 'ark' calibration method solves for
ark_param_indices = [1, 2, 4, 5, 7];
ark_param_names = {'LIR Theta', 'LIR Phi', 'LIR Y', 'LIR Z', 'XG Phi'};

%% 2. Run Test Loop

fprintf('--- Running Parameter Recovery Tests (using calibrate_joint with ''ark'') ---\n');
fprintf('Note: Data generated in AGS frame, solver receives world frame points\n\n');

% Tolerance for pass/fail
ANGULAR_TOL = 1e-6;  % radians
LINEAR_TOL = 1e-6;   % inches

% Track results
n_tests = 0;
n_passed = 0;

% Print table header
fprintf('------------------------------------------------------------------------------------------------------------------------------------------------\n');
fprintf('%-30s %12s %12s %12s %12s %12s %10s %8s\n', ...
    'Perturbed Parameter', 'Err:Theta', 'Err:Phi', 'Err:Y', 'Err:Z', 'Err:XGPhi', 'DAC Err', 'Status');
fprintf('------------------------------------------------------------------------------------------------------------------------------------------------\n');

% Loop through each parameter defined above
for i = 1:length(params_to_test)
    param_info = params_to_test{i};
    param_name = param_info{1};
    param_idx = param_info{2};
    param_unit = param_info{4};
    
    % Test for both positive and negative perturbations
    for sign_val = [1, -1]
        perturbation = sign_val * param_info{3};
        n_tests = n_tests + 1;
        
        % a. Create nominal parameter vector
        params_nominal = create_nominal_params_vec();
        
        % Get nominal values for all ark parameters
        nominal_ark_values = params_nominal(ark_param_indices);
        
        % Initialize target values with nominals
        target_ark_values = nominal_ark_values;
        
        % b. Create modified parameter vector with perturbation
        params_true = params_nominal;
        params_true(param_idx) = params_nominal(param_idx) + perturbation;
        
        % Update target value for the currently perturbed parameter
        for k = 1:length(ark_param_indices)
            if ark_param_indices(k) == param_idx
                target_ark_values(k) = params_true(param_idx);
                break;
            end
        end
        
        % c. Generate synthetic DAC data using TRUE parameters in AGS frame
        try
            [dacs, dac_flag] = functional.solve_projection(params_true, grid_points_ags, 4);
            
            if dac_flag.value ~= 0
                error('DAC calculation failed: %s', dac_flag.desc);
            end
        catch ME
            fprintf('%-30s ERROR during DAC generation: %s\n', param_name, ME.message);
            continue;
        end
        
        % d. Create solver parameter vector (starts from nominal - not true!)
        params_solver = params_nominal;
        
        % e. Calibrate using joint optimization with WORLD frame points
        % The solver must recover both the parameters AND the R/T transform
        try
            [params_solved, R_solved, T_solved, mean_error] = functional.calibrate_joint(...
                params_solver, 'ark', {dacs}, {grid_points_world});
        catch ME
            fprintf('%-30s ERROR during calibration: %s\n', param_name, ME.message);
            continue;
        end
        
        % f. Retrieve and report results for all ark parameters
        solved_ark_values = params_solved(ark_param_indices);
        
        % Calculate errors for all ark parameters
        error_ark_values = solved_ark_values - target_ark_values;
        
        % Check pass/fail based on parameter type
        is_angular = [true, true, false, false, true];  % theta, phi, Y, Z, XGPhi
        passed = true;
        for k = 1:length(error_ark_values)
            if is_angular(k)
                if abs(error_ark_values(k)) > ANGULAR_TOL
                    passed = false;
                end
            else
                if abs(error_ark_values(k)) > LINEAR_TOL
                    passed = false;
                end
            end
        end
        
        if passed
            n_passed = n_passed + 1;
            status = 'PASS';
        else
            status = 'FAIL';
        end
        
        % Format row header
        if sign_val > 0
            row_header = sprintf('%s (+%.1e %s)', param_name, abs(perturbation), param_unit);
        else
            row_header = sprintf('%s (-%.1e %s)', param_name, abs(perturbation), param_unit);
        end
        
        fprintf('%-30s %12.2e %12.2e %12.2e %12.2e %12.2e %10.2e %8s\n', ...
            row_header, error_ark_values(1), error_ark_values(2), error_ark_values(3), ...
            error_ark_values(4), error_ark_values(5), mean_error, status);
        
    end % End sign_val loop
end % End param_info loop
fprintf('------------------------------------------------------------------------------------------------------------------------------------------------\n');

%% 3. Summary

fprintf('\n=== SUMMARY ===\n');
fprintf('Tests passed: %d / %d\n', n_passed, n_tests);
if n_passed == n_tests
    fprintf('*** ALL TESTS PASSED ***\n');
else
    fprintf('*** SOME TESTS FAILED ***\n');
end


%% Helper function to create nominal parameter vector from AvProjector defaults
function params_vec = create_nominal_params_vec()
% Creates a 41-element parameter vector with AvProjector default values
%
% Parameter vector structure:
%   1-5:   inputRay (theta, phi, x, y, z)
%   6-10:  xGalvo (theta, phi, x, y, z) - axis direction and point
%   11-15: yGalvo (theta, phi, x, y, z) - axis direction and point
%   16-20: xMirror (theta, phi, x, y, z)
%   21-25: yMirror (theta, phi, x, y, z)
%   26:    xGalvo k (radians per count)
%   27:    yGalvo k (radians per count)
%   28-35: (unused/reserved)
%   36-38: x_cubic
%   39-41: y_cubic

params_vec = zeros(1, 41);

% AvProjector default values:
% inputRay = [[0, pi/2], [0, 0, 0]]
params_vec(1) = 0;        % theta
params_vec(2) = pi/2;     % phi
params_vec(3) = 0;        % x
params_vec(4) = 0;        % y
params_vec(5) = 0;        % z

% xGalvo = [[-8.0e-06], [0, pi], [1.1938/sqrt(2), -1.1938/sqrt(2), 0]]
params_vec(6) = 0;                    % theta
params_vec(7) = pi;                   % phi
params_vec(8) = 1.1938/sqrt(2);       % x
params_vec(9) = -1.1938/sqrt(2);      % y
params_vec(10) = 0;                   % z
params_vec(26) = -8.0e-06;            % k (radians per count)

% yGalvo = [[-8.0e-06], [0, pi/2], [0, 15.500756, -0.710099]]
params_vec(11) = 0;                   % theta
params_vec(12) = pi/2;                % phi
params_vec(13) = 0;                   % x
params_vec(14) = 15.500756;           % y
params_vec(15) = -0.710099;           % z
params_vec(27) = -8.0e-06;            % k (radians per count)

% xMirror = [[3/4*pi, pi/2], [0, 0, 0]]
params_vec(16) = 3/4*pi;              % theta
params_vec(17) = pi/2;                % phi
params_vec(18) = 0;                   % x
params_vec(19) = 0;                   % y
params_vec(20) = 0;                   % z

% yMirror = [[3/2*pi, deg2rad(53.5)], [0, 14.5411115, 0]]
params_vec(21) = 3/2*pi;              % theta
params_vec(22) = deg2rad(53.5);       % phi
params_vec(23) = 0;                   % x
params_vec(24) = 14.5411115;          % y
params_vec(25) = 0;                   % z

% x_cubic and y_cubic - empty/zero by default
params_vec(36:38) = [0, 0, 0];
params_vec(39:41) = [0, 0, 0];
end
