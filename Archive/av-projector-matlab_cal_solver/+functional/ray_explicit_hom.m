function f = ray_explicit_hom(proj_params,xd,xi)
    f = zeros(3,1);
    xDAC = xd(1);
    yDAC = xd(2);
    [x,u] = functional.calc_rays(proj_params,xDAC,yDAC);
    lambda = norm(xi-x);
    f(1,1) = (xi(1)-x(1))-lambda*u(1);
    f(2,1) = (xi(2)-x(2))-lambda*u(2);
    f(3,1) = (xi(3)-x(3))-lambda*u(3);
end