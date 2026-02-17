% run_calibration_comparison.m
%
% This script runs a comparison of the joint calibration solver using
% different subsets of scan data.
%
% The goal is to evaluate the stability of the solved parameters when using
% data from different viewpoints (center, left, right) individually versus
% using all data jointly.
%
% The script performs four calibration runs:
%   1. Center data only
%   2. Left data only
%   3. Right data only
%   4. All three datasets combined
%
% It then tabulates the key recovered parameters and generates a markdown
% report with an analysis.

clear; clc; close all;

fprintf('=== Joint Solver View Comparison ===\n\n');

%% ========================================================================
%  Setup
%  ========================================================================

% 1. Initialize with nominal parameters
params_init = create_nominal_params();
fprintf('Initialized with nominal parameters.\n\n');

% 2. Define data files and directories
data_dir = 'data/13004/';
files_to_process = {
    'center', {'center_scannedFounddacs.txt'};
    'left',   {'left_scannedFounddacs.txt'};
    'right',  {'right_scannedFounddacs.txt'};
    'all',    {'center_scannedFounddacs.txt', 'left_scannedFounddacs.txt', 'right_scannedFounddacs.txt'};
    };

% Parameter indices and names to report
param_indices = [1, 2, 4, 5, 7];
param_names = {
    'LIR Theta', 'LIR Phi', 'LIR Y', 'LIR Z', 'XGalvo Phi'
    };

% Store results
results = struct();

%% ========================================================================
%  Run Calibrations
%  ========================================================================

for i = 1:size(files_to_process, 1)
    run_name = files_to_process{i, 1};
    files = files_to_process{i, 2};
    
    fprintf('--- Starting Run: %s ---\n', upper(run_name));
    
    % Load data for the current run
    dacs_list = {};
    points_list = {};
    for j = 1:length(files)
        filepath = fullfile(data_dir, files{j});
        fprintf('  Loading data from %s...\n', files{j});
        M = parse_data_file(filepath);
        dacs_list{j} = M(:, 1:2);
        points_list{j} = M(:, 3:5);
        fprintf('    Loaded %d points.\n', size(points_list{j}, 1));
    end
    
    % Run joint calibration
    fprintf('  Running calibrate_joint with %d dataset(s)...\n', length(files));
    [params_final, R_final, T_final, mean_error] = functional.calibrate_joint(...
        params_init, 'arkdir', dacs_list, points_list);
    fprintf('  Calibration complete. Mean DAC error: %.6f\n', mean_error);
    
    % Store results
    results.(run_name).params = params_final;
    results.(run_name).R = R_final;
    results.(run_name).T = T_final;
    results.(run_name).mean_error = mean_error;
    
    fprintf('--- Run %s Complete ---\n\n', upper(run_name));
end

%% ========================================================================
%  Generate Report
%  ========================================================================

fprintf('=== Parameter Comparison Report (Console) ===\n\n');

% Create header
header = sprintf('%%-15s | %%-15s |', 'Parameter', 'Initial');
run_names = fieldnames(results);
for i = 1:length(run_names)
    header = [header, sprintf(' %%-15s |', run_names{i})];
end
fprintf('%s\n', header);
fprintf('%s\n', repmat('-', 1, strlength(header)));

% Create table rows
for i = 1:length(param_indices)
    p_idx = param_indices(i);
    p_name = param_names{i};
    
    row_str = sprintf('%-15s | %+15.8e |', p_name, params_init(p_idx));
    
    for j = 1:length(run_names)
        run_name = run_names{j};
        param_val = results.(run_name).params(p_idx);
        row_str = [row_str, sprintf(' %+15.8e |', param_val)];
    end
    fprintf('%s\n', row_str);
end
fprintf('\n');


% --- Save results to a file ---
save('calibration_comparison_results.mat', 'results', 'params_init');
fprintf('Detailed results saved to calibration_comparison_results.mat\n\n');

% --- Generate Markdown Report ---
fid = fopen('joint_solver_views.md', 'w');
if fid == -1
    error('Could not open joint_solver_views.md for writing.');
end

fprintf(fid, '# Joint Solver View Comparison Report\n\n');
fprintf(fid, 'This report analyzes the stability of projector calibration parameters when solved using different subsets of scan data. The goal is to determine if calibrating with a single view (center, left, or right) is sufficient, or if a joint calibration using all views provides more stable and accurate results.\n\n');
fprintf(fid, '## Experimental Setup\n\n');
fprintf(fid, 'The calibration was performed using `functional.calibrate_joint` with four different data configurations:');
fprintf(fid, '1.  **Center:** Using only the `center_scannedFounddacs.txt` dataset.\n');
fprintf(fid, '2.  **Left:** Using only the `left_scannedFounddacs.txt` dataset.\n');
fprintf(fid, '3.  **Right:** Using only the `right_scannedFounddacs.txt` dataset.\n');
fprintf(fid, '4.  **All:** Using all three datasets simultaneously.\n\n');
fprintf(fid, 'All runs started from the same set of nominal initial parameters.\n\n');
fprintf(fid, '## Parameter Comparison Table\n\n');
fprintf(fid, 'The table below shows the recovered values for key parameters across the four runs. These parameters are known to be sensitive and critical to the projectors accuracy.\n\n');

% Markdown table header
md_header = sprintf('| %-15s | %-15s |', 'Parameter', 'Initial');
md_divider = sprintf('|:----------------|:----------------|');
run_names_sorted = {
    'center', 'left', 'right', 'all'
    }; % Ensure order
for i = 1:length(run_names_sorted)
    md_header = [md_header, sprintf(' %-15s |', run_names_sorted{i})];
    md_divider = [md_divider, ':----------------|'];
end
fprintf(fid, '%s\n', md_header);
fprintf(fid, '%s\n', md_divider);

% Markdown table rows
for i = 1:length(param_indices)
    p_idx = param_indices(i);
    p_name = param_names{i};
    
    row_str = sprintf('| %-15s | `%+14.6e` |', p_name, params_init(p_idx));
    
    for j = 1:length(run_names_sorted)
        run_name = run_names_sorted{j};
        param_val = results.(run_name).params(p_idx);
        row_str = [row_str, sprintf(' `%+14.6e` |', param_val)];
    end
    fprintf(fid, '%s\n', row_str);
end
fprintf(fid, '\n');

% Analysis section
fprintf(fid, '## Analysis of Results\n\n');
fprintf(fid, 'The stability of the parameters across the different runs is a key indicator of a robust calibration. Ideally, the recovered parameters should be nearly identical regardless of which single view is used, and these should match the joint (All) calibration.\n\n');
fprintf(fid, '### Observations:\n\n');
fprintf(fid, '1.  **Variability in Single-View Calibrations:**');
fprintf(fid, '    - Observe the variation in each parameter row across the `center`, `left`, and `right` columns. Significant differences suggest that each view provides a unique and incomplete constraint on the model.\n');
fprintf(fid, '    - For example, a large spread in the `LIR Theta` value indicates that the parameter is not well-constrained by any single viewpoint alone. This can happen if a parameters effect is most visible in a specific part of the projection field, which may not be fully covered by a single scan.\n\n');
fprintf(fid, '2.  **Comparison with Joint Calibration:**');
fprintf(fid, '    - Compare the `all` column to the single-view columns. The joint calibration result can be thought of as an')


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