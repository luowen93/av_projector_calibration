clear all

% Call a simple function
theta = deg2rad(45);
phi = deg2rad(45);

p = projector()

% fprintf("done\n")
% 
% xi = [10,10,-120];
% xi_ei = p.ags2ei(xi);
% p.calc_dacs(xi_ei, 1)

% Run Arkady's estimation
% Performed the inverse here


mainFile = 'compare_predictions.m';
requiredFiles = matlab.codetools.requiredFilesAndProducts(mainFile);
disp(requiredFiles);




