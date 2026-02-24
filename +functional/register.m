function [R, t, rmserror, mag_error, flag] = register(dacs, points, params_vec, errorthres, varargin)
% REGISTER - Iterative registration to find R,T between world and AGS frames
%
% Inputs:
%   dacs       - Nx2 measured DAC values [H, V]
%   points     - Nx3 world coordinates (inches)
%   params_vec - 41-element projector parameter vector
%   errorthres - Convergence threshold for mean error
%   varargin   - Optional: R0, t0 initial estimates (nargin == 6)
%
% Outputs:
%   R          - 3x3 rotation matrix
%   t          - 3x1 translation vector
%   rmserror   - RMS error of final estimate
%   mag_error  - Magnitude error of final estimate
%   flag       - Struct with .value (0=success, 1=error) and .desc

% Initialize flag and default outputs
flag.value = 0;
flag.desc = "Successful registration.";
R = [];
t = [];
rmserror = [];
mag_error = [];

max_iters = 500;

% Convert the parameter vector to a struct for use in other functional calls
proj_params.inputRay = params_vec(1:5);
proj_params.xGalvo = params_vec([26,6:10]);
proj_params.yGalvo = params_vec([27,11:15]);
proj_params.xMirror = params_vec(16:20);
proj_params.yMirror = params_vec(21:25);
proj_params.x_cubic = params_vec(36:38);
proj_params.y_cubic = params_vec(39:41);

% Estimate model points
[~,u] = functional.calc_rays(proj_params, dacs(:,1),dacs(:,2));

U = utils.vecs2pixel(u);

% Change to AGS Projector coordinates
RotAGS = [-1 0 0; 0 1 0; 0 0 -1];

% Allow the option of initializing variables
if( nargin == 6)
    % Passed in as generate camera results
    R0 = varargin{1};
    t0 = varargin{2};
else
    % av.pnp_solve is used here as it does not depend on the projector object state.
    [R0,t0] = functional.pnp_solve(points,U);
end

% Rotation and translation estimate in AGS frame
R_cam = RotAGS*R0; % Equivalent rotation matrix
t_cam = RotAGS*t0; % Equivalent translation vector

% First estimation of the points in AGS coordinates
X_est = (R_cam*points'+t_cam)';

% Estimate the points based on the model using the functional version
X_model = functional.project_close_points(proj_params, dacs, X_est, 0);

% Generate the transform
[Ri,Ti] = utils.solve_transform(points,X_model);

X_new = X_est;

error = norm(mean(X_new-X_model));
rmserror = norm(utils.rms(X_new-X_model));
mag_error = norm(X_new-X_model);

% Iteration
iter_count = 0;
while error > errorthres
    iter_count = iter_count + 1;
    if iter_count > max_iters
        flag.value = 1;
        flag.desc = sprintf('Registration did not converge within %d iterations (error=%.3e, threshold=%.3e).', ...
            max_iters, error, errorthres);
        break
    end

    % New estimate
    X_new = (Ri*points'+Ti)'; % Get the new set of points in AGS

    X_model = functional.project_close_points(proj_params, dacs, X_new, 0);

    [Ri,Ti] = utils.solve_transform(points,X_model);

    % Measure of convergence in terms of the mean error
    error = norm(mean(X_new-X_model));
    rmserror = norm(utils.rms(X_new-X_model));
    mag_error = norm(X_new-X_model);
end

if flag.value ~= 0
    R = [];
    t = [];
    rmserror = [];
    mag_error = [];
    return
end

R = Ri;
t = Ti;

end
