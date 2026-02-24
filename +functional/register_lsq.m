function [R, T, mean_error, flag] = register_lsq(dacs, world_pts, params_vec, errorthres, varargin)
% REGISTER_LSQ - Least-squares registration with optional fitting correction
%
% Solves for R,T only (model params frozen) using lsqcurvefit (LM),
% optionally incorporating galvo linearization curves inside the
% optimization loop.
%
% Inputs:
%   dacs       - Nx2 measured DAC values [H, V]
%   world_pts  - Nx3 world coordinates (inches)
%   params_vec - 41-element projector parameter vector (frozen)
%   errorthres - Convergence threshold for initial register() call
%
% Optional name-value pairs (varargin):
%   'FitData', struct   - Preloaded fitting lookup tables (see load_fit_data)
%
% FitData struct fields:
%   .meshgrid_x  - 2D meshgrid for H axis
%   .meshgrid_y  - 2D meshgrid for V axis
%   .lookup_x    - 2D lookup table for H correction
%   .lookup_y    - 2D lookup table for V correction
%
% Outputs:
%   R          - 3x3 rotation matrix
%   T          - 3x1 translation vector
%   mean_error - Final mean DAC error (Euclidean)
%   flag       - Struct with .value (0=ok, 1=error) and .desc

% Step 1: Init flag and default outputs
flag.value = 0;
flag.desc = "Successful registration.";
R = [];
T = [];
mean_error = [];

% Step 2: Parse varargin
fit_data = [];
for k = 1:2:length(varargin)
    if strcmpi(varargin{k}, 'FitData')
        fit_data = varargin{k+1};
    end
end
use_fit = ~isempty(fit_data);

% Step 3: Initialize R0, T0 via register()
[R0, T0, ~, ~, reg_flag] = functional.register(dacs, world_pts, params_vec, errorthres);
if reg_flag.value ~= 0
    flag.value = 1;
    flag.desc = sprintf('Initial registration failed: %s', reg_flag.desc);
    return
end
q0 = quat.rotation_to_q(R0);
x0 = [T0(:); q0(:)];  % 7 elements: T(3) + q(4)

% Step 4: Setup lsqcurvefit
N = size(dacs, 1);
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

xdata_dummy = zeros(N, 1);

% Step 5: Run lsqcurvefit
[x_opt, ~] = lsqcurvefit( ...
    @(x, xdata) reg_cost_function(x, params_vec, world_pts, fit_data, use_fit, xdata), ...
    x0, xdata_dummy, dacs, [], [], options);

% Step 6: Unpack results
T = x_opt(1:3);
q = x_opt(4:7);
q = q / norm(q);
R = quat.Rq(q);

% Step 7: Compute mean_error with solve_projection flag check
xi_ags = (R * world_pts' + T)';
[model_dacs, sp_flag] = functional.solve_projection(params_vec, xi_ags, 4, false);
if sp_flag.value == 1
    flag.value = 1;
    flag.desc = sprintf('solve_projection failed during final evaluation: %s', sp_flag.desc);
    R = [];
    T = [];
    mean_error = [];
    return
end

% Apply fitting correction for final error (if provided)
if use_fit
    H_raw = model_dacs(:,1);
    V_raw = model_dacs(:,2);
    H_corr = H_raw + interp2(fit_data.meshgrid_x, fit_data.meshgrid_y, ...
                fit_data.lookup_x, H_raw, V_raw, 'linear');
    V_corr = V_raw + interp2(fit_data.meshgrid_x, fit_data.meshgrid_y, ...
                fit_data.lookup_y, H_raw, V_raw, 'linear');
    model_dacs(:,1) = H_corr;
    model_dacs(:,2) = V_corr;
end

errors = dacs - model_dacs;
mean_error = mean(sqrt(sum(errors.^2, 2)));

end

%% Cost function (local)

function model_dacs = reg_cost_function(x, params_vec, world_pts, fit_data, use_fit, ~)

% Unpack x
T = x(1:3);
q_raw = x(4:7);
q = q_raw / norm(q_raw);
R = quat.Rq(q);

% Transform world points -> AGS frame
xi_ags = (R * world_pts' + T)';  % Nx3

% Solve projection (model-predicted DACs)
[model_dacs, sp_flag] = functional.solve_projection(params_vec, xi_ags, 4, false);

% Signal failure to optimizer if solve_projection diverged
if sp_flag.value == 1
    N = size(world_pts, 1);
    model_dacs = NaN(N, 2);
    return
end

% Apply fitting correction (if provided)
if use_fit
    H_raw = model_dacs(:,1);
    V_raw = model_dacs(:,2);

    H_corr = H_raw + interp2(fit_data.meshgrid_x, fit_data.meshgrid_y, ...
                fit_data.lookup_x, H_raw, V_raw, 'linear');
    V_corr = V_raw + interp2(fit_data.meshgrid_x, fit_data.meshgrid_y, ...
                fit_data.lookup_y, H_raw, V_raw, 'linear');

    model_dacs(:,1) = H_corr;
    model_dacs(:,2) = V_corr;
end

end
