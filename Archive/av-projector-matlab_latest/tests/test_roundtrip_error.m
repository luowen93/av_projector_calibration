% test_roundtrip_error.m - Test 1: Round-Trip DAC Error (Same Parameters)
%
% Purpose: 
%   Verify that calc_dacs and dac_diff produce the same DACs when using 
%   identical projector parameters. This tests for systematic bias in the
%   Newton solver implementations.
%
% Procedure:
%   1. Create a nominal AvProjector.
%   2. Generate a grid of 3D points.
%   3. Use `calc_dacs` to find the DAC values for these points.
%   4. Create a second, identical AvProjector.
%   5. Add the points and calculated DACs as calibration data.
%   6. Use `dac_diff` to predict the DACs from the 3D points.
%   7. Compare the DACs from `calc_dacs` and `dac_diff`.
%
% Expected Result:
%   If the solvers are symmetric, the error between the two sets of DACs
%   should be very small (less than 1.0 DAC count). A large error
%   supports the hypothesis of asymmetric DAC inversion.

fprintf('Running Test 1: Round-Trip DAC Error...\n');

% Grid specification
GRID_SIZE = 20;
Z_PLANE = -120 * 25.4; % inches to mm
XY_MIN = -60 * 25.4; % inches to mm
XY_MAX = 60 * 25.4; % inches to mm

% 1. Create a nominal AvProjector
proj_nominal = av.AvProjector();

% 2. Generate grid of points
[x, y] = meshgrid(linspace(XY_MIN, XY_MAX, GRID_SIZE), ...
                  linspace(XY_MIN, XY_MAX, GRID_SIZE));
grid_points = [x(:), y(:), repmat(Z_PLANE, numel(x), 1)];

% 3. Generate synthetic DACs using calc_dacs
max_iters = 4;
[dacs_calc, ~] = proj_nominal.calc_dacs(grid_points, max_iters);
fprintf('Generated %d DAC pairs with calc_dacs.\n', size(dacs_calc, 1));

% 4. Create a second nominal AvProjector with identical parameters
proj_solver = av.AvProjector();
% Ensure parameters are identical (they are by default constructor)

% 5. Add the synthetic data using add_data()
M = [dacs_calc, grid_points];
R_identity = eye(3);
t_zero = zeros(3, 1);
% proj_solver = proj_solver.add_data(M, R_identity, t_zero, 'in');
proj_solver =proj_solver.add_data(M, R_identity, t_zero, 'in');

% 6. Compute DACs using dac_diff(1, 0)
% The arguments (1, 0) are for verbosity and debug plotting, not relevant to the calculation itself
dacs_diff = proj_solver.dac_diff(1, 0);
fprintf('Predicted %d DAC pairs with dac_diff.\n', size(dacs_diff, 1));

% 7. Compare results
if size(dacs_calc, 1) ~= size(dacs_diff, 1)
    error('Mismatch in number of DACs returned.');
end

per_point_error = sqrt(sum((dacs_calc - dacs_diff).^2, 2));
max_error = max(per_point_error);
rms_error = rms(per_point_error);

% --- Outputs ---
fprintf('\n--- Test 1 Results ---\n');
fprintf('Max round-trip error: %.4f DACs\n', max_error);
fprintf('RMS round-trip error: %.4f DACs\n', rms_error);

% Pass/Fail Status
pass_threshold = 1.0;
if max_error < pass_threshold
    fprintf('Status: PASS (Max error < %.2f DACs)\n', pass_threshold);
else
    fprintf('Status: FAIL (Max error >= %.2f DACs)\n', pass_threshold);
    fprintf('Hypothesis of asymmetric DAC inversion is SUPPORTED.\n');
end
fprintf('----------------------\n\n');

% Figure 1: Histogram of per-point errors
figure('Name', 'Test 1: Round-Trip Error Distribution');
histogram(per_point_error, 50);
title('Histogram of Per-Point Round-Trip Errors');
xlabel('Error (DAC counts)');
ylabel('Frequency');
grid on;

% Figure 2: Scatter plot of error vs DAC magnitude
dacs_calc_mag = sqrt(sum(dacs_calc.^2, 2));
figure('Name', 'Test 1: Error vs DAC Magnitude');
scatter(dacs_calc_mag, per_point_error, '.');
title('Round-Trip Error vs. DAC Magnitude');
xlabel('Magnitude of Calculated DACs');
ylabel('Error (DAC counts)');
grid on;
