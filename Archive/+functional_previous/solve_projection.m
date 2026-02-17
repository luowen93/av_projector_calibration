function [dacs, flag] = solve_projection(params_vec, xi, max_iters, output_in_radians)
    % SOLVE_PROJECTION - Given a projector model, this function will find the dac values 
    % that will produce a ray that passes through the given point in space, xi.
    % This is the inverse of the projector model.
    %
    % Inputs:
    %   params_vec - A vector of projector parameters.
    %   xi - An Nx3 matrix of points in space.
    %   max_iters - The maximum number of iterations for the solver.
    %   output_in_radians - (Optional) If true, the output will be in radians. 
    %                       Defaults to false (DAC values).
    %
    % Outputs:
    %   dacs - An Nx2 matrix of DAC values or radians.
    %   flag - A struct with a value and description of the outcome.
    if nargin < 4
        output_in_radians = false;
    end
    % Create a struct with all projector parameters
    proj_params.inputRay = params_vec(1:5);
    proj_params.xGalvo = params_vec([26,6:10]);
    proj_params.yGalvo = params_vec([27,11:15]);
    proj_params.xMirror = params_vec(16:20);
    proj_params.yMirror = params_vec(21:25);
    proj_params.x_cubic = params_vec(36:38);
    proj_params.y_cubic = params_vec(39:41);

    flag = struct("value", 0, "desc", "Successful calculation of DACs.");
    if ~isnumeric(xi) || isempty(xi) || any(isnan(xi(:))) || any(isinf(xi(:)))
        flag.value = 1;
        flag.desc = "Input xi must be a numeric matrix with finite values.";
        dacs = [];
        return
    end
    if ~isscalar(max_iters) || ~isnumeric(max_iters) || max_iters <= 0 || mod(max_iters, 1) ~= 0
        flag.value = 1;
        flag.desc = "Input iters must be a positive integer.";
        dacs = [];
        return
    end
    xi = functional.ags2ei(proj_params, xi);
    n = size(xi, 1);
    rad2dac = 1 / (8 * 10^-6);
    dacs = zeros(n, 2);
    x_ags = functional.ei2ags(proj_params, xi);
    [H, V] = av.est_optical_angles(x_ags, 0.38);
    for i = 1:n
        dx = zeros(2,1); 
        x = [H(i) / 2 * rad2dac, V(i) / 2 * rad2dac];
        for j = 1:max_iters
            D = zeros(3,2);
            f0 = functional.ray_explicit_hom(proj_params, x, xi(i, :));
            step = 1;
            g = functional.ray_explicit_hom(proj_params, x + [step, 0], xi(i, :));
            h = functional.ray_explicit_hom(proj_params, x + [0, step], xi(i, :));
            D(:, 1) = (g - f0);
            D(:, 2) = (h - f0);
            dx = D \ (-f0);
            x = x + dx';
            if norm(dx) < 1.0
                break
            end
        end
        if norm(dx) > 1.0
            flag.value = 1;
            flag.desc = "DAC Solver convergence failure";
            dacs = [];
            return
        end
        dacs(i, :) = x;
    end

    if output_in_radians
        dacs = dacs / rad2dac;
    end
end