function U = vecs2pixel(u)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here

% Rotate upwards
q = quat.q_gen2([deg2rad(17), 0, pi/2]);
R = quat.Rq(q);

Utemp1 = (R*u')';

% Project onto plane at z = 1
Utemp2 = Utemp1./repmat(Utemp1(:,3),[1 3]);
%
U = Utemp2(:,1:2);

end

