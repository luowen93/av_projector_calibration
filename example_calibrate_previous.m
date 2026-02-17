% example_calibrate.m
%
% This script demonstrates two calibration approaches:
%   1. OOP: Using av.AvProjector class with real scan data
%   2. Functional: Using calibrate_joint() with synthetic data to recover
%      perturbed parameters (demonstrates joint R/T + parameter optimization)

clear; clc; close all;

%% ========================================================================
%  PART 1: Functional calibrate_joint Example (Synthetic Data)
%  ========================================================================
%
%  This example shows how to use calibrate_joint() to recover projector
%  parameters when they have been perturbed from nominal values.
%  The joint optimizer simultaneously solves for parameters AND the
%  coordinate transform, avoiding compensation artifacts.

fprintf('=== PART 1: Functional calibrate_joint Example ===\n\n');

% Step 1: Create nominal projector parameters
params_nominal = create_nominal_params();
fprintf('Created nominal 41-element parameter vector.\n');

% Step 2: Create "true" parameters by perturbing nominal values
% We'll perturb LIR theta and phi (the most sensitive parameters)
params_true = params_nominal;
params_true(1) = params_nominal(1) + 0.005;   % LIR theta: +5 mrad
params_true(2) = params_nominal(2) - 0.003;   % LIR phi:   -3 mrad
params_true(7) = params_nominal(7) + 0.002;   % XGalvo phi: +2 mrad

fprintf('Perturbed parameters:\n');
fprintf('  LIR Theta: %.6f -> %.6f (delta = +5 mrad)\n', params_nominal(1), params_true(1));
fprintf('  LIR Phi:   %.6f -> %.6f (delta = -3 mrad)\n', params_nominal(2), params_true(2));
fprintf('  XG Phi:    %.6f -> %.6f (delta = +2 mrad)\n\n', params_nominal(7), params_true(7));

% Step 3: Generate synthetic calibration points in AGS (projector) frame
GRID_SIZE = 15;
Z_PLANE = -120;  % inches (typical working distance)
[X, Y] = meshgrid(linspace(-50, 50, GRID_SIZE), linspace(-50, 50, GRID_SIZE));
points_ags = [X(:), Y(:), repmat(Z_PLANE, GRID_SIZE^2, 1)];
fprintf('Generated %d calibration points at Z = %d inches.\n', size(points_ags, 1), Z_PLANE);

% Step 4: Simulate a coordinate transform (world frame != AGS frame)
% This is typical in real calibration where measurement frame differs from projector frame
angle = deg2rad(2);  % 2 degree rotation
R_world = [cos(angle), -sin(angle), 0; sin(angle), cos(angle), 0; 0, 0, 1];
T_world = [0.5; -0.3; 0.1];  % inches
points_world = (R_world' * (points_ags' - T_world))';
fprintf('Applied coordinate transform: %.1f deg rotation, [%.2f, %.2f, %.2f] in translation.\n\n', ...
    rad2deg(angle), T_world(1), T_world(2), T_world(3));

% Step 5: Generate DAC measurements using TRUE parameters (simulates real measurement)
[dacs_measured, flag] = functional.solve_projection(params_true, points_ags, 4);
if flag.value ~= 0
    error('DAC generation failed: %s', flag.desc);
end
fprintf('Generated %d synthetic DAC measurements using true parameters.\n\n', size(dacs_measured, 1));

% Step 6: Run calibrate_joint starting from NOMINAL parameters
% The solver receives world-frame points but must recover true parameters
fprintf('Running calibrate_joint (starting from nominal parameters)...\n');
fprintf('Solver receives: nominal params + world-frame points + measured DACs\n\n');

[params_recovered, R_recovered, T_recovered, mean_error] = functional.calibrate_joint(...
    params_nominal, 'arkdir', {dacs_measured}, {points_world});

% Step 7: Report results
fprintf('\n--- Results ---\n');
fprintf('Parameter          Nominal      True         Recovered    Error\n');
fprintf('---------------------------------------------------------------\n');
fprintf('LIR Theta (rad)    %+.6f   %+.6f   %+.6f   %.2e\n', ...
    params_nominal(1), params_true(1), params_recovered(1), params_recovered(1) - params_true(1));
fprintf('LIR Phi (rad)      %+.6f   %+.6f   %+.6f   %.2e\n', ...
    params_nominal(2), params_true(2), params_recovered(2), params_recovered(2) - params_true(2));
fprintf('XGalvo Phi (rad)   %+.6f   %+.6f   %+.6f   %.2e\n', ...
    params_nominal(7), params_true(7), params_recovered(7), params_recovered(7) - params_true(7));
fprintf('---------------------------------------------------------------\n');
fprintf('Mean DAC error: %.6f\n\n', mean_error);

% Verify transform recovery
fprintf('Transform Recovery:\n');
fprintf('  R error (Frobenius): %.2e\n', norm(R_recovered{1} - R_world, 'fro'));
fprintf('  T error (norm):      %.2e inches\n\n', norm(T_recovered{1} - T_world));

fprintf('=== End of Functional Example ===\n\n');



fprintf('=== PART 2: Functional Joint Calibration (Real Data) ===\n\n');

% 1. Initialize with nominal parameters
params_init = create_nominal_params();
fprintf('Initialized with nominal parameters.\n\n');

