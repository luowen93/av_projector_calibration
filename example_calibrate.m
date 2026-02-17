% example_calibrate.m
%
% This script demonstrates calibrate_joint() across all solver modes:
%   Part 1: Synthetic data - parameter recovery for arkdir, slopegalvo,
%           arkdirslope, and arkslope modes
%   Part 2: Real scan data - calibration on measured projector data

clear; clc; close all;

%% ========================================================================
%  PART 1: Synthetic Data - Parameter Recovery
%  ========================================================================
%
%  For each mode, we perturb the relevant parameters from nominal values,
%  generate synthetic DACs, and verify that calibrate_joint recovers them.

fprintf('=== PART 1: Synthetic Parameter Recovery ===\n\n');

% Common setup
params_nominal = create_nominal_params();
fprintf('Created nominal 41-element parameter vector.\n');

GRID_SIZE = 15;
Z_PLANE = -120;
[X, Y] = meshgrid(linspace(-50, 50, GRID_SIZE), linspace(-50, 50, GRID_SIZE));
points_ags = [X(:), Y(:), repmat(Z_PLANE, GRID_SIZE^2, 1)];
fprintf('Generated %d calibration points at Z = %d inches.\n', size(points_ags, 1), Z_PLANE);

% Coordinate transform (world frame != AGS frame)
angle = deg2rad(2);
R_world = [cos(angle), -sin(angle), 0; sin(angle), cos(angle), 0; 0, 0, 1];
T_world = [0.5; -0.3; 0.1];
points_world = (R_world' * (points_ags' - T_world))';
fprintf('Coordinate transform: %.1f deg rotation, [%.2f, %.2f, %.2f] in translation.\n\n', ...
    rad2deg(angle), T_world(1), T_world(2), T_world(3));

%% --- Mode 1: arkdir (3 params: LIR theta/phi, XGalvo phi) ---

fprintf('--- Mode 1: arkdir (3 params) ---\n\n');

params_true_arkdir = params_nominal;
params_true_arkdir(1) = params_nominal(1) + 0.005;   % LIR theta: +5 mrad
params_true_arkdir(2) = params_nominal(2) - 0.003;   % LIR phi:   -3 mrad
params_true_arkdir(7) = params_nominal(7) + 0.002;   % XGalvo phi: +2 mrad

[dacs_arkdir, flag] = functional.solve_projection(params_true_arkdir, points_ags, 4);
if flag.value ~= 0, error('DAC generation failed: %s', flag.desc); end

fprintf('Running calibrate_joint with arkdir...\n');
tic;
[p_arkdir, R_arkdir, T_arkdir, err_arkdir] = functional.calibrate_joint(...
    params_nominal, 'arkdir', {dacs_arkdir}, {points_world});
t_arkdir = toc;

print_results('arkdir', ...
    {'LIR Theta (1)', 'LIR Phi (2)', 'XGalvo Phi (7)'}, ...
    [1, 2, 7], params_nominal, params_true_arkdir, p_arkdir, ...
    err_arkdir, t_arkdir, R_arkdir{1}, T_arkdir{1}, R_world, T_world);

%% --- Mode 2: slopegalvo (2 params: XGalvo k, YGalvo k) ---

fprintf('--- Mode 2: slopegalvo (2 params) ---\n\n');

params_true_slope = params_nominal;
params_true_slope(26) = params_nominal(26) * 1.02;   % XGalvo k: +2%
params_true_slope(27) = params_nominal(27) * 0.98;   % YGalvo k: -2%

[dacs_slope, flag] = functional.solve_projection(params_true_slope, points_ags, 4);
if flag.value ~= 0, error('DAC generation failed: %s', flag.desc); end

fprintf('Running calibrate_joint with slopegalvo...\n');
tic;
[p_slope, R_slope, T_slope, err_slope] = functional.calibrate_joint(...
    params_nominal, 'slopegalvo', {dacs_slope}, {points_world});
t_slope = toc;

print_results('slopegalvo', ...
    {'XGalvo K (26)', 'YGalvo K (27)'}, ...
    [26, 27], params_nominal, params_true_slope, p_slope, ...
    err_slope, t_slope, R_slope{1}, T_slope{1}, R_world, T_world);

%% --- Mode 3: arkdirslope (5 params: LIR theta/phi, XGalvo phi, XGalvo k, YGalvo k) ---

fprintf('--- Mode 3: arkdirslope (5 params) ---\n\n');

params_true_dirslope = params_nominal;
params_true_dirslope(1)  = params_nominal(1)  + 0.005;   % LIR theta: +5 mrad
params_true_dirslope(2)  = params_nominal(2)  - 0.003;   % LIR phi:   -3 mrad
params_true_dirslope(7)  = params_nominal(7)  + 0.002;   % XGalvo phi: +2 mrad
params_true_dirslope(26) = params_nominal(26) * 1.02;    % XGalvo k: +2%
params_true_dirslope(27) = params_nominal(27) * 0.98;    % YGalvo k: -2%

[dacs_dirslope, flag] = functional.solve_projection(params_true_dirslope, points_ags, 4);
if flag.value ~= 0, error('DAC generation failed: %s', flag.desc); end

fprintf('Running calibrate_joint with arkdirslope...\n');
tic;
[p_dirslope, R_dirslope, T_dirslope, err_dirslope] = functional.calibrate_joint(...
    params_nominal, 'arkdirslope', {dacs_dirslope}, {points_world});
t_dirslope = toc;

print_results('arkdirslope', ...
    {'LIR Theta (1)', 'LIR Phi (2)', 'XGalvo Phi (7)', 'XGalvo K (26)', 'YGalvo K (27)'}, ...
    [1, 2, 7, 26, 27], params_nominal, params_true_dirslope, p_dirslope, ...
    err_dirslope, t_dirslope, R_dirslope{1}, T_dirslope{1}, R_world, T_world);

