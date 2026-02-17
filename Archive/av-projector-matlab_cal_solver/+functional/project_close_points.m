function X = project_close_points(proj_params, dacs, points_av, corrbool)
% This function is a functional equivalent of av.project_close_points.
% It estimates the location of points in the AGS projector space.
% Note: The 'corrbool' feature for DAC correction is not implemented in this version
% as it relies on projector-specific state not available in the functional parameters.

if nargin < 4
    corrbool = 0;
end

x_dac = dacs(:,1);
y_dac = dacs(:,2);

if corrbool
    warning('Functional project_close_points does not support dac correction (corrbool=1).');
end

% Generate rays using the functional version of calc_rays
[x, u] = functional.calc_rays(proj_params, x_dac, y_dac);

% Convert AGS points (in) to EI points (mm)
ei_pts = functional.ags2ei(proj_params, points_av);

n = size(points_av, 1);
X = zeros(n, 3);

for i = 1:n
    % Project points onto the calculated rays
    lambda = dot(ei_pts(i,:) - x(i,:), u(i,:));
    X(i,:) = x(i,:) + lambda * u(i,:);
end

% The calculated points 'X' are in EI space (in mm).
% Now, transform them back to AGS frame in inches.
X = functional.ei2ags(proj_params, X);

end