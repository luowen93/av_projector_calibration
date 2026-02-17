function [R,t,Xc,E] = pnpProj(X,U)
% Assume X is a nx3 matrix of coordinates
% Assume U is a nx2 matrix of coordinates
% Assume A is the upper right triangular matrix form of the intrinsic
% calibration

%% Define the control points (basically a basis in the world coordsinate
% system

Cw = [1 0 0; 0 1 0; 0 0 1; 0 0 0];

n = size(X,1);

aMat = (inv([Cw'; ones(1,4)])*[X'; ones(1,n)])';
% X = [X'; ones(1,n)];
% aMat = compute_alphas(X,Cw); % Get all the weights in the rows of a matrix

A = eye(3);

fu = A(1,1);
fv = A(2,2);
u0 = A(1,3);
v0 = A(2,3);
% gamma = A(1,2);
%% Generating M matrix to solve for the camera control points
M = zeros(2*n,12); % Allocate the matrix

for i=1:n
   a1 = aMat(i,1);
   a2 = aMat(i,2);
   a3 = aMat(i,3);
   a4 = aMat(i,4);
   
   ui = U(i,1);
   vi = U(i,2);
   
   % temp rows to be concatenated in the M matrix
%   tRows = [a1*fu, a1*gamma, a1*(u0-ui), a2*fu, a2*gamma, a2*(u0-ui), a3*fu, a3*gamma, a3*(u0-ui), a4*fu, a4*gamma, a4*(u0-ui);
%     0, a1*fv, a1*(v0-vi), 0, a2*fv, a2*(v0-vi), 0, a3*fv, a3*(v0-vi), 0, a4*fv, a4*(v0-vi)];
   tRows = [a1*fu, 0, a1*(u0-ui), a2*fu, 0, a2*(u0-ui), a3*fu, 0, a3*(u0-ui), a4*fu, 0, a4*(u0-ui);
        0, a1*fv, a1*(v0-vi), 0, a2*fv, a2*(v0-vi), 0, a3*fv, a3*(v0-vi), 0, a4*fv, a4*(v0-vi)];
    
   M(2*i-1:2*i,:) = tRows;
    
end

% Null space has less information than the full SVD but is not necessary to
% solve the system
% km = null(M) % This should work, but probably numerical issues make it
% infeasible

[eigVecs, eigVals] = eig(M'*M);

% Get the first 4
km = eigVecs(:,1:4); % Finds the 4 right singular vectors (best approximation)
% Calculates on the first, first two, first three, then all


%% Computing the best linear combination 
% Take alpha bar out corresponding to Xbar
% For nullity = 3
numv = 4;
% numv = 2;

V = zeros(3,4,numv);

% Collect the 4 sub vectors in 4 different eigenvectors into columns and
% stacks
for i=1:numv
   % Take the vectors
   tTemp = km(1:3,i);
   uTemp = km(4:6,i);
   vTemp = km(7:9,i);
   wTemp = km(10:12,i);
   
   V(:,:,i) = real([tTemp, uTemp, vTemp, wTemp]); % Store the vectors into the array
   
end


B = zeros(6,1);
% Get the values for the constraint matrix
B(1) = norm(Cw(1,:)-Cw(2,:));
B(2) = norm(Cw(1,:)-Cw(3,:));
B(3) = norm(Cw(1,:)-Cw(4,:));
B(4) = norm(Cw(2,:)-Cw(3,:));
B(5) = norm(Cw(2,:)-Cw(4,:));
B(6) = norm(Cw(3,:)-Cw(4,:));
B = B.^2;
% Construct the basis difference vectors
% DELTA = zeros(6,3,numv); % Get the size of Delta array
DELTA = zeros(3,numv,6); % columns contain numv number of difference vectors
% for i=1:6
     
 for j = 1:numv
 DELTA(:,j,1) = V(:,1,j)-V(:,2,j); % We are constructing thedelta array upwards
 DELTA(:,j,2) = V(:,1,j)-V(:,3,j);
 DELTA(:,j,3) = V(:,1,j)-V(:,4,j);
 DELTA(:,j,4) = V(:,2,j)-V(:,3,j);
 DELTA(:,j,5) = V(:,2,j)-V(:,4,j);
 DELTA(:,j,6) = V(:,3,j)-V(:,4,j);
 end

iter = 100;
betaArr = zeros(4,numv);
rArr = zeros(iter,numv);

for iii = 1:4
    
numv = iii;
beta = 1+rand(numv,1); % Randomly generate beta 0s
r = zeros(6,1);

     for ii = 1:iter
         
         D = zeros(numv,numv); % Square derivative multiplier
         Jr = zeros(6,numv);

         for i=1:6

            % Calculate the residual of squared norms
            % Calculation for R was flawed
            % Tag on some zeros to the matrix dependent on numv
            % Calculates norm(sum(bi*deltai)) to "n" dependent 
            linCoeff = zeros(4,1);   
            % Take the values of beta to calculate the linear combination
            for linCount=1:numv
               linCoeff(linCount) = beta(linCount);   % Get the new beta values
            end

            r(i) = norm(DELTA(:,:,i)*linCoeff)^2-B(i);   
            % Construct the Jacobian of the residuals
            % Derivative is linear therefore beta'*D = Jr(i,:)   
            for j=1:numv
               for k=1:numv
               D(j,k)= 2*DELTA(:,j,i)'*DELTA(:,k,i); % Computing dot productse
               end
            end
            Jr(i,:) = beta'*D; % The transpose of D is the same as D because of symmetry of quadratics 
         end
        
        beta = beta-inv(Jr'*Jr)*Jr'*r; % Iterate
        
        rArr(ii,iii)= norm(r);
        
     end
     
     for linCount=1:numv
        betaArr(linCount,iii) = beta(linCount)';
     end
     
end

% betaArr has the columns of beta
% We can create a column matrix of vectors that describe all the feasible
% solutions

Xsol = zeros(12,4);

% fprintf('Least squares solutions to the set of vectors')

% Column stores the solution for N=i
for i = 1:4
Xsol(:,i) = real(km*betaArr(:,i));
end

% figure(1)
% loglog(rArr)
% legend('N=1','N=2','N=3','N=4');
% ylabel('Squared error');
% xlabel('Iteration')
% grid on

%% Computing 4 combinations of the R,t transform matrix
% Compute all the camera points using each of the matrices

Xc = zeros(n,3,4);
R = zeros(3,3,4);
t = zeros(3,4);
error = zeros(4,1);

dU = zeros(n,2,4);
for i = 1:4
    
    Cc = zeros(4,3); % Temporary coordinate system
    
    % Takes the basis vectors and stores into rows of Cc
    Cc(1,:) = Xsol(1:3,i)';
    Cc(2,:) = Xsol(4:6,i)';
    Cc(3,:) = Xsol(7:9,i)';
    Cc(4,:) = Xsol(10:12,i)';

    % Calculate the unscaled camera coordinates
    XcTemp = aMat*Cc; % Calcualtes t he unscaled camera coordinates
    
    XcMean = repmat(mean(XcTemp),[n,1]);
    % Compute the norms of camera points relative to the centroid
    XcDist = sqrt(sum((XcTemp-XcMean).^2,2));
    
    XwMean = repmat(mean(X),[n,1]);
    % Compute the norms of the world points relative to the centroid
    XwDist = sqrt(sum((X-XwMean).^2,2));
    
    % Compute lambda such that norm(lamda*Xc) = norm(Xw) in a least squares
    % sense
    
    lambda = XcDist'*XwDist/(XcDist'*XcDist);
    
    XcTemp = XcTemp*lambda; % Scale by the best fit lambda factor
%     mean(lambda*XcDist-XwDist) % Check the results

    % Reverse direction is z is negative (basis error due to squared
%     % quadratics)
    if (size(find(XcTemp(:,3) < 0)) > 0)
        
        XcTemp = -XcTemp; % Reverse the direction
    end
    
    Xc(:,:,i) = XcTemp; % Scale and store the value
    
    % Compute the rotation and tranlation and store into the matrices
    pbar = mean(X)';
    qbar = mean(XcTemp)';
    
    P = (X-XwMean)';
    Q = (XcTemp-XcMean)';
   
    % Compute the centered vectors
    S = P*diag(ones(n,1))*Q';
    
    [u,s,v] = svd(S);

    % Store answers in the array
    
    % Determinant correction
    
    cSize = size(v,2);
    C = eye(cSize);
    C(cSize,cSize) = det(v*u');
    R(:,:,i) = v*C*u';
    t(:,i) = qbar-R(:,:,i)*pbar;
    
    % Calculate the reprojection errors
    Ucal = A*[R(:,:,i), t(:,i)]*[X'; ones(1,n)];
    Ucal(1,:) = Ucal(1,:)./Ucal(3,:); % Scale the z
    Ucal(2,:) = Ucal(2,:)./Ucal(3,:);
    Ucal(3,:) = Ucal(3,:)./Ucal(3,:);
    
    error(i) = norm(Ucal(1:2,:)'-U);
    dU(:,:,i) = Ucal(1:2,:)'-U; 
end


% Find the transform with the smallest error
[minErr, index] = min(error);

E = dU(:,:,index);

% figure(2)
% hist(dU(:,:,index));
% ylabel('Frequency');
% xlabel('Error');
% legend('X','Y');

R = R(:,:,index);
t = t(:,index);


end

