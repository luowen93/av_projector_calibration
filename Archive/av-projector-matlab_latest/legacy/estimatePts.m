% Estimate the location of the points in AGS projector space
function X = estimatePts(DACS,X_est,proj,corrbool)

XD = [DACS(:,1),DACS(:,2)];

x_dac = XD(:,1);
y_dac = XD(:,2);

% Iterate for the model dacs
if(corrbool == 1)
    x_dac = x_dac-proj.f_dac(x_dac,y_dac);
    y_dac = y_dac-proj.g_dac(x_dac,y_dac);
end

% Generate a projector model

% Assume that X_est is the estimated location of the points in EI space
[x,u] = modelsim(proj,x_dac,y_dac,0);

% Estimate the distances 
X_est_mm = X_est*25.4;
ei_pts = ags2ei(proj,X_est_mm);


% Estimate the lambdas
n = size(X_est_mm,1);
X = zeros(n,3);

for i=1:n
    
    % Instead find the nearest point on the line
    lambda = dot(ei_pts(i,:)-x(i,:),u(i,:)); % Linear projection instead of distance based
%     lambda = norm(ei_pts(i,:)-x(i,:));
    
    
    X(i,:) = x(i,:)+lambda*u(i,:);
    
end

% At this point the points in EI space have been calculated

% Change back into AGS frame in inches
q1 = [cos(pi/2),0,1*sin(pi/2),0];
q2 = [cos(17/2*pi/180),-sin(17/2*pi/180),0,0];

T = proj.ei2ags([0,0,0]); % Inverse the offset
% Tester Aggregate
R = Rq(q1)'*Rq(q2)';

% Converted to AGS frame
X = (R*X')'+T;

% Converted to AGS frame in inches
X=X/25.4;


end

