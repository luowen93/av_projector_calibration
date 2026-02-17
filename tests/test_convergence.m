% test_convergence.m
%
% This script tests the convergence of the functional.solve_projection
% solver when specific geometric parameters are modified. It tests all
% angular parameters found in the nominal parameters file.

clear; clc; close all;

% --- 1. Load Baseline Data ---
fprintf('Loading baseline parameters and points...\n');
try
    % Read parameter names and values
    T = readtable('data/default_params/lg2_nominal.txt', 'ReadVariableNames', false, 'Delimiter', ' ');
    param_names = T.Var1;
    params_nom = T.Var2'; % Transpose to a 1xN row vector
    points = readmatrix('data/default_params/points.txt');
catch ME
    fprintf('Error loading data files. Make sure you are in the project root.\n');
    rethrow(ME);
end

fprintf('Baseline data loaded.\n\n');

% --- 2. Define Test Cases ---
ANG_PERT = 0.010; % 10 mrad perturbation

% Find all angular parameters (containing "ThetaRadians" or "PhiRadians", does not contain "Window")
angular_param_indices = find((contains(param_names, 'ThetaRadians') | contains(param_names, 'PhiRadians')) & ~contains(param_names, 'Window'));
angular_param_names = param_names(angular_param_indices);

for iters=1:3
    fprintf('===== Running tests with max_iters = %d =====\n', iters);
    % Loop through all angular parameters
    for i = 1:numel(angular_param_indices)
        param_idx = angular_param_indices(i);
        param_name = angular_param_names{i};
        
        fprintf('--- Testing %s (index %d) ---\n', param_name, param_idx);
        
        % Test with positive perturbation
        params_test_plus = params_nom;
        params_test_plus(param_idx) = params_test_plus(param_idx) + ANG_PERT;
        run_test(params_test_plus, points, sprintf('%s + %g rad', param_name, ANG_PERT), iters);
        
        % Test with negative perturbation
        params_test_minus = params_nom;
        params_test_minus(param_idx) = params_test_minus(param_idx) - ANG_PERT;
        run_test(params_test_minus, points, sprintf('%s - %g rad', param_name, ANG_PERT), iters);
    end
    fprintf('\n');
end


%% Write results to file
fprintf('\nWriting results to convergence_results.txt...\n');
% Note: This part is a placeholder. You might want to log results to a file.
% For example, using a diary file or fprintf to a file handle.


%% Helper function to run a single test case
function run_test(params_vec, points, test_description, max_iters)
% Runs the solver and reports the outcome.
[~, flag] = functional.solve_projection(params_vec, points, max_iters);

fprintf('Test: %-45s -> ', test_description);
if flag.value == 0
    fprintf('SUCCESS: Solver converged with %d iterations.\n', max_iters);
else
    fprintf('FAILURE: %s.\n', flag.desc);
end
end