function [H_vec, V_vec] = estimHV(points_arr, galvo_separation)
% Estimation of H and V beam steering angles


% Inputs:   
     
%           points_arr - (n x 3) array of X, Y, Z points in the
%                        projector's coordinate frame.

%           galvo_separation - so far, in inches
         
% Outputs:   
     
%           H_vec - (n x 1) column vector of H angles in optical radians
%           V_vec - (n x 1) column vector of V angles in optical radians


% Author:   A. Savikovsky,  Oct-29-2024
% Revised:

%************************************************************************

numpoints = size(points_arr,1);

% preallocation:

H_vec = zeros(numpoints, 1);
V_vec = zeros(numpoints, 1);

for i = 1 : numpoints
      V_vec(i) = atan(-points_arr(i,2)/points_arr(i,3));
      H_vec(i) = atan(points_arr(i,1)*cos(V_vec(i))/(galvo_separation*cos(V_vec(i))-points_arr(i,3)));
end

end