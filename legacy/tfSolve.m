
% Assumed nx3 lists 
% R*X+t = Xp
function [R,t] = tfSolve(X,Xp)

    n = size(X,1);
    w = ones(n,1);  % Weights for points, ones makes it unweighted
%     pbar = sum(w.*X)/sum(w);
%     qbar = sum(w.*Xp)/sum(w);
    
    pbar = mean(X);
    qbar = mean(Xp);
  
    P = (X-pbar)';
    Q = (Xp-qbar)';
    % Compute the centered vectors
    S = P*diag(ones(n,1))*Q';
    [u,~,v] = svd(S);
   
    % Store answers in the array
    
    % Determinant correction
    
    cSize = size(v,2);
    C = eye(cSize);
    C(cSize,cSize) = det(v*u');
    R = v*C*u';
    t = qbar(1,:)'-R*pbar(1,:)';
end