%% --- Mode 4: arkslope (7 params: LIR theta/phi/y/z, XGalvo phi, XGalvo k, YGalvo k) ---

fprintf('--- Mode 4: arkslope (7 params) ---\n\n');

params_true_arkslope = params_nominal;
params_true_arkslope(1)  = params_nominal(1)  + 0.005;   % LIR theta: +5 mrad
params_true_arkslope(2)  = params_nominal(2)  - 0.003;   % LIR phi:   -3 mrad
params_true_arkslope(4)  = params_nominal(4)  + 0.010;   % LIR y:     +10 mil
params_true_arkslope(5)  = params_nominal(5)  - 0.008;   % LIR z:     -8 mil
params_true_arkslope(7)  = params_nominal(7)  + 0.002;   % XGalvo phi: +2 mrad
params_true_arkslope(26) = params_nominal(26) * 1.02;    % XGalvo k: +2%
params_true_arkslope(27) = params_nominal(27) * 0.98;    % YGalvo k: -2%

[dacs_arkslope, flag] = functional.solve_projection(params_true_arkslope, points_ags, 4);
if flag.value ~= 0, error('DAC generation failed: %s', flag.desc); end

fprintf('Running calibrate_joint with arkslope...\n');
tic;
[p_arkslope, R_arkslope, T_arkslope, err_arkslope] = functional.calibrate_joint(...
    params_nominal, 'arkslope', {dacs_arkslope}, {points_world});
t_arkslope = toc;

print_results('arkslope', ...
    {'LIR Theta (1)', 'LIR Phi (2)', 'LIR Y (4)', 'LIR Z (5)', 'XGalvo Phi (7)', 'XGalvo K (26)', 'YGalvo K (27)'}, ...
    [1, 2, 4, 5, 7, 26, 27], params_nominal, params_true_arkslope, p_arkslope, ...
    err_arkslope, t_arkslope, R_arkslope{1}, T_arkslope{1}, R_world, T_world);

fprintf('=== End of Part 1 ===\n\n');



fprintf('=== PART 2: Real Data Calibration ===\n\n');

% 1. Initialize with nominal parameters
params_init = create_nominal_params();
fprintf('Initialized with nominal parameters.\n\n');

% 2. Load and process data files
data_dir = 'data/13004/';
files = {'center_scannedFounddacs.txt'};
fprintf('Loading data from %s...\n', data_dir);

dacs_list = {};
points_list = {};

for i = 1:length(files)
    filepath = fullfile(data_dir, files{i});
    fprintf('Processing %s...\n', files{i});
    M = parse_data_file(filepath);
    dacs_list{i} = M(:, 1:2);
    points_list{i} = M(:, 3:5);
    fprintf('  Loaded %d points\n', size(points_list{i}, 1));
end
fprintf('\nData loading complete. Total datasets: %d\n\n', length(files));

% 3. Run each calibration mode on real data
modes = {'arkdir', 'slopegalvo', 'arkdirslope', 'arkslope'};
param_indices_map = {[1,2,7], [26,27], [1,2,7,26,27], [1,2,4,5,7,26,27]};
param_names_map = {
    {'LIR Theta (1)', 'LIR Phi (2)', 'XGalvo Phi (7)'}, ...
    {'XGalvo K (26)', 'YGalvo K (27)'}, ...
    {'LIR Theta (1)', 'LIR Phi (2)', 'XGalvo Phi (7)', 'XGalvo K (26)', 'YGalvo K (27)'}, ...
    {'LIR Theta (1)', 'LIR Phi (2)', 'LIR Y (4)', 'LIR Z (5)', 'XGalvo Phi (7)', 'XGalvo K (26)', 'YGalvo K (27)'} ...
};

for m = 1:length(modes)
    mode = modes{m};
    fprintf('--- Real Data: %s ---\n', mode);

    tic;
    [p_out, R_out, T_out, err_out] = functional.calibrate_joint(...
        params_init, mode, dacs_list, points_list);
    elapsed = toc;

    fprintf('  Mean DAC error: %.4f  (%.2f sec)\n', err_out, elapsed);
    fprintf('  Parameter deviations from nominal:\n');
    idx = param_indices_map{m};
    names = param_names_map{m};
    for k = 1:length(idx)
        fprintf('    %-18s %+.8e -> %+.8e  (delta = %+.4e)\n', ...
            names{k}, params_init(idx(k)), p_out(idx(k)), p_out(idx(k)) - params_init(idx(k)));
    end
    fprintf('\n');
end

fprintf('=== End of Part 2 ===\n\n');


%% Local Helper Functions

function print_results(mode_name, param_names, param_idx, p_nom, p_true, p_rec, ...
    mean_err, elapsed, R_rec, T_rec, R_true, T_true)
% PRINT_RESULTS - Display parameter recovery results for a calibration mode

fprintf('\n--- %s Results ---\n', mode_name);
fprintf('Parameter          Nominal         True            Recovered       Error\n');
fprintf('------------------------------------------------------------------------\n');
for k = 1:length(param_idx)
    i = param_idx(k);
    fprintf('%-18s %+.8e  %+.8e  %+.8e  %+.2e\n', ...
        param_names{k}, p_nom(i), p_true(i), p_rec(i), p_rec(i) - p_true(i));
end
fprintf('------------------------------------------------------------------------\n');
fprintf('Mean DAC error: %.6f\n', mean_err);
fprintf('Time: %.2f sec\n', elapsed);
fprintf('R recovery error: %.2e\n', norm(R_rec - R_true, 'fro'));
fprintf('T recovery error: %.2e in\n\n', norm(T_rec - T_true));
end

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