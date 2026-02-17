function q = rotation_to_q(R)
   
    [V,D] = eig(R);
    
    d = diag(real(D));
    
    idx = find_one(d,1e-5);    
    
    % Find the
    u = real(V(:,idx));
    theta = acos((trace(R)-1)/2);

    % Construct the quaternion
    q = zeros([1,4]);
    q(1) = cos(theta/2);
    q(2:4) = sin(theta/2)*u;
    
    % Check and reverse
    if( norm(R-Rq(q)) > 1e-5)
        q(2:4) = -sin(theta/2)*u;
    end
    
end

function idx = find_one(x, tol)
    
    for i=1:3
       d = x(i)-1; 
       
       if( abs(d) < tol)
            idx = i;
       end
    end

end