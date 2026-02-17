% Read points from space delimited text file
points = readmatrix('data/default_params/points.txt'); % AV Coordinate (inches)

% Example DAC calculation
params_default = readmatrix('data/default_params/lg2_nominal.txt');
params_default = params_default(:,2)'; % Pass in parameters as a 1x41 floating point vector
dacs_default = points2dacs(params_default, points);
disp('DACs (default parameters):');
disp(dacs_default);

params_modified = readmatrix('data/modified_params/modelparams.txt');
params_modified = params_modified(:,2)'; % Pass in parameters as a 1x41 floating point vector
dacs_modified = points2dacs(params_modified, points);
disp('DACs (modified parameters):');
disp(dacs_modified);

% Example Radians calculation
radians_default = points2angles(params_default, points, true);
disp('Radians (default parameters):');
disp(radians_default);

radians_modified = points2angles(params_modified, points, true);
disp('Radians (modified parameters):');
disp(radians_modified);

% Calculate approximate speed for DACs
random_pts = [randi([-60,60],1000,2),-120*ones(1000,1)]; % 1000 points at 10 ft

tic
points2dacs(params_modified, random_pts); % Using modified params for consistency with original example
t_dacs = toc;
rate_dacs = round(1000/t_dacs);
fprintf('DAC calculation rate: %d points per second\n', rate_dacs);

% Calculate approximate speed for Radians
tic
points2angles(params_modified, random_pts, true);
t_radians = toc;
rate_radians = round(1000/t_radians);
fprintf('Radians calculation rate: %d points per second\n', rate_radians);


% Helper function for DAC calculation
function dacs = points2dacs(params,points)
[dacs, flag] = functional.solve_projection(params, points, 2, false); % Calculate the dacs (output is floating), the second argument specifies iterations

if flag.value ~= 0
    warning('DAC calculation failed: %s', flag.desc);
end
dacs = round(dacs); % Round to the nearest integer
end

% New helper function for Angle calculation
function angles = points2angles(params, points, output_in_radians)
[angles, flag] = functional.solve_projection(params, points, 2, output_in_radians); % Calculate angles

if flag.value ~= 0
    warning('Angle calculation failed: %s', flag.desc);
end
% Angles are already in the desired format (radians or dacs depending on output_in_radians)
end
