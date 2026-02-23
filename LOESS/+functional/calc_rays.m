function [x_arr,u_arr] = calc_rays(proj_params,xDAC,yDAC)
    n = size(xDAC,1);
    rawx = xDAC;
    rawy = yDAC;
    ux = utils.unitvec(proj_params.xGalvo(2),proj_params.xGalvo(3));
    uy = utils.unitvec(proj_params.yGalvo(2),proj_params.yGalvo(3));
    n1 = utils.unitvec(proj_params.xMirror(1),proj_params.xMirror(2));
    n2 = utils.unitvec(proj_params.yMirror(1),proj_params.yMirror(2));
    % Mirror-galvo axis coupling: tilt X mirror rest normal by the same
    % delta rotation that takes the nominal galvo axis to the actual axis.
    ux_nom = [0, 0, -1];  % unitvec(0, pi) — nominal X galvo axis
    v_cross = cross(ux_nom, ux);
    if norm(v_cross) > 1e-12
        c_dot = dot(ux_nom, ux);
        delta_q = quat.q_gen(acos(c_dot), v_cross / norm(v_cross));
        R_delta = quat.Rq(delta_q);
        n1 = n1 * R_delta;
    end
    x_arr = zeros(n,3);
    u_arr = zeros(n,3);
    for i = 1:n
        u = utils.unitvec(proj_params.inputRay(1),proj_params.inputRay(2));
        p = proj_params.inputRay(3:5);
        % Use linear model if cubic coefficients are empty, all zeros, or contain NaN
        use_linear = isempty(proj_params.x_cubic) || isempty(proj_params.y_cubic) || ...
                     all(proj_params.x_cubic == 0) || all(proj_params.y_cubic == 0) || ...
                     any(isnan(proj_params.x_cubic)) || any(isnan(proj_params.y_cubic));
        if use_linear
            xTheta = rawx(i)*proj_params.xGalvo(1);
            yTheta = rawy(i)*proj_params.yGalvo(1);
        else
            xnorm = rawx(i)/2^15;
            ynorm = rawy(i)/2^15;
            xTheta = proj_params.x_cubic(1)*xnorm + proj_params.x_cubic(2)*xnorm^2 + proj_params.x_cubic(3)*xnorm^3;
            yTheta = proj_params.y_cubic(1)*ynorm + proj_params.y_cubic(2)*ynorm^2 + proj_params.y_cubic(3)*ynorm^3;
            xTheta = xTheta*2^15;
            yTheta = yTheta*2^15;
            xTheta = xTheta*proj_params.xGalvo(1);
            yTheta = yTheta*proj_params.yGalvo(1);
        end
        RTx = [quat.Rq(quat.q_gen(xTheta,ux)); proj_params.xGalvo(4:6)];
        RTy = [quat.Rq(quat.q_gen(yTheta,uy)); proj_params.yGalvo(4:6)];
        n1_r = [n1, 0]*RTx;
        n2_r = [n2, 0]*RTy;
        pX_r = [proj_params.xMirror(3:5)-proj_params.xGalvo(4:6),1]*RTx;
        pY_r = [proj_params.yMirror(3:5)-proj_params.yGalvo(4:6),1]*RTy;
        x1 = utils.intersect_lineplane(p,u,n1_r,pX_r);
        u1 = utils.reflect_vector(u,n1_r);
        x2 = utils.intersect_lineplane(x1,u1,n2_r,pY_r);
        u2 = utils.reflect_vector(u1,n2_r);
        x_arr(i,:) = x2;
        u_arr(i,:) = u2;
    end
end