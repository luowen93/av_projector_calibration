% test_perturbation_sensitivity.m - Test 2: Round-Trip Error vs Parameter Perturbation
% 
% Purpose:
%   Measure how the round-trip error between `calc_dacs` and `dac_diff`
%   changes as projector parameters are perturbed away from their nominal values.
% 
% Procedure:
%   1. Create a nominal AvProjector and generate reference DACs with `calc_dacs`.
%   2. Define a set of parameters to test and perturbation magnitudes.
%   3. For each parameter and perturbation:
%      a. Create a perturbed projector.
%      b. Add the reference DAC data (from the nominal projector) to it.
%      c. Compute predicted DACs using `dac_diff` with the perturbed parameters.
%      d. Calculate and record the max and RMS error.
%   4. Plot the error as a function of perturbation magnitude.
% 
% Expected Result:
%   If the solvers are symmetric and well-behaved, the error should scale
%   smoothly and predictably with the perturbation magnitude. Any sharp jumps
%   or non-monotonic behavior could indicate a systematic bias introduced by
%   the solver asymmetry.

fprintf('Running Test 2: Perturbation Sensitivity Analysis...\n');

% --- Configuration ---
% Grid specification
GRID_SIZE = 15;
Z_PLANE = -120 * 25.4; % inches to mm
XY_MIN = -60 * 25.4; % inches to mm
XY_MAX = 60 * 25.4; % inches to mm

% Parameters to test
params_to_test = {
    'inputRay(1)', 'theta_in', [0, 1e-4, 1e-3, 1e-2];       % rad
    'inputRay(2)', 'phi_in',   [0, 1e-4, 1e-3, 1e-2];       % rad
    'inputRay(4)', 'y_pos_in', [0, 0.1, 1.0, 10.0];        % mm
    'yGalvo(2)', 'theta_y',    [0, 1e-4, 1e-3, 1e-2]        % rad
};

% --- Setup ---
% 1. Create nominal projector and generate reference DACs
proj_nominal = av.AvProjector();

[x, y] = meshgrid(linspace(XY_MIN, XY_MAX, GRID_SIZE), ...
                  linspace(XY_MIN, XY_MAX, GRID_SIZE));
grid_points = [x(:), y(:), repmat(Z_PLANE, numel(x), 1)];

[dacs_nominal, ~, ~] = proj_nominal.calc_dacs(grid_points, 4);
fprintf('Generated %d nominal DACs with `calc_dacs`.\n', size(dacs_nominal, 1));

% --- Execution ---
results = {};
for p_idx = 1:size(params_to_test, 1)
    param_name_str = params_to_test{p_idx, 1};
    param_label = params_to_test{p_idx, 2};
    perturbations = params_to_test{p_idx, 3};
    
    fprintf('\nTesting parameter: %s\n', param_name_str);
    
    errors = zeros(length(perturbations), 2); % [max_err, rms_err]
    
    for mag_idx = 1:length(perturbations)
        perturb_mag = perturbations(mag_idx);
        
        % a. Create perturbed projector
        proj_perturbed = av.AvProjector(); % Start with nominal
        
        % Get current value and apply perturbation
        current_val_str = sprintf('proj_perturbed.%s', param_name_str);
        current_val = eval(current_val_str);
        
        % Apply the perturbation
        eval(sprintf('%s = %f;', current_val_str, current_val + perturb_mag));

        % b. Add the nominal DAC data
        proj_perturbed.add_data(grid_points, dacs_nominal);
        
        % c. Compute dac_diff with perturbed parameters
        dacs_perturbed_pred = proj_perturbed.dac_diff(1, 0);
        
        % d. Record max error and RMS error
        per_point_error = sqrt(sum((dacs_nominal - dacs_perturbed_pred).^2, 2));
        errors(mag_idx, 1) = max(per_point_error);
        errors(mag_idx, 2) = rms(per_point_error);
        
        fprintf('  Perturbation: %e | Max Error: %.4f | RMS Error: %.4f\n', ...
            perturb_mag, errors(mag_idx, 1), errors(mag_idx, 2));
    end
    
    results{p_idx}.param_name = param_name_str;
    results{p_idx}.param_label = param_label;
    results{p_idx}.perturbations = perturbations;
    results{p_idx}.errors = errors;
end

% --- Plotting ---
figure('Name', 'Test 2: Perturbation Sensitivity');
num_params = length(results);
for p_idx = 1:num_params
    subplot(2, 2, p_idx);
    
    perturbations = results{p_idx}.perturbations;
    max_errors = results{p_idx}.errors(:, 1);
    
    % Use log-log plot, handle zero perturbation carefully
    plot_perturb = perturbations;
    if any(plot_perturb == 0)
        plot_perturb(plot_perturb == 0) = min(plot_perturb(plot_perturb > 0)) / 10;
        if isempty(plot_perturb(plot_perturb > 0)) % all zero
            plot_perturb = ones(size(plot_perturb))*1e-5;
        end
    end

    loglog(plot_perturb, max_errors, '-o');
    
    title(sprintf('Error vs. Perturbation for %s', results{p_idx}.param_label));
    xlabel('Perturbation Magnitude');
    ylabel('Max Round-Trip Error (DACs)');
    grid on;
    axis tight;
end
fprintf('\nTest 2 finished. See plot for results.\n\n');
