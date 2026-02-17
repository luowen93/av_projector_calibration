function outstruct = get_targets_fd_nofitting(targets_name)
% get_targets_fd_nofitting.m - reads a target scan file, parses it into an array,
%                              angles are outputted in dacs
%           

%   Inputs:    targets_name - a flie name of a targets' scan result by a 
%                             CalibrationUtility or similar.
%              Its format - the same as the founddacs format (n x 12). Example:
%              RAW_X: 27724  RAW_Y: 31904.5  X: 66.5212  Y: 59.9967  Z: -0.0179 TARGET: TGT_256
%

%   Output:   outstruct - a structure containing OKflag, an output array (n x 5) 
%                         tar_HV_arr, and a cell array (n x 1) label_string containing
%                         targets labels strings.
%                         tar_HV_arr format:
%                         X, Y, Z, angleH, angleV).
%                         X, Y, Z - nominal targets coordinates in the tool
%                         frame (inches).
%                         angleH, angleV - Beam steering angles in dacs 

%***********************************************************************

% Author:   A. Savikovsky,  Feb-12-2026
% Revised:

%#######################################################################

% Read the file data with the raw targets data:

tarscan_struct = rd_tarscan(targets_name);

if tarscan_struct.OKflag == 0 
   outstruct.OKflag = 0; % error 
   outstruct.error_str = tarscan_struct.error_str;
   return 
end

% column vectors:
Hsteer_dacs = tarscan_struct.tar_dacs_arr(:,5); % Galvo commands
Vsteer_dacs = tarscan_struct.tar_dacs_arr(:,6); % galvo Commands

xyz = tarscan_struct.tar_dacs_arr(:,2:4);

label_string_cell_arr = tarscan_struct.CC{1};

% Output array:

outstruct.xyz = xyz;
outstruct.Hsteer_dacs = Hsteer_dacs;
outstruct.Vsteer_dacs = Vsteer_dacs;
outstruct.label_string = label_string_cell_arr; % (n x 1) cell array

%***********************************************************************

outstruct.numtargets = tarscan_struct.numtargets;

outstruct.OKflag = 1;

end