% Refine an initial transform esetimate of the projector

% X is the world point array nx3
% U is the pixel array nx2
% proj is the projector model (must be changed for the coder)

% Gets the coordinates in projector space as the output after convergence
function [Xnew, Xmodel, R, t, R_cam,t_cam,U,rmserror] = tfRefine(DACS,X,proj,corrbool,errorthres,varargin)

    
    % Estimate model points
    [x,u] = modelsim(proj,DACS(:,1),DACS(:,2),0);
    
    U = vecs2pixel(u);
    
    % Change to AGS Projector coordinates
    RotAGS = [-1 0 0; 0 1 0; 0 0 -1];
    
    % Allow the option of initializing variables
    
    if( nargin == 7)
        % Passed in as generate camera results
        R0 = varargin{1};
        t0 = varargin{2};
    else
        [R0,t0] = pnpProj(X,U);
    end
    
 
    % Rotation and translation estimate in AGS frame
    R_cam = RotAGS*R0; % Equivalent rotation matrix 
    t_cam = RotAGS*t0; % Equivalent translation vector

    % First estimation of the points in AGS coordinates
    X_est = (R_cam*X'+t_cam)';
    
    
    %% Test comments
    % Estimate the points based on the model
    tic
    X_model = estimatePts(DACS,X_est,proj,corrbool);
    % Generate the transform
    [Rtempo,Ttempo] = tfSolve(X,X_model);
    % Reset the error to minus the model
    X_new = X_est;
    
    error = norm(mean(X_new-X_model));
    % Iteration

    while( error> errorthres)

    % New estimate
    X_new = (Rtempo*X'+Ttempo)'; % Get the new set of points in AGS
    
    X_model = estimatePts(DACS,X_new,proj,corrbool);

    [Rtempo,Ttempo] = tfSolve(X,X_model);
  
    % Measure of convergence in terms of the mean error
    error = norm(mean(X_new-X_model));
    rmserror = norm(rms(X_new-X_model));
    end
    
    R = Rtempo;    
    t = Ttempo;    
    Xnew = X_new;    
    Xmodel = X_model;
    
end

