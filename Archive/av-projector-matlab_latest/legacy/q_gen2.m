function q = q_gen2(angs)
    psi = angs(1);
    theta = angs(2);
    phi = angs(3);
    
    u = unitvec(theta,phi);
    q = [cos(psi/2), u(1)*sin(psi/2), u(2)*sin(psi/2), u(3)*sin(psi/2)];
   
end