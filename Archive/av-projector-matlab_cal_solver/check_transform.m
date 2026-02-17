% This example demonstrates the use of the functional refine_transform to
% calculate the transformation between the world coordinate system and the
% projector coordinate system.


clear; clc;
% Load data
tarscan = utils.rd_tarscan('data/16429/center/center_scannedFounddacs.txt');

points = tarscan.tar_dacs_arr(:,2:4); % Extract X, Y

%% Perform inverse fitting
% dacs = functional.inverse_fit(dacs, 'data/16429/Fitting');

%% Load functional projector parameters
params = utils.parse_model('data/16429/cal-1.4.2/16429-K=-0.424-ga.txt');

% Inverse the dac points
points = points + [0,0,-120]; % Approximate conversion to av_projector

dacs_model = functional.solve_projection(params,points,2);


% % Set parameters for the refinement process
errorthres = 1e-5; % Convergence threshold for the error

fprintf('Running functional transform refinement...\n');
tic;
[R, t, e] = ...
    functional.register(dacs_model, points, params, errorthres);
% Print shape of t
fprintf('Translation Vector (t) shape: %s\n', mat2str(size(t)));
elapsed_time = toc;

fprintf('Refinement process completed in %.2f seconds.\n\n', elapsed_time);

% % Display the results
fprintf('Rotation Matrix:\n');
disp(R);

fprintf('Translation Vector (t):\n');

disp(t);

fprintf('Errors Vector (e):\n');
disp(e);
