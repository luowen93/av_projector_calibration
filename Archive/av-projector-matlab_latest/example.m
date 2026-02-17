
% Read points from space delimited text file
points = readmatrix('data/default_params/points.txt'); % AV Coordinate (inches)

% Example
params = readmatrix('data/default_params/lg2_nominal.txt');
params = params(:,2)'; % Pass in parameters as a 1x41 floating point vector
dacs = points2dacs(params,points)

params = readmatrix('data/modified_params/modelparams.txt');
params = params(:,2)'; % Pass in parameters as a 1x41 floating point vector
dacs = points2dacs(params,points)

% Calculate approximate speed
random_pts = [randi([-60,60],1000,2),-120*ones(1000,1)]; % 1000 points at 10 ft

tic
points2dacs(params,random_pts);
t = toc;
rate = round(1000/t);
fprintf('DAC calculation rate %d points per second\n', rate)

function dacs = points2dacs(params,points)
    proj = av.AvProjector.from_vector(params); % Initialize a projector instance from the parameters
    [dacs, flag] = proj.calc_dacs(points,1); % Calculate the dacs (output is floating), the second argument specifies iterations
    
    flag.value
    flag.desc
    dacs = round(dacs); % Round to the nearest integer
end