% 2. Load and process data files
data_dir = 'data/13004/';
% files = {'center_scannedFounddacs.txt', 'left_scannedFounddacs.txt', 'right_scannedFounddacs.txt'};
files = {'center_scannedFounddacs.txt'};
fprintf('Loading data from %s...\n', data_dir);

dacs_list = {};
points_list = {};

for i = 1:length(files)
    filepath = fullfile(data_dir, files{i});
    fprintf('Processing %s...\n', files{i});
    
    % Parse the data file
    M = parse_data_file(filepath);
    
    % Separate DACs and points
    dacs = M(:, 1:2);
    points = M(:, 3:5);  % in inches
    
    dacs_list{i} = dacs;
    points_list{i} = points;
    
    fprintf('  Loaded %d points\n', size(points, 1));
end

fprintf('\nData loading complete. Total datasets: %d\n\n', length(files));

% 3. Run joint calibration on all datasets
fprintf('--- Executing Joint Calibration ---\n');
fprintf('Running calibrate_joint with %d datasets...\n', length(files));

[params_final, R_final, T_final, mean_error_final] = functional.calibrate_joint(...
    params_init, 'arkdir', dacs_list, points_list);

fprintf('Calibration complete.\n\n');

% 4. Report final DAC errors for each dataset
fprintf('--- Final DAC Errors ---\n');
fprintf('Dataset          Mean Error    RMS Error\n');
fprintf('-------------------------------------------\n');

fprintf('Parameter Index    Initial Value    Final Value      Deviation\n');
param_names = {
    'LIR Theta', 'LIR Phi', 'LIR X', 'LIR Y', 'LIR Z', ...
    'XGalvo Theta', 'XGalvo Phi', 'XGalvo X', 'XGalvo Y', 'XGalvo Z', ...
    'YGalvo Theta', 'YGalvo Phi', 'YGalvo X', 'YGalvo Y', 'YGalvo Z', ...
    'XMirror Theta', 'XMirror Phi', 'XMirror X', 'XMirror Y', 'XMirror Z', ...
    'YMirror Theta', 'YMirror Phi', 'YMirror X', 'YMirror Y', 'YMirror Z', ...
    'XGalvo K', 'YGalvo K', 'Param 28', 'Param 29', 'Param 30', ...
    'Param 31', 'Param 32', 'Param 33', 'Param 34', 'Param 35', ...
    'X Cubic 1', 'X Cubic 2', 'X Cubic 3', 'Y Cubic 1', 'Y Cubic 2', 'Y Cubic 3'
    };

for i = [1,2,4,5,7] % indices of the ark parameters
    deviation = params_final(i) - params_init(i);
    fprintf('%2d %-18s %+.8e  %+.8e  %+.8e\n', i, param_names{i}, params_init(i), params_final(i), deviation);
end
fprintf('-------------------------------------------------------------------\n');

fprintf('=== End of Functional Joint Calibration Example ===\n\n');


% %% Local Helper Functions

function data_matrix = parse_data_file(file_path)
% Parse scan data file with format: RAW_X: val RAW_Y: val X: val Y: val Z: val
fid = fopen(file_path, 'r');
if fid == -1
    error('Could not open file: %s', file_path);
end

scan_pattern = 'RAW_X: %f RAW_Y: %f X: %f Y: %f Z: %f';
data = textscan(fid, scan_pattern, 'Delimiter', '\n', 'CommentStyle', 'TARGET:');
fclose(fid);

data_matrix = [data{1}, data{2}, data{3}, data{4}, data{5}];
end

function params = create_nominal_params()
% Create 41-element parameter vector with AvProjector default values
%
% Parameter structure:
%   1-5:   inputRay (theta, phi, x, y, z)
%   6-10:  xGalvo (theta, phi, x, y, z)
%   11-15: yGalvo (theta, phi, x, y, z)
%   16-20: xMirror (theta, phi, x, y, z)
%   21-25: yMirror (theta, phi, x, y, z)
%   26:    xGalvo k (rad/count)
%   27:    yGalvo k (rad/count)
%   36-38: x_cubic
%   39-41: y_cubic

params = zeros(1, 41);

% inputRay: direction [theta=0, phi=pi/2] pointing along +Z, origin at [0,0,0]
params(1) = 0;        % theta
params(2) = pi/2;     % phi
params(3:5) = [0, 0, 0];

% xGalvo: axis direction [theta=0, phi=pi], point on axis
params(6) = 0;
params(7) = pi;
params(8:10) = [1.1938/sqrt(2), -1.1938/sqrt(2), 0];
params(26) = -8.0e-06;  % k (rad/count)

% yGalvo: axis direction [theta=0, phi=pi/2], point on axis
params(11) = 0;
params(12) = pi/2;
params(13:15) = [0, 15.500756, -0.710099];
params(27) = -8.0e-06;  % k (rad/count)

% xMirror: normal direction, point on mirror
params(16) = 3/4*pi;
params(17) = pi/2;
params(18:20) = [0, 0, 0];

% yMirror: normal direction, point on mirror
params(21) = 3/2*pi;
params(22) = deg2rad(53.5);
params(23:25) = [0, 14.5411115, 0];

% Cubic correction terms (zero by default)
params(36:41) = 0;
end