function [params_out, R_out, T_out, mean_error, flag] = calibrate(params_vec, cal_type, dacs, world_pts, iterations)
% CALIBRATE - Functional implementation of projector calibration with iterations
%
% This function optimizes projector intrinsic parameters by alternating
% between registration (computing R/T transforms) and calibration steps.
% Multiple iterations allow better convergence when initial parameters
% are significantly incorrect.
%
% Inputs:
%   params_vec - 41-element parameter vector
%   cal_type   - Calibration type: 'ark', 'arkdir', 'slopegalvo',
%                'arkslope', 'arkdirslope'
%   dacs       - Cell array of Nx2 DAC measurements per dataset
%   world_pts  - Cell array of Nx3 world points per dataset (inches, arbitrary frame)
%   iterations - (Optional) Number of registration/calibration cycles (default: 1)
%
% Outputs:
%   params_out - Optimized parameter vector
%   R_out      - Cell array of 3x3 rotation matrices (one per dataset)
%   T_out      - Cell array of 3x1 translation vectors (one per dataset)
%   mean_error - Final mean DAC error (Euclidean distance)
%   flag       - Struct with .value (0=success, 1=error) and .desc

% Initialize flag and default outputs
flag.value = 0;
flag.desc = "Successful calibration.";
params_out = params_vec;
R_out = {};
T_out = {};
mean_error = [];

% Default iterations for backward compatibility
if nargin < 5 || isempty(iterations)
    iterations = 1;
end

% Validate iterations parameter
if iterations < 1 || ~isscalar(iterations) || mod(iterations, 1) ~= 0
    flag.value = 1;
    flag.desc = 'iterations must be a positive integer.';
    return
end

% Validate cal_type
valid_types = {'ark', 'arkdir', 'slopegalvo', 'arkslope', 'arkdirslope'};
if ~ismember(lower(cal_type), valid_types)
    flag.value = 1;
    flag.desc = sprintf('Unknown calibration type: %s', cal_type);
    return
end

% Setup optimizer
options = optimoptions('lsqcurvefit', ...
    'Algorithm', 'levenberg-marquardt', ...
    'MaxFunctionEvaluations', 100000, ...
    'FunctionTolerance', 1e-14, ...
    'StepTolerance', 1e-14, ...
    'OptimalityTolerance', 1e-10, ...
    'FiniteDifferenceStepSize', 1e-4, ...
    'FiniteDifferenceType', 'central', ...
    'MaxIterations', 2000, ...
    'Display', 'off');

n_sets = length(dacs);
errorthres = 1e-6;  % Registration convergence threshold

% Concatenate all measured DACs (preallocated for MEX)
total_pts = 0;
for i = 1:n_sets
    total_pts = total_pts + size(dacs{i}, 1);
end
all_dacs = zeros(total_pts, 2);
idx = 1;
for i = 1:n_sets
    n_i = size(dacs{i}, 1);
    all_dacs(idx:idx+n_i-1, :) = dacs{i};
    idx = idx + n_i;
end

% Dummy xdata - required by lsqcurvefit but not used by cost function
xdata_dummy = zeros(total_pts, 1);

% Initialize current parameters and R/T
params_current = params_vec;
R_current = cell(1, n_sets);
T_current = cell(1, n_sets);

% Main iteration loop
for iter = 1:iterations
    % Step 1: Registration (update R/T using current parameters)
    for i = 1:n_sets
        [R_current{i}, T_current{i}, reg_error, ~, reg_flag] = functional.register(...
            dacs{i}, world_pts{i}, params_current, errorthres);

        if reg_flag.value ~= 0
            flag.value = 1;
            flag.desc = sprintf('Registration failed at iteration %d, dataset %d: %s', iter, i, reg_flag.desc);
            return
        end

        % Log the compensation to detect if R/T is absorbing parameter errors
        fprintf('Iter %d, Dataset %d: R deviation = %.6f, T magnitude = %.6f, reg_error = %.3e\n', ...
            iter, i, norm(R_current{i} - eye(3), 'fro'), norm(T_current{i}), reg_error);
    end

    % Step 2: Calibration (update parameters using current R/T)
    x0 = extract_opt_vars(params_current, cal_type);
    [x_opt, ~, ~, exitflag] = lsqcurvefit(...
        @(x, xdata) compute_model_dacs(x, params_current, cal_type, world_pts, R_current, T_current), ...
        x0, xdata_dummy, all_dacs, [], [], options);

    if exitflag <= 0
        flag.value = 1;
        flag.desc = sprintf('lsqcurvefit did not converge at iteration %d (exitflag=%d).', iter, exitflag);
        return
    end

    % Update parameters for next iteration
    params_current = update_params(params_current, x_opt, cal_type);
