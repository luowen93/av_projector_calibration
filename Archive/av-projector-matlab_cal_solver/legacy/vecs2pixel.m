function U = vecs2pixel(u)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here

% Rotate upwards
% q = q_gen2([deg2rad(17), 0, pi/2]);

q = q_gen2([deg2rad(17), 0, pi/2]);
R = Rq(q);
% R = eye(3);

% Apply the rotation

% U(:,1) = cos(2*rads(:,1))./(sin(2*rads(:,1)).*sin(2*rads(:,2)));
% U(:,2) = sin(2*rads(:,1)).*cos(2*rads(:,2))./(sin(2*rads(:,1)).*sin(2*rads(:,2)));
% U(:,3) = ones(length(rads),1);

Utemp1 = (R*u')';

% Project onto plane at z = 1
Utemp2 = Utemp1./repmat(Utemp1(:,3),[1 3]);
% 
U = Utemp2(:,1:2);

end

