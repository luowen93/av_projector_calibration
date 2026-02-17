% This example demonstrates the use of the functional refine_transform to
% calculate the transformation between the world coordinate system and the
% projector coordinate system.
clear; clc;

serial = '16552';
founddacs = ['data/' serial '/center_scannedFounddacs2.txt'];
fit_folder = ['data/' serial '/Fitting'];
foundmodel = ['data/' serial '/modelparameters'];

% Load data
tarscan = utils.rd_tarscan(founddacs);
dacs = tarscan.tar_dacs_arr(:,5:6); % Extract dacH and dacV
points = tarscan.tar_dacs_arr(:,2:4); % Extract X, Y

%% Load functional projector parameters
params = utils.parse_model(foundmodel);

% Print shape
fprintf('Projector Model Parameters:%s\n', mat2str(size(params)));

% % Set parameters for the refinement process
errorthres = 1e-4; % Convergence threshold for the error

% % Run the transform refinement process
fprintf('Running functional transform calculation...\n');
[R, t, e, m] = ...
    functional.register(dacs, points, params, errorthres, 500);

fprintf('Errors Vector no fit (e):\n');
disp(e);

fprintf('Errors no fit worst (e):\n');
disp(max(m));

fprintf('Applying inverse fitting to DACs...\n');
dacs_inverse = functional.inverse_fit(dacs, fit_folder);

[R_inv, t_inv, e, m] = ...
    functional.register(dacs_inverse, points, params, errorthres, 500);
fprintf('Errors (inverse_fit) (e):\n');
disp(e);

fprintf('Errors (inverse_fit) worst (e):\n');
disp(max(m));

% % Display the results
fprintf('Rotation Matrix (inverse fit):\n');
disp(R_inv);

fprintf('Translation Vector (inverse fit):\n');
disp(t_inv);
