% test_ark_solver.m
%
% This script verifies the 'ark' calibration method of the av.AvProjector class.
% It tests the solver's ability to recover known parameter perturbations using
% synthetically generated data, as outlined in instructions_solver_test.md.

clear; clc; close all;

% Add project root to path to access packages, assuming script is in 'tests'
if ~isdeployed
    addpath('..');
end

fprintf('--- Starting ARK Calibration Solver Test ---\n\n');

%% 1. Define Synthetic Data and Test Parameters

% Grid parameters for synthetic data
GRID_SIZE = 20;
Z_PLANE = -120; % inches
XY_MIN = -60;   % inches
XY_MAX = 60;    % inches

% Perturbation values for testing
ANGULAR_PERTURBATION = 5e-3; % 5 milliradians
LINEAR_PERTURBATION = 1.0;     % 1.0 mm

% Create the grid of points
x_coords = linspace(XY_MIN, XY_MAX, GRID_SIZE);
y_coords = linspace(XY_MIN, XY_MAX, GRID_SIZE);
[X, Y] = meshgrid(x_coords, y_coords);
grid_points = [X(:), Y(:), repmat(Z_PLANE, GRID_SIZE^2, 1)];

fprintf('Generated a %d x %d grid of %d synthetic points at Z = %d inches.\n\n', GRID_SIZE, GRID_SIZE, size(grid_points, 1), Z_PLANE);

% Define parameters to test based on the 'ark' calibration method
% Format: {Name, Property, Index, Perturbation, Unit}
params_to_test = {
    {'LaserInputRayThetaRadians', 'inputRay', 1, ANGULAR_PERTURBATION, 'rad'}, ...
    {'LaserInputRayPhiRadians',   'inputRay', 2, ANGULAR_PERTURBATION, 'rad'}, ...
    {'LaserInputRayYMM',          'inputRay', 4, LINEAR_PERTURBATION,  'mm'}, ...
    {'LaserInputRayZMM',          'inputRay', 5, LINEAR_PERTURBATION,  'mm'}, ...
    {'YGalvoAxisThetaRadians',    'yGalvo',   2, ANGULAR_PERTURBATION, 'rad'}
    };

% Define the parameters that 'ark' calibration method solves for, in the correct order
ark_params_info = {
    {'LaserInputRayThetaRadians', 'inputRay', 1}, ...
    {'LaserInputRayPhiRadians',   'inputRay', 2}, ...
    {'LaserInputRayYMM',          'inputRay', 4}, ...
    {'LaserInputRayZMM',          'inputRay', 5}, ...
    {'YGalvoAxisThetaRadians',    'yGalvo',   2}
    };

%% 2. Run Test Loop

fprintf('--- Running Parameter Recovery Tests ---\n');

% Print table header
fprintf('-------------------------------------------------------------------------------------------------------------------------------------\n');
fprintf('%-40s %15s %15s %15s %15s %15s\n', ...
    'Perturbed Parameter (Case)', 'Err: LIR Theta', 'Err: LIR Phi', 'Err: LIR YMM', 'Err: LIR ZMM', 'Err: YG Theta');
fprintf('-------------------------------------------------------------------------------------------------------------------------------------\n');

% Loop through each parameter defined above
for i = 1:length(params_to_test)
    param_info = params_to_test{i};
    param_name = param_info{1};
    
    % Test for both positive and negative perturbations
    for sign_val = [1, -1]
        perturbation = sign_val * param_info{4};
        
        % a. Initialize Projectors
        proj_nominal = av.AvProjector();    % Ground truth, for reference
        proj_modified = av.AvProjector();   % Projector with perturbed parameter to generate data
        proj_solver = av.AvProjector();     % Projector to run calibration on, starting from nominal
        
        % Get nominal values for all ark parameters
        nominal_ark_values = zeros(1, length(ark_params_info));
        for k = 1:length(ark_params_info)
            nominal_ark_values(k) = get_param_val(proj_nominal, ark_params_info{k});
        end
        
        % Initialize target values for all ark parameters with nominals
        target_ark_values = nominal_ark_values;
        
        % b. Apply perturbation to the 'modified' projector
        original_perturbed_param_value = get_param_val(proj_nominal, param_info);
        proj_modified = set_param_val(proj_modified, param_info, original_perturbed_param_value + perturbation);
        % modified_perturbed_param_value is the value we are trying to recover for the perturbed parameter
        modified_perturbed_param_value = get_param_val(proj_modified, param_info);
        
        % Update target value for the currently perturbed parameter
        current_param_name = param_info{1};
        for k = 1:length(ark_params_info)
            if strcmp(current_param_name, ark_params_info{k}{1})
                target_ark_values(k) = modified_perturbed_param_value;
                break;
            end
        end
        
        % c. Generate synthetic DAC data using the modified projector
        try
            [dacs, dac_flag] = proj_modified.calc_dacs(grid_points, 4);
            
            if dac_flag.value ~= 0
                error('DAC calculation failed: %s', dac_flag.desc);
            end
        catch ME
            fprintf('  ERROR during DAC generation for %s (%+.1e): %s\n', param_name, perturbation, ME.message);
            continue; % Skip to the next test case
        end
        
        % d. Add synthetic data to the solver projector
        % Since data is synthetic, transform is identity/zero.
        M = [dacs, grid_points];
        R_identity = eye(3);
        t_zero = zeros(3, 1);
        proj_solver = proj_solver.add_data(M, R_identity, t_zero, 'in');
        
        % e. Calibrate the solver
        try
            proj_solver = proj_solver.calibrate('ark');
        catch ME
            fprintf('  ERROR during calibration for %s (%+.1e): %s\n', param_name, perturbation, ME.message);
            continue; % Skip to the next test case
        end
        
        % f. Retrieve and report results for all ark parameters
        
        % Retrieve solved values for all ark parameters
        solved_ark_values = zeros(1, length(ark_params_info));
        for k = 1:length(ark_params_info)
            solved_ark_values(k) = get_param_val(proj_solver, ark_params_info{k});
        end
        
        % Calculate errors for all ark parameters
        error_ark_values = solved_ark_values - target_ark_values;
        
        % Decide on a row header for the table
        if sign_val > 0
            row_header = sprintf('%s (+%.1e)', current_param_name, perturbation);
        else
            row_header = sprintf('%s (%.1e)', current_param_name, perturbation);
        end
        
        fprintf('%-40s %15.3e %15.3e %15.3e %15.3e %15.3e\n', ...
            row_header, error_ark_values(1), error_ark_values(2), error_ark_values(3), error_ark_values(4), error_ark_values(5));
        
    end % End sign_val loop
end % End param_info loop
fprintf('-------------------------------------------------------------------------------------------------------------------------------------\n');

fprintf('\n--- All tests complete. ---\n');


%% Helper functions to get and set parameter values dynamically
function val = get_param_val(proj, param_info)
% Gets a parameter value from the projector object based on the info cell array.
prop_name = param_info{2};
idx = param_info{3};
val = proj.(prop_name)(idx);
end

function proj = set_param_val(proj, param_info, new_val)
% Sets a parameter value in the projector object based on the info cell array.
prop_name = param_info{2};
idx = param_info{3};
proj.(prop_name)(idx) = new_val;
end
