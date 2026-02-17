function av_pts = ei2ags(proj_params,X)
    Y_ags = [1,0,0; 0,1,0; 0,0,1; 0,0,0];
    Y_ei = functional.ags2ei(proj_params, Y_ags)/25.4;
    [R_ags,t_ags] = utils.solve_transform(Y_ei,Y_ags);
    X = X/25.4;
    av_pts = (R_ags*X'+t_ags)';
end