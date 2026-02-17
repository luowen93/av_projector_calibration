function y = q_rotvec(q,v)

    qtemp = q_mult(q,[0,v]); % Left mult by q to v
    
    qtemp = q_mult(qtemp,[q(1), -q(2), -q(3), -q(4)]);
    
    y = [qtemp(2) qtemp(3) qtemp(4)];

end