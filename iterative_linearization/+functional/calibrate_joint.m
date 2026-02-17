function [params_out, R_out, T_out, mean_error] = calibrate_joint(params_vec, cal_type, dacs, world_pts)
% CALIBRATE_JOINT - Joint optimization of parameters and R/T transforms
%
% This function simultaneously optimizes projector intrinsic parameters
% and coordinate transforms to avoid the compensation artifacts that occur
% in alternating optimization approaches.
%
% Unlike the alternating approach in calibrate(), this function optimizes
% parameters and R/T transforms together in a single lsqcurvefit call,
% preventing R/T from absorbing parameter errors.
%
% Inputs:
%   params_vec - 41-element parameter vector
%   cal_type   - Calibration type: 'ark', 'arkdir', 'slopegalvo'
%   dacs       - Cell array of Nx2 DAC measurements per dataset
%   world_pts  - Cell array of Nx3 world points per dataset (inches, arbitrary frame)
%
% Outputs:
%   params_out - Optimized parameter vector
%   R_out      - Cell array of 3x3 rotation matrices (one per dataset)
%   T_out      - Cell array of 3x1 translation vectors (one per dataset)
%   mean_error - Final mean DAC error (Euclidean distance)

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

% Concatenate all measured DACs (target ydata for lsqcurvefit)

% all_dacs = [];
% for i = 1:n_sets
%     all_dacs = [all_dacs; dacs{i}];
% end

% *********************************************************************
% Modified by A.S. on 2/11/26 to provide proper pre-allocation:

% preallocate:
sz = zeros(n_sets,1);

for k =  1:n_sets
    sz(k) = size(dacs{k},1);
end
full_sz = sum(sz);

% preallocate:
all_dacs = zeros(full_sz,2);
idx_start = zeros(n_sets,1);
idx_fin  = zeros(n_sets,1);

for i = 1 : n_sets
    if i == 1
        idx_start(1) = 1;
        idx_fin(1) = sz(1);
        all_dacs(1:sz(1),:) = dacs{1};
    else
        idx_start(i) = idx_fin(i-1)+1;
        idx_fin(i) = idx_start(i) + sz(i) - 1;
        all_dacs(idx_start(i):idx_fin(i),:) = dacs{i};
    end
    
end

% *********************************************************************

% Dummy xdata - required by lsqcurvefit but not used by cost function
xdata_dummy = zeros(size(all_dacs, 1), 1);

% Step 1: Get good initial transforms using registration
R_init = cell(1, n_sets);
T_init = cell(1, n_sets);
for i = 1:n_sets
    [R_init{i}, T_init{i}, reg_error, ~] = functional.register(...
        dacs{i}, world_pts{i}, params_vec, errorthres); %#ok<ASGLU>

    % fprintf('Initial registration Dataset %d: R deviation = %.6f, T magnitude = %.6f, reg_error = %.3e\n', ...
    %     i, norm(R_init{i} - eye(3), 'fro'), norm(T_init{i}), reg_error);
end

% Step 2: Convert to joint variable format
x0 = extract_joint_vars_with_registration(params_vec, cal_type, R_init, T_init);

% Step 3: Joint optimization
[x_opt, ~] = lsqcurvefit(...
    @(x, xdata) joint_cost_function(x, params_vec, cal_type, world_pts, n_sets, xdata), ...
    x0, xdata_dummy, all_dacs, [], [], options);

% Step 4: Extract final results
[params_out, R_out, T_out] = update_joint_vars(x_opt, params_vec, cal_type, n_sets);

% Compute final mean error
model_dacs = joint_cost_function(x_opt, params_vec, cal_type, world_pts, n_sets, xdata_dummy);
errors = all_dacs - model_dacs;
mean_error = mean(sqrt(sum(errors.^2, 2)));

% Log final transform deviations
% fprintf('Joint optimization complete:\n');
% for i = 1:n_sets
%     fprintf('  Dataset %d: R deviation = %.6f, T magnitude = %.6f\n', ...
%         i, norm(R_out{i} - eye(3), 'fro'), norm(T_out{i}));
% end
% fprintf('  Mean DAC error = %.6f\n', mean_error);
end % function

%% Helper functions

function n = get_param_count(cal_type)
% GET_PARAM_COUNT - Return number of optimization parameters for calibration type

switch lower(cal_type)
    case 'ark'
        n = 5;
    case 'arkdir'
        n = 3;
    case 'slopegalvo'
        n = 2;
    case 'arkslope'
        n = 7;
    case 'arkdirslope'
        n = 5;
    otherwise
        error('Unknown calibration type: %s', cal_type);
end
end

function x0 = extract_opt_vars(params_vec, cal_type)
% EXTRACT_OPT_VARS - Extract optimization variables from params_vec

