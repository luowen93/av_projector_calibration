% Generates 3x3 rotation matrix that is applied to 1x3 vector to get
% another 1x3 rotated vector
% Suppose that x is the 1x3 then x*R is the rotate vector in 1x3 format

function R = Rq(q)
qr = q(1);
qi = q(2);
qj = q(3);
qk = q(4);

% Using the rotation convention of right multiply
R = [1-2*(qj^2+qk^2), 2*(qi*qj+qk*qr), 2*(qi*qk-qj*qr); ...
    2*(qi*qj-qk*qr), 1-2*(qi^2+qk^2), 2*(qj*qk+qi*qr); ...
    2*(qi*qk+qj*qr), 2*(qj*qk-qi*qr), 1-2*(qi^2+qj^2)];


end

