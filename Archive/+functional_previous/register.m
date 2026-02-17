function [R, t,rmserror, mag_error] = register(dacs,points,params_vec,errorthres,varargin)

% This is a functional version of av.refine_transform.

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
while( error > errorthres)
    
    % New estimate
    X_new = (Ri*points'+Ti)'; % Get the new set of points in AGS
    
    X_model = functional.project_close_points(proj_params, dacs, X_new, 0);
    
    [Ri,Ti] = utils.solve_transform(points,X_model);
    
    % Measure of convergence in terms of the mean error
    error = norm(mean(X_new-X_model));
    rmserror = norm(utils.rms(X_new-X_model));
    mag_error = norm(X_new-X_model);
end

R = Ri;
t = Ti;

end