function [R, T, mean_error, params_vec_out, flag] = register_lsq_scale(dacs, world_pts, params_vec, errorthres, scale_mode)
% REGISTER_LSQ_SCALE - Least-squares registration with optional galvo scale solve
%
% Solves for R,T using lsqcurvefit (LM), with optional solve of
% XGalvoRadiansPerCount and/or YGalvoRadiansPerCount.
%
% Inputs:
%   dacs       - Nx2 measured DAC values [H, V] (inverse fitting already applied)
%   world_pts  - Nx3 world coordinates (inches)
%   params_vec - 41-element projector parameter vector
%   errorthres - Convergence threshold for initial register() call
%   scale_mode - String controlling which galvo scales are solved:
%                'none' - R,T only (params frozen)
%                'x'    - R,T + XGalvoRadiansPerCount (params_vec(26))
%                'y'    - R,T + YGalvoRadiansPerCount (params_vec(27))
%                'xy'   - R,T + both galvo scales
%
% Outputs:
%   R              - 3x3 rotation matrix
%   T              - 3x1 translation vector
%   mean_error     - Final mean DAC error (Euclidean)
%   params_vec_out - params_vec with solved scale values at indices 26/27
%   flag           - Struct with .value (0=success, 1=error) and .desc

% Step 1: Init default outputs
flag.value = 0;
flag.desc = "Successful registration with scale.";
R = [];
T = [];
mean_error = [];
params_vec_out = params_vec;

% Step 2: Validate scale_mode
valid_modes = {'none', 'x', 'y', 'xy'};
if ~ischar(scale_mode) && ~isstring(scale_mode)
    flag.value = 1;
    flag.desc = "scale_mode must be a string: 'none', 'x', 'y', or 'xy'.";
    return
end
scale_mode = lower(char(scale_mode));
if ~ismember(scale_mode, valid_modes)
    flag.value = 1;
    flag.desc = sprintf("Invalid scale_mode '%s'. Must be 'none', 'x', 'y', or 'xy'.", scale_mode);
    return
end

% Step 3: Initialize R0, T0 via register()
[R0, T0, ~, ~, reg_flag] = functional.register(dacs, world_pts, params_vec, errorthres);
if reg_flag.value ~= 0
    flag.value = 1;
    flag.desc = sprintf('Initial registration failed: %s', reg_flag.desc);
    return
end
q0 = quat.rotation_to_q(R0);

% Step 4: Build x0
x0 = [T0(:); q0(:)];  % 7 elements: T(3) + q(4)
switch scale_mode
    case 'none'
        % x0 stays at 7 elements
    case 'x'
        x0 = [x0; params_vec(26) * 1e6];
    case 'y'
        x0 = [x0; params_vec(27) * 1e6];
    case 'xy'
        x0 = [x0; params_vec(26) * 1e6; params_vec(27) * 1e6];
end

% Step 5: Setup lsqcurvefit
N = size(dacs, 1);
% Per-variable finite difference step: 1e-4 for T/q, 1e-2 for k_scaled.
% A uniform 1e-4 step produces ~0.06 DAC change for k but ~2 DAC for q,
% causing the optimizer to adjust R/T instead of k. The larger step for k
% equalizes Jacobian sensitivity across all variables.
fd_step = 1e-4 * ones(size(x0));
switch scale_mode
    case 'x',  fd_step(8)   = 1e-2;
    case 'y',  fd_step(8)   = 1e-2;
    case 'xy', fd_step(8:9) = 1e-2;
end
options = optimoptions('lsqcurvefit', ...
    'Algorithm', 'levenberg-marquardt', ...
    'MaxFunctionEvaluations', 100000, ...
    'FunctionTolerance', 1e-14, ...
    'StepTolerance', 1e-14, ...
    'OptimalityTolerance', 1e-10, ...
    'FiniteDifferenceStepSize', fd_step, ...
    'FiniteDifferenceType', 'central', ...
    'MaxIterations', 2000, ...
    'Display', 'off');

xdata_dummy = zeros(N, 1);

% Step 6: Run lsqcurvefit
[x_opt, ~] = lsqcurvefit( ...
    @(x, xdata) reg_cost_function_scale(x, params_vec, world_pts, scale_mode, xdata), ...
    x0, xdata_dummy, dacs, [], [], options);

% Step 7: Unpack results
T = x_opt(1:3);
q = x_opt(4:7);
q = q / norm(q);
R = quat.Rq(q);

params_vec_out = params_vec;
switch scale_mode
    case 'none'
        % no change
    case 'x'
        params_vec_out(26) = x_opt(8) / 1e6;
    case 'y'
        params_vec_out(27) = x_opt(8) / 1e6;
    case 'xy'
        params_vec_out(26) = x_opt(8) / 1e6;
        params_vec_out(27) = x_opt(9) / 1e6;
end

% Step 8: Compute mean_error with solve_projection flag check
pv_final = params_vec_out;
xi_ags = (R * world_pts' + T)';
[model_dacs, sp_flag] = functional.solve_projection(pv_final, xi_ags, 4, false);
if sp_flag.value == 1
    flag.value = 1;
    flag.desc = sprintf("solve_projection failed during final evaluation: %s", sp_flag.desc);
    R = [];
    T = [];
    mean_error = [];
    params_vec_out = params_vec;
    return
end
errors = dacs - model_dacs;
mean_error = mean(sqrt(sum(errors.^2, 2)));

% Step 9: Success
flag.value = 0;
flag.desc = sprintf("Successful registration with scale_mode='%s'.", scale_mode);

end

%% Cost function (local)

function model_dacs = reg_cost_function_scale(x, params_vec, world_pts, scale_mode, ~)

% Unpack R/T
T = x(1:3);
q_raw = x(4:7);
q = q_raw / norm(q_raw);
R = quat.Rq(q);

% Modify params_vec with solved scale values
pv = params_vec;
switch scale_mode
    case 'none'
        % no modification
    case 'x'
        pv(26) = x(8) / 1e6;
    case 'y'
        pv(27) = x(8) / 1e6;
    case 'xy'
        pv(26) = x(8) / 1e6;
        pv(27) = x(9) / 1e6;
end

% Transform world points -> AGS frame
xi_ags = (R * world_pts' + T)';  % Nx3

% Solve projection (model-predicted DACs)
[model_dacs, sp_flag] = functional.solve_projection(pv, xi_ags, 4, false);

% Signal failure to optimizer if solve_projection diverged
if sp_flag.value == 1
    N = size(world_pts, 1);
    model_dacs = NaN(N, 2);
end

end
