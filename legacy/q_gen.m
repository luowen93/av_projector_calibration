function q = q_gen(theta,u)

    q = [cos(theta/2), u(1)*sin(theta/2), u(2)*sin(theta/2), u(3)*sin(theta/2)];
   
end