switch lower(cal_type)
    case 'ark'
        x0 = [params_vec(1:2), params_vec(4:5), params_vec(7)];
    case 'arkdir'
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
        params_out(1:2) = x(1:2);
        params_out(4:5) = x(3:4);
        params_out(7) = x(5);
    case 'arkdir'
        params_out(1:2) = x(1:2);
        params_out(7) = x(3);
    case 'slopegalvo'
        params_out(26) = x(1) / 1e6;  % unscale k
        params_out(27) = x(2) / 1e6;  % unscale k
    case 'arkslope'
        params_out(1:2) = x(1:2);
        params_out(4:5) = x(3:4);
        params_out(7) = x(5);
        params_out(26) = x(6) / 1e6;  % unscale k
        params_out(27) = x(7) / 1e6;  % unscale k
    case 'arkdirslope'
        params_out(1:2) = x(1:2);
        params_out(7) = x(3);
        params_out(26) = x(4) / 1e6;  % unscale k
        params_out(27) = x(5) / 1e6;  % unscale k
end
end

function x0 = extract_joint_vars_with_registration(params_vec, cal_type, R_init, T_init)
% EXTRACT_JOINT_VARS_WITH_REGISTRATION - Build joint variable vector
%
% Output format: [param_vars; T1(3); q1(4); T2(3); q2(4); ...]

% Extract parameter variables
param_vars = extract_opt_vars(params_vec, cal_type);

% Convert R/T initialization to optimization variables
rt_vars = [];
for i = 1:length(R_init)
    % Translation vector (3 elements)
    T_i = T_init{i};

    % Convert rotation matrix to quaternion (4 elements)
    q_i = quat.rotation_to_q(R_init{i});

    % Append to rt_vars: [T(3x1); q(4x1)]
    rt_vars = [rt_vars; T_i(:); q_i(:)];
end

x0 = [param_vars(:); rt_vars];
end

function [params_out, R_out, T_out] = update_joint_vars(x, params_vec, cal_type, n_sets)
% UPDATE_JOINT_VARS - Extract parameters and R/T from joint variable vector
%
% Input x format: [param_vars; T1(3); q1(4); T2(3); q2(4); ...]

% Extract parameter portion
n_params = get_param_count(cal_type);
param_vars = x(1:n_params);
params_out = update_params(params_vec, param_vars, cal_type);

% Extract R/T portion
R_out = cell(1, n_sets);
T_out = cell(1, n_sets);
rt_start = n_params + 1;

for i = 1:n_sets
    % Each dataset has T(3) + quaternion(4) = 7 variables
    idx_start = rt_start + (i-1) * 7;

    % Extract translation (3 elements)
    T_out{i} = x(idx_start : idx_start+2);

    % Extract and normalize quaternion (4 elements)
    q_raw = x(idx_start+3 : idx_start+6);
    q_normalized = q_raw / norm(q_raw);

    % Convert quaternion to rotation matrix
    R_out{i} = quat.Rq(q_normalized);
end
end % function

function model_dacs = joint_cost_function(x, params_vec, cal_type, world_pts, n_sets, ~)
% JOINT_COST_FUNCTION - Cost function for joint parameter and R/T optimization

% Unpack all variables from joint vector
[params_temp, R_temp, T_temp] = update_joint_vars(x, params_vec, cal_type, n_sets);

% Compute model DACs using current parameters and transforms

% model_dacs = [];
% for i = 1:n_sets
%     % Apply current R/T transform to get points in projector (AGS) frame
%     xi_ags = (R_temp{i} * world_pts{i}' + T_temp{i})';
% 
%     % Compute model DACs with current parameters
%     [dacs_i, ~] = functional.solve_projection(params_temp, xi_ags, 4);
%     model_dacs = [model_dacs; dacs_i];
% 
% end

% *********************************************************************
% Modified by A.S. on 2/11/26 to provide proper pre-allocation:

% preallocate:
sz1 = zeros(n_sets,1);

for k =  1:n_sets
    sz1(k) = size(world_pts{k},1);
end
full_sz1 = sum(sz1);

% preallocate:
model_dacs = zeros(full_sz1,2);
idx1_start = zeros(n_sets,1);
idx1_fin  = zeros(n_sets,1);

for i = 1:n_sets
    % Apply current R/T transform to get points in projector (AGS) frame
    xi_ags = (R_temp{i} * world_pts{i}' + T_temp{i})';
   
    % Compute model DACs with current parameters
    [dacs_i, ~] = functional_solve_projection_mex(params_temp, xi_ags, 4, false);

     if i == 1
        idx1_start(1) = 1;
        idx1_fin(1) = sz1(1);
        model_dacs(1:sz1(1),:) = dacs_i;  
     else
        idx1_start(i) = idx1_fin(i-1)+1;
        idx1_fin(i) = idx1_start(i) + sz1(i) - 1;
        model_dacs(idx1_start(i):idx1_fin(i),:) =  dacs_i;
     end
end

% *********************************************************************

end % function
