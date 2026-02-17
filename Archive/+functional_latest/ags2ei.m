function ei_pts = ags2ei(proj_params,X)
    X = X*25.4; % Convert to mm
    q1 = [cos(pi/2),0,-1*sin(pi/2),0];
    q2 = [cos(17/2*pi/180),sin(17/2*pi/180),0,0];
    R1 = quat.Rq(q1);
    R2 = quat.Rq(q2);
    T0  = proj_params.yMirror(3:end);
    ei_pts = X*R1*R2+T0;
end