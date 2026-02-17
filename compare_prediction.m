
% Example
params = readmatrix('data/default_params/lg2_nominal.txt');
params = params(:,2)'; % Second columns has vector
p = av.AvProjector.from_vector(params);

% p = av.AvProjector('data/default_params/lg2_nominal.txt');
points = readmatrix('data/default_params/points.txt'); % Convert to AV mm coordinates
dacs_python = readmatrix('data/default_params/points_dacs_default.txt'); % Reference answers
dacs_ml = p.calc_dacs(points,1); % Calculate the dac coordinates
dacs_ml = round(dacs_ml);
default_error = dacs_python - dacs_ml;
fprintf('DAC Error (python-matlab) output with default params\n')
disp(default_error)

p = av.AvProjector.from_params('data/modified_params/modelparams.txt'); % Convert to read an array of parameters
points = readmatrix('data/modified_params/points.txt'); % Convert to AV mm coordinates
dacs_python = readmatrix('data/modified_params/points_dacs_modified.txt'); % Reference answers
dacs_ml = p.calc_dacs(points,1);
dacs_ml = round(dacs_ml);

% writematrix(dacs_ml,'points_dacs_ml.txt','Delimiter','space')
parameter_error = dacs_python - dacs_ml;
fprintf('DAC Error (python-matlab) output with custom params\n')
disp(parameter_error)

points_ei_rep =repmat(points_ei,100,1);

tic 
dacs_ml = p.calc_dacs(points_ei_rep,1);
t = toc;

fprintf('DACs calculated per second: %d\n', length(points_ei_rep)/t);