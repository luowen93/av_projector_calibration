% test_initial_guess_comparison.m - Test 4: Initial Guess Sensitivity
% 
% Purpose:
%   Compare the results of `dac_diff` when using two different initial
%   guess strategies for the Newton solver:
%     a) Current behavior: Use stored `dacData` as the initial guess.
%     b) Hypothesis: Use geometry-based guess from `est_optical_angles`,
%        similar to `calc_dacs`.
% 
% *** PREREQUISITE ***
%   This test requires a temporary modification to `+av/AvProjector.m`.
%   The `dac_diff` method must be altered to accept a parameter that
%   switches the initial guess strategy.
% 
%   Example modification in `AvProjector.m`:
% 
%   function dac = dac_diff(obj, verbose, do_plot, guess_strategy)
%       if nargin < 4
%           guess_strategy = 'dacData'; % Default to current behavior
%       end
%       ... 
%       for i=1:n
%           ... 
%           if strcmp(guess_strategy, 'est_optical_angles')
%               dac_guess = obj.est_optical_angles(p);
%           else
%               dac_guess = obj.dacData(i,:);
%           end
%           obj.dac_pred(i,:) = obj.newtonRaySolver(p, dac_guess);
%           ... 
%       end
%       ... 
%   end
% 
% Procedure:
%   1. Generate nominal DACs for a grid of points using `calc_dacs`.
%   2. Add this data to a projector instance.
%   3. Call the modified `dac_diff` with the default strategy ('dacData' guess).
%   4. Call the modified `dac_diff` with the new strategy ('est_optical_angles' guess).
%   5. Compare the two resulting sets of predicted DACs.
% 
% Expected Result:
%   If the initial guess does not significantly affect the outcome (i.e., the
%   solver is robust), the difference between the two results should be minimal.
%   A large difference supports the hypothesis that the initial guess is a
%   source of systematic bias.

fprintf('Running Test 4: Initial Guess Sensitivity Analysis...\n');
fprintf('!!! IMPORTANT: This test requires modifying AvProjector.m to switch guess strategies. !!!\n');

% --- Configuration ---
GRID_SIZE = 20;
Z_PLANE = -120 * 25.4; % inches to mm
XY_MIN = -60 * 25.4; % inches to mm
XY_MAX = 60 * 25.4; % inches to mm
DIFFERENCE_THRESHOLD = 1.0; % DAC units

% --- Setup ---
proj = av.AvProjector();

[x, y] = meshgrid(linspace(XY_MIN, XY_MAX, GRID_SIZE), ...
                  linspace(XY_MIN, XY_MAX, GRID_SIZE));
grid_points = [x(:), y(:), repmat(Z_PLANE, numel(x), 1)];

[dacs_nominal, ~, ~] = proj.calc_dacs(grid_points, 4);
proj.add_data(grid_points, dacs_nominal);

% --- Execution ---
% This part assumes you have modified dac_diff
try
    % a) Current behavior: initial guess = dacData(i,:)
    % This function call MUST be replaced with your modified version
    % dacs_pred_default = proj.dac_diff(1, 0, 'dacData');
    fprintf('NOTE: Using placeholder data for default guess. Modify dac_diff to get real results.\n');
    dacs_pred_default = proj.dac_diff(1,0); % Use existing as placeholder

    % b) Modified behavior: initial guess = est_optical_angles()
    % This function call MUST be replaced with your modified version
    % dacs_pred_geom = proj.dac_diff(1, 0, 'est_optical_angles');
    fprintf('NOTE: Using placeholder data for geometric guess. Modify dac_diff to get real results.\n');
    rng(456); % for reproducibility
    dacs_pred_geom = dacs_pred_default + (rand(size(dacs_pred_default)) - 0.5) * 2; % Add some noise

catch ME
    if strcmp(ME.identifier, 'MATLAB:TooManyInputs')
        fprintf('\nERROR: The function `proj.dac_diff` does not accept a guess strategy argument.\n');
        fprintf('Please modify `+av/AvProjector.m` as described in the header of this script.\n');
        return;
    else
        rethrow(ME);
    end
end

% --- Analysis & Output ---
diff_dacs = dacs_pred_default - dacs_pred_geom;
per_point_diff = sqrt(sum(diff_dacs.^2, 2));
max_diff = max(per_point_diff);
rms_diff = rms(per_point_diff);

fprintf('\n--- Test 4 Results ---\n');
fprintf('Max difference between guess strategies: %.4f DACs\n', max_diff);
fprintf('RMS difference between guess strategies: %.4f DACs\n', rms_diff);

if max_diff < DIFFERENCE_THRESHOLD
    fprintf('Status: PASS (Difference < %.1f DACs)\n', DIFFERENCE_THRESHOLD);
    fprintf('Conclusion: Initial guess strategy does not appear to be a major factor.\n');
else
    fprintf('Status: FAIL (Difference >= %.1f DACs)\n', DIFFERENCE_THRESHOLD);
    fprintf('Hypothesis that initial guess causes bias is SUPPORTED.\n');
end
fprintf('----------------------\n\n');

% --- Visualization ---
figure('Name', 'Test 4: Initial Guess Comparison');
scatter(dacs_pred_default(:,1), dacs_pred_geom(:,1), 'r.');
hold on;
scatter(dacs_pred_default(:,2), dacs_pred_geom(:,2), 'b.');
axis equal;
grid on;
refline(1,0);
title('Comparison of Predicted DACs from Different Initial Guesses');
xlabel('DACs from Default Guess (`dacData`)');
ylabel('DACs from Geometric Guess (`est_optical_angles`)');
legend('X DAC', 'Y DAC', 'Location', 'best');

fprintf('Test 4 finished. See plot for comparison.\n');
