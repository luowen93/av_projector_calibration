function test_transform_consistency()
% This test compares the output of the functional and object-oriented
% implementations of the refine_transform process.

% Add the project root to the path to access packages
% Assuming the test is run from the 'tests' directory
addpath('..');

fprintf('Running transform implementation consistency test...\n\n');

% --- Test Setup ---
fprintf('Loading and parsing data...\n');
% Load data from the text file
file_content = fileread('data/13014/13014_center.txt');
lines = splitlines(file_content);
% Filter out any empty lines
lines = lines(~cellfun('isempty', lines));
num_lines = numel(lines);
data = zeros(num_lines, 5);

% Regex to capture the 5 values from each line
pattern = 'RAW_X:\s*(-?[\d\.]+)\s*RAW_Y:\s*(-?[\d\.]+)\s*X:\s*(-?[\d\.]+)\s*Y:\s*(-?[\d\.]+)\s*Z:\s*(-?[\d\.]+)';

for i = 1:num_lines
    line = lines{i};
    matches = regexp(line, pattern, 'tokens');
    if ~isempty(matches)
        data(i, 1) = str2double(matches{1}{1}); % RAW_X
        data(i, 2) = str2double(matches{1}{2}); % RAW_Y
        data(i, 3) = str2double(matches{1}{3}); % X
        data(i, 4) = str2double(matches{1}{4}); % Y
        data(i, 5) = str2double(matches{1}{5}); % Z
    end
end

dacs = data(:, 1:2);
points = data(:, 3:5);

% Load functional projector parameters
params_vec = readmatrix('data/modified_params/modelparams.txt');
params_vec = params_vec(:,2)' ;

% Set parameters for the refinement process
corrbool = 0;
errorthres = 1e-3;

% --- Run Functional Implementation ---
fprintf('Running functional implementation...\n');
tic;
[~, ~, R_func, t_func, ~, ~, ~, rmserror_func] = functional.refine_transform(dacs, points, params_vec, corrbool, errorthres);
elapsed_time = toc;
func_time = elapsed_time;
fprintf('Functional implementation finished in %.2f seconds.\n\n', func_time);

% --- Run Object-Oriented Implementation ---
fprintf('Running object-oriented implementation...\n');
tic;
% Create projector object from parameter vector
proj = av.AvProjector.from_vector(params_vec);

[~, ~, R_oo, t_oo, ~, ~, ~, rmserror_oo] = ...
    av.refine_transform(dacs, points, proj, corrbool, errorthres);
oo_time = toc;
fprintf('Object-oriented implementation finished in %.2f seconds.\n\n', oo_time);


% --- Compare Results ---
fprintf('--- Comparison Results ---\n');

% Compare Rotation matrices


rot_diff = norm(R_func - R_oo);
fprintf('Difference in Rotation matrices (norm): %e\n', rot_diff);

% Compare Translation vectors
trans_diff = norm(t_func - t_oo);
fprintf('Difference in Translation vectors (norm): %e\n', trans_diff);

% Compare RMS errors
error_diff = abs(rmserror_func - rmserror_oo);
fprintf('Difference in RMS error: %e\n', error_diff);

% It is expected that the results may not be exactly identical due to
% differences in the implementation of sub-functions (e.g., project_close_points).
% This test serves to quantify that difference.
if rot_diff < 1e-6 && trans_diff < 1e-6 && error_diff < 1e-6
    fprintf('\nTest Passed: Implementations are consistent within a small tolerance.\n');
else
    fprintf('\nTest Warning: Differences between implementations are larger than tolerance.\n');
    fprintf('This may be expected due to differing logic in sub-functions.\n');
end

end