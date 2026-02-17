% Estimate the location of the points in AGS projector space
function X = project_close_points(dacs,points_av,proj,corrbool)
%
%

XD = [dacs(:,1),dacs(:,2)];

x_dac = XD(:,1);
y_dac = XD(:,2);

% Iterate for the model dacs
if(corrbool == 1)
    x_dac = x_dac-proj.f_dac(x_dac,y_dac);
    y_dac = y_dac-proj.g_dac(x_dac,y_dac);
end

% Generate a projector model

% Assume that X_est is the estimated location of the points in EI space
[x,u] = proj.calc_rays(x_dac,y_dac);

% Estimate the distances
ei_pts = ags2ei(proj,points_av);

% Estimate the lambdas
n = size(points_av,1);
X = zeros(n,3);

for i=1:n
    
    % Instead find the nearest point on the line
    lambda = dot(ei_pts(i,:)-x(i,:),u(i,:)); % Linear projection instead of distance based
    
    X(i,:) = x(i,:)+lambda*u(i,:);
    
end

% At this point the points in EI space have been calculated

% Change back into AGS frame in inches
X = proj.ei2ags(X);


end