end

% Update params with optimized values from final iteration
params_out = params_current;

% Take the latest transform set
R_out = R_current;
T_out = T_current;

% Compute final mean error using the final R/T and final parameters
model_dacs = compute_model_dacs(x_opt, params_out, cal_type, world_pts, R_out, T_out);
errors = all_dacs - model_dacs;
mean_error = mean(sqrt(sum(errors.^2, 2)));  % Mean Euclidean distance
end

function model_dacs = compute_model_dacs(x, params_vec, cal_type, world_pts, R, T)
% COMPUTE_MODEL_DACS - Cost function for lsqcurvefit
%
% For each dataset:
%   1. Apply R/T transform to get points in projector frame (R/T are fixed)
%   2. Call solve_projection to get model DACs

% Update parameters with current optimization variables
params_temp = update_params(params_vec, x, cal_type);

% Compute model DACs for all datasets (preallocated for MEX)
total_pts = 0;
for i = 1:length(world_pts)
    total_pts = total_pts + size(world_pts{i}, 1);
end
model_dacs = zeros(total_pts, 2);
idx = 1;
for i = 1:length(world_pts)
    % Step 1: Apply R/T transform to get points in projector (AGS) frame
    xi_ags = (R{i} * world_pts{i}' + T{i})';

    % Step 2: Call solve_projection to get model DACs
    [dacs_i, ~] = functional.solve_projection(params_temp, xi_ags, 4);
    n_i = size(world_pts{i}, 1);
    model_dacs(idx:idx+n_i-1, :) = dacs_i;
    idx = idx + n_i;
end
end

function x0 = extract_opt_vars(params_vec, cal_type)
% EXTRACT_OPT_VARS - Extract optimization variables from params_vec
%
% Parameter vector indices:
%   1-5:   inputRay (theta, phi, x, y, z)
%   6-10:  xGalvo (theta, phi, x, y, z)
%   11-15: yGalvo (theta, phi, x, y, z)
%   16-20: xMirror
%   21-25: yMirror
%   26:    xGalvo k (radians per count)
%   27:    yGalvo k (radians per count)
%   36-38: x_cubic
%   39-41: y_cubic

switch lower(cal_type)
    case 'ark'
        % inputRay(1:2), inputRay(4:5), xGalvo phi
        x0 = [params_vec(1:2), params_vec(4:5), params_vec(7)];
    case 'arkdir'
        % inputRay(1:2), xGalvo phi
        x0 = [params_vec(1:2), params_vec(7)];
    case 'slopegalvo'
        % k params scaled by 1e6 to match angle param magnitude for finite differences
        x0 = [params_vec(26)*1e6, params_vec(27)*1e6];
    case 'arkslope'
        % k params scaled by 1e6 to match angle param magnitude for finite differences
        x0 = [params_vec(1:2), params_vec(4:5), params_vec(7), params_vec(26)*1e6, params_vec(27)*1e6];
    case 'arkdirslope'
        % k params scaled by 1e6 to match angle param magnitude for finite differences
        x0 = [params_vec(1:2), params_vec(7), params_vec(26)*1e6, params_vec(27)*1e6];
    otherwise
        error('Unknown calibration type: %s', cal_type);
end
end

function params_out = update_params(params_vec, x, cal_type)
% UPDATE_PARAMS - Update params_vec with optimization variables

params_out = params_vec;
switch lower(cal_type)
    case 'ark'
        params_out(1:2) = x(1:2);    % inputRay theta, phi
        params_out(4:5) = x(3:4);    % inputRay y, z
        params_out(7) = x(5);        % xGalvo phi
    case 'arkdir'
        params_out(1:2) = x(1:2);    % inputRay theta, phi
        params_out(7) = x(3);        % xGalvo phi
    case 'slopegalvo'
        params_out(26) = x(1) / 1e6; % xGalvo k (unscale)
        params_out(27) = x(2) / 1e6; % yGalvo k (unscale)
    case 'arkslope'
        params_out(1:2) = x(1:2);    % inputRay theta, phi
        params_out(4:5) = x(3:4);    % inputRay y, z
        params_out(7) = x(5);        % xGalvo phi
        params_out(26) = x(6) / 1e6; % xGalvo k (unscale)
        params_out(27) = x(7) / 1e6; % yGalvo k (unscale)
    case 'arkdirslope'
        params_out(1:2) = x(1:2);    % inputRay theta, phi
        params_out(7) = x(3);        % xGalvo phi
        params_out(26) = x(4) / 1e6; % xGalvo k (unscale)
        params_out(27) = x(5) / 1e6; % yGalvo k (unscale)
end
end
