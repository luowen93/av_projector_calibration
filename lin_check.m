function return_struct = lin_check(case_name, cal_type)
% lin_check.m - Linearization Check, one process. Plotting discrepancies

% cal_type is the string that defines the unknown variables to be solved
%          by the calibration solver:  

%                            cal_type = 'arkslope' - 7 variables: 
%                                       LaserInputRayThetaRadians (epsilon)
%                                       LaserInputRayPhiRadians   (gamma)
%                                       LaserInputRayYMM          (fy)
%                                       LaserInputRayZMM          (fz)
%                                       XGalvoAxisPhiRadians      (rho)
%                                       XGalvoRadiansPerCount     (slopeX)
%                                       YGalvoRadiansPerCount     (slopeY)



%                            cal_type = 'arkdirslope' - 5 variables: 
%                                       LaserInputRayThetaRadians (epsilon)
%                                       LaserInputRayPhiRadians   (gamma)
%                                       XGalvoAxisPhiRadians      (rho)
%                                       XGalvoRadiansPerCount     (slopeX)
%                                       YGalvoRadiansPerCount     (slopeY)


% Inputs:  targets data    - can be in different formats:
%                            1) dac short format targets.txt:
%                               (Label, X, Y, Z, dacH, dacV).
%                            2) angle short format targets_rad.txt:
%                               (Label, X, Y, Z, angH, angV).
%                            3) "founddacs" AG format format fd_targets.txt.

%  init_modelparameters.txt - inputted modelparameters file, format (1 x 41).
%                             It includes nominal values for constants and 
%                             and variables parameters.

%  emul_modelparameters.txt - inputted modelparameters file, format (1 x 41)
%                             used in the Projector Emulator. It will be
%                             compared with the set of solved variable
%                             parameters.  Ideally, they have to
%                             be exactly the same.
                         
%       transform_init.txt  - inputted AG-transform (3 x 4) matrix used to
%                             compare with the transform solved during
%                             registration process.  Ideally, they have to
%                             be exactly the same.

%  initial galvo 
%  non-linearity
%  lookup tables            - in a form of 4 fitting files:
%                             meshgrid_x, meshgrid_y, lookup_x, lookup_y
%                             in the local foder "Lin_init_Fitting".
%                             (usually, the initial lookup tables are set
%                             to zeros).

%  emul galvo 
%  non-linearity
%  lookup tables            - in a form of 4 fitting files:
%                             meshgrid_x, meshgrid_y, lookup_x, lookup_y
%                             in the subfolder "Emul_Fitting" .
%                             It is used to  compare with the new linearity
%                             lookup tables obtained as the result of this
%                             program.


%  Outputs:               - copy of the input files.

%                         - a new linearity fitting folder with iteratively
%                           corrected lookup tables "Result_Lin_Fitting.

%                         - the plots of final 1D non-linearity corrections 
%                           for the X and Y galvos (in mechanical degrees).

%                         - the plots of difference between the new
%                           linearity correction and the one used by the
%                           emulator (Emul_fitting).

%                         - a transform file solved at final calibration:
%                           transform_solved.txt.

%                         - a new modelparameters file containing the constant 
%                           nominal parameters and the 5
%                           variable parameters solved at final
%                           calibration.

%                         - angular residuals and linear discrepancies data
%                           and plots resulted from the final calibration.

%                         - report file

%                         Units are inches.

%*************************************************************************

% Modular Structure:


%************************************************************************

% Author:  A.Savikovsky, Jan-27-2026

% Revised:

%#########################################################################

% WORKING DIRECTORY: C:\Local Math\MATLAB-VM-Local\ProjectionSimulation_Dec_25

%#########################################################################

close all

%#########################################################################
% Algorithm Switches (hard coded):

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
% Targets data format:

% targets_format = 0 - short format (n x 6), angular data in dacs
% targets_format = 1 - short format (n x 6), angular data in optical radians
% targets_format = 2 - "founddacs" format.

targets_format = 2;

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
% Using Initial Transform for comparison:

transform_comparison_enable = 1;

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% Number of solved variable parameters:

switch lower(cal_type)
    case 'arkslope'
        var_count = 7;
    case 'arkdirslope'
        var_count = 5;
    otherwise
        return_struct.OKflag = 0; % error
        return_struct.error_str = ['Unknown calibration type: ' cal_type];
        fprintf('\n');
        fprintf('DATA ERROR: %s\n\n', return_struct. error_str);
    return
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% HERE ARE THE FILENAMES: ***********************************************

% NOTE: Relatively to the Working Directory C:\Local Math\MATLAB-VM-Local\ProjectionSimulation_Dec_25

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
% inputs...

input_transform_name      = 'Sim_Data\Lin_Check_Input\transform_init.txt';
init_modelparams_name     = 'Sim_Data\Lin_Check_Input\init_modelparameters.txt';
emul_modelparams_name     = 'Sim_Data\Lin_Check_Input\emul_modelparameters.txt';
targets_name              = 'Sim_Data\Lin_Check_Input\targets.txt';
% rad_targets_name          = 'Sim_Data\Lin_Check_Input\targets_rad.txt';
fd_targets_name           = 'Sim_Data\Lin_Check_Input\fd_targets.txt'; 
targets_nominals_name     = 'Sim_Data\Lin_Check_Input\F-G PLATE_CAL_FL_AL.txt'; 

init_fitfolder_name       = 'Sim_Data\Lin_Check_Input\Lin_init_Fitting';
emul_fitfolder_name       = 'Sim_Data\Lin_Check_Input\Emul_Fitting';

input_note_name        = 'Sim_Data\CalibrationCheck_Input\emulator_note.txt';

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% init fitting file names:

mesgrid_x_name = strcat(init_fitfolder_name, '\', 'meshgrid_x.txt');
mesgrid_y_name = strcat(init_fitfolder_name, '\', 'meshgrid_y.txt');
lookup_x_init_name  = strcat(init_fitfolder_name, '\', 'lookup_x.txt');
lookup_y_init_name  = strcat(init_fitfolder_name, '\', 'lookup_y.txt');

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% emul fitting file names:

lookup_x_emul_name  = strcat(emul_fitfolder_name, '\', 'lookup_x.txt');
lookup_y_emul_name  = strcat(emul_fitfolder_name, '\', 'lookup_y.txt');

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% outputs:

solved_transform_name           = 'Sim_Data\Lin_Check_Output\transform_solved.txt';
solved_modelparameters_name     = 'Sim_Data\Lin_Check_Output\modelparameters_solved.txt';
solved_fitfolder_name           = 'Sim_Data\Lin_Check_Output\Solved_Fitting';

discrepancy_data_name = 'Sim_Data\Lin_Check_Output\discrepancy_data.txt';

discrepancy_map_name = 'Sim_Data\Lin_Check_Output\Discrepancy_map.tif';
H_plot_name = 'Sim_Data\Lin_Check_Output\H_mec_residuals_scatter.tif';
V_plot_name = 'Sim_Data\Lin_Check_Output\V_mec_residuals_scatter.tif';

H_fit_plot_name = 'Sim_Data\Lin_Check_Output\H_non_lin_fit.tif';
V_fit_plot_name = 'Sim_Data\Lin_Check_Output\V_non_lin_fit.tif.tif';

H_fit_diff_plot_name = 'Sim_Data\Lin_Check_Output\H_fit_diff.tif';
V_fit_diff_plot_name = 'Sim_Data\Lin_Check_Output\V_fit_diff.tif.tif';

report_file_name     = 'Sim_Data\Lin_Check_Output\LinearizationCheck_report.txt';


%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% output fitting file names:


out_mesgrid_x_name = strcat(solved_fitfolder_name, '\', 'meshgrid_x.txt');
out_mesgrid_y_name = strcat(solved_fitfolder_name, '\', 'meshgrid_y.txt');
out_lookup_x_name  = strcat(solved_fitfolder_name, '\', 'lookup_x.txt');
out_lookup_y_name  = strcat(solved_fitfolder_name, '\', 'lookup_y.txt');

%**************************************************************
% Output folders names:

Lin_Check_output_name = 'Sim_Data\Lin_Check_Output';
Lin_Check_output_shortname = 'Lin_Check_Output';

Lin_Check_input_name = 'Sim_Data\Lin_Check_Input';
Lin_Check_input_shortname = 'Lin_Check_Input';

if var_count == 7
   output_results_name = strcat('Proj_Sim_Result\Lin_Check_Out7_', case_name);
else % assume 'arkdirslope'
   output_results_name = strcat('Proj_Sim_Result\Lin_Check_Out5_', case_name);
end

%&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&

% Output forder preparation

% Clear the Output folder from the previous files:

warning off
delete([solved_fitfolder_name '\*.*']);
delete([Lin_Check_output_name '\*.*']);
warning on 

%*************************************************************************

% Date and time:

time_str = datestr(clock); %#ok<CLOCK,DATST>

%*************************************************************************

% Constants and controls:

% Projector Type (used to set galvo separation "e" for the ideal model in
% discrepancy computation.

% proj_type_flag = 1; % Long Throw
 proj_type_flag = 0; % Short Throw

if proj_type_flag == 0 % Short Throw
    e = 0.38; % inches
    projector_type = 'Short Throw';
else % proj_type_flag = 1, Long Throw
    e = 0.72; % inches
    projector_type = 'Long Throw';
end

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

% Replace targets xyz with their nominals in the wall coordinate system:

% use_nominals_flag = 0;

use_nominals_flag = 1;

%@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

% Number of Linearization Cycles:
num_cycles = 15;

process_number = 1;

%@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

% Plotting parameters:

headingXY = [case_name ' .  X-Y Discrepancies'];

headingH = [case_name ' .  H Mech. Angular Residuals'];
headingV = [case_name ' .  V Mech. Angular Residuals'];

headingH_fit = [case_name ' .  H Mech. Non-Linearity Fit'];
headingV_fit = [case_name ' .  V Mech. Non-Linearity Fit'];

headingH_fit_diff = [case_name ' .  H Mech. Non-Linearity Fit Diff.'];
headingV_fit_diff = [case_name ' .  V Mech. Non-Linearity Fit Diff.'];


grid_quiver_flag = 2;

hor_min = -70;
hor_max = 70;
ver_min = -70;
ver_max = 70;

% Field Limit Array defined here:
 
field_limit_arr = [hor_min hor_max;
                    ver_min ver_max];

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

cell_pitch = 6; % inches

arrowsize = 0.01; % inches

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

guardband = cell_pitch/4;

% Variable "Style" for the Plotting functions:

%                   Style = 0:  Grid Plot
%                   Style = 1:  Quiver Plot
%                   Style = 2:  Grid+Quiver, Colors pre-defined 

if grid_quiver_flag == 0
    Style = 1; 
else 
    Style = 2;
end

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

plot_vert_mag_scatter = 1; % for angular residuals plots
plot_vert_mag_non_lin = 0.5; % for non-linearity fit plots
plot_vert_mag_diff = 0.5; % for angular residuals plots

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

% plot_vert_scale = 1/plot_vert_mag; % for H and V angular residuals
% ylimit = 0.01*plot_vert_scale; 

ylimit_scatter = 0.01/plot_vert_mag_scatter; 
ylimit_non_lin = 0.01/plot_vert_mag_non_lin; 
ylimit_diff = 0.01/plot_vert_mag_diff; 

%************************************************************************

% Read the saved emulator note:

try
  input_note_strings = readlines(input_note_name);
catch ME
  return_struct.OKflag = 0; % error
  return_struct.error_str = ME.message;
  fprintf('\n');
  fprintf('FILE ERROR: %s\n\n', return_struct. error_str);
  return
end

emil_note_str = char(input_note_strings(1));

% Initial info lines:

fprintf('********************************************\n');
disp('LINEARIZATION CHECK');
fprintf('********************************************\n\n');

fprintf('CASE NAME = %s\n\n', case_name);
fprintf('Number of soved unknown parameters: %d\n\n', var_count);
fprintf('Processed on: %s\n\n', time_str);
if targets_format == 0
  fprintf('Input targets angles are in dac units\n\n');
elseif  targets_format == 1
  fprintf('Input targets angles in optical radians - not supported yet!\n\n'); 
else
  fprintf('fd targets format is foundacs\n');  
  if use_nominals_flag == 0
     fprintf('Targets Nominals are taken from the Input Targets File. External Nominals are not used\n\n');
  else
    fprintf('Extenal Targets Nominals are used:\n\n');
  end
end

fprintf('Projector Type used in the Ideal Model for discrepancy calculation - %s\n\n', projector_type);

fprintf('***************************************************************\n\n');

fprintf('Emulator Note String: %s\n\n', emil_note_str );
% Type a note as needed:
rsp = input('Enter your Linearization Check Note string: ', 's');
if isempty(rsp)
    note_str = 'none';
else
     note_str = rsp;
end
fprintf('*********\n');
fprintf('NOTE: %s\n', note_str);
fprintf('*********\n');

%%%%%%%%%%%%%%%%%%%%%%%%%%%     REPORT FILE:  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

fid0 = fopen(report_file_name, 'wt');
if fid0 == -1
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open file for writing: ' report_file_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   return 
end

% Initial info lines into the report file:

fprintf(fid0, ['This File: ' strrep(report_file_name, '\', '\\') '\n\n']);
fprintf(fid0, '####################################################################\n\n');
fprintf(fid0, 'LINEARIZATION CHECK\n\n');
fprintf(fid0, '********************************************\n\n');
fprintf(fid0, 'CASE NAME = %s\n\n', case_name);
fprintf(fid0, 'Number of soved unknown parameters: %d\n\n', var_count);
fprintf(fid0, 'Processed on: %s\n\n', time_str);
if targets_format == 0
  fprintf(fid0, 'Input targets angles are in dac units\n\n');
elseif  targets_format == 1
  fprintf(fid0, 'Input targets angles in optical radians - not supported yet!\n\n'); 
else
  fprintf(fid0, 'fd targets format is founddacs\n');  
  if use_nominals_flag == 0
     fprintf(fid0, 'Targets Nominals are taken from the Input Targets File. External Nominals are not used\n\n');
  else
    fprintf(fid0, 'Extenal Targets Nominals are used:\n\n');
  end
end

fprintf(fid0, 'Projector Type used in the Ideal Model for discrepancy calculation - %s\n\n', projector_type);

fprintf(fid0, '*********\n');
fprintf(fid0, 'Emulator Note String: %s\n\n', emil_note_str);
fprintf(fid0, 'Entered Linearization Check Note: %s\n\n', note_str);

fprintf(fid0, '***************************************************************\n\n');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Reading Files:

%*************************************************************************

% 1) Read the initial nominal model parameters (intrinsics)
%    file init_modelparameters.txt:

%*************************************************************************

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

% Default parameters (example for a Long Throw projector):

% Initially:
% params = zeros(1, 41);
% 
% % inputRay: direction [theta=0, phi=pi/2] pointing along +Z, origin at [0,0,0]
% params(1) = 0;        % theta - to be solved as Unknown #1 in the ark list
% params(2) = pi/2;     % phi   - to be solved as Unknown #2 in the ark list

% Laser Input Ray displacement:
% params(3) = 0; X displacenent
% params(4) = 0; Y displacenent  - to be solved as Unknown #3 in the ark list
% params(5) = 0; X displacenent  - to be solved as Unknown #4 in the ark list

% 
% % xGalvo: axis direction [theta=0, phi=pi], point on axis
% params(6) = 0;
% params(7) = pi                 - to be solved as Unknown #5 in the ark list

% X-galvo Axis Point
% params(8:10) = [1.1938/sqrt(2), -1.1938/sqrt(2), 0];

% X-galvo radians per count:
% params(26) = -0.000007989727097;  % k (rad/count)
 
% % yGalvo: axis direction [theta=0, phi=pi/2]
% params(11) = 0;
% params(12) = pi/2;

% Y-galvo Axis Point
% params(13:15) = [0, 15.500756, -0.710099];

% Y-galvo radians per count:
% params(27) = -0.000007989727097;  % k (rad/count)
% 
% xMirror: normal direction
% params(16) = 3/4*pi; (theta)
% params(17) = pi/2;   (phi)

% X-mirror,  point on mirror
% params(18:20) = [0, 0, 0];
% 
% % yMirror: normal direction, point on mirror
% params(21) = 3/2*pi; (theta)
% params(22) = 0.9338 rad ( 53.5 deg) (phi)

% Y-mirror,  point on mirror
% params(23:25) = [0, 14.5411115, 0];
% 
% % Cubic correction terms (zero by default)
% params(36:41) = 0;

%*************************************************************************

try
  init_params = readmatrix(init_modelparams_name);
catch ME
  return_struct.OKflag = 0; % error
  return_struct.error_str = ME.message;
  fprintf('\n');
  fprintf('FILE ERROR: %s\n\n', return_struct. error_str);
  fprintf(fid0, '\n');
  fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct. error_str);
  fclose(fid0);
  return
end

init_modelparams_vec = init_params(1 : 41, 2)'; % Parameters as a 1x41 floating point raw vector

%************************************************************************

% 2) Inputting emul_modelparameters (for comparison)


   try
     emul_params = readmatrix(emul_modelparams_name);
   catch ME
     return_struct.OKflag = 0; % error
     return_struct.error_str = ME.message;
     fprintf('\n');
     fprintf('FILE ERROR: %s\n\n', return_struct. error_str);
     fprintf(fid0, '\n');
     fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct. error_str);
     fclose(fid0);
     return
   end

   emul_modelparams_vec = emul_params(1 : 41, 2)'; % Parameters as a 1x41 floating point raw vector


% 3) Inputting Initial Transformation (for comparison)

if transform_comparison_enable == 1

   transform_struct = rd_transform(input_transform_name); 

   if transform_struct.OKflag == 0 % fatal error
       return_struct.OKflag = 0; % error
       return_struct.error_str = ['Failed to open the file: ' input_transform_name ];
       fprintf('\n');
       fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
       fprintf(fid0, '\n');
       fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
       msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
       fclose(fid0);
       return 
   end

   rot_matrix_init = transform_struct.array(1:3, 1:3); % (3x3) matrix M
   offset_vector_init = transform_struct.array(4, 1:3); % raw vector TX, TY, TZ

end

%************************************************************************
% 3) Inputting the targets data, angles in dacs, no fitting yet:

if targets_format == 0
   tar_struct = get_targets_shortformat(targets_name, 0, init_fitfolder_name, 0);
elseif targets_format == 1 % - not supported yet!
   return_struct.OKflag = 0; % error 
   return_struct.error_str = 'targets format with angles in radians is not supported yet';
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'DATA ERROR: %s\n\n', return_struct.error_str);
   fclose(fid0);
   return 

    % tar_struct = get_targets_shortformat(rad_targets_name, 1, init_fitfolder_name, 0);

else % assume targets_format = 2
    tar_struct = get_targets_fd_nofitting(fd_targets_name);
end

if tar_struct.OKflag == 0 
   return_struct.OKflag = 0; % error 
   return_struct.error_str = tar_struct.error_str;
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'DATA ERROR: %s\n\n', return_struct.error_str);
   fclose(fid0);
   return 
end

numtargets = tar_struct.numtargets;

if use_nominals_flag == 0 % do not use external targets nominals
   target_array(:,1:3) = tar_struct.xyz;
else % replace targets xyz with the AL_FL ones:
    tar_rep_struct = rd_targs(targets_nominals_name);

    if tar_rep_struct.OKflag == 0 
       return_struct.OKflag = 0; % error 
       return_struct.error_str = tar_rep_struct.error_str;
       return_struct.erhandle = tar_rep_struct.erhandle;
       fprintf('\n');
       fprintf('FILE ERROR: %s\n\n',return_struct.error_str);
       fprintf(fid0, '\n');
       fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
       return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
       fclose(fid0);
       return 
    end

    if tar_rep_struct.numtargets ~= numtargets
       return_struct.OKflag = 0; % error
       return_struct.error_str = 'Error: Number of targets is different between the nominal wall data and the scanned data';
       fprintf('\n');
       fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
       fprintf(fid0, '\n');
       fprintf(fid0, 'DATA ERROR: %s\n\n', return_struct.error_str);
       return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
       fclose(fid0);
       return 
    end

    target_array(:,1:3) = tar_rep_struct.targets_arr;
end

% For linearization process, angles are needed to be in dacs 

target_array(:,4)   = tar_struct.Hsteer_dacs;
target_array(:,5)   = tar_struct.Vsteer_dacs;

label_string_cell_arr = tar_struct.label_string;

%########################################################################

% Read the two-dimensional initial fitting lookup files

% reading fitting files:

meshgrid_x_struct = rd_dlm_a(mesgrid_x_name); 

if meshgrid_x_struct.OKflag == 0 % fatal error
    return_struct.OKflag = 0; % error
    return_struct.error_str = ['Failed to open the file: ' mesgrid_x_name ];
    fprintf('\n');
    fprintf('FILE ERROR: %s\n\n', return_struct. error_str);
    return_struct.erhandle = msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
    return 
end

meshgrid_x = meshgrid_x_struct.arr; % square array
msx1 = size(meshgrid_x,1);
msx2 = size(meshgrid_x,2);

if msx1 ~= msx2
   return_struct.OKflag = 0; % error
   return_struct.error_str = 'Error: meshgrid_x array is not square';
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
   return 
end 

%*************************************************************************

meshgrid_y_struct = rd_dlm_a(mesgrid_y_name); 

if meshgrid_y_struct.OKflag == 0 % fatal error
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open the file: ' mesgrid_y_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   return 
end

meshgrid_y = meshgrid_y_struct.arr; % square array 
msy1 = size(meshgrid_y,1);
msy2 = size(meshgrid_y,2);

if msy1 ~= msy2
   return_struct.OKflag = 0; % error
   return_struct.error_str = 'Error: meshgrid_y array is not square';
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
   return 
end 

%*************************************************************************
%*************************************************************************

vector_x = meshgrid_x(1, :);
vector_y = meshgrid_y(:, 1); %#ok<NASGU>

vector_x_mechdeg = vector_x*15/32767;

%*************************************************************************
%*************************************************************************

lookup_x_init_struct = rd_dlm_a(lookup_x_init_name); 

if lookup_x_init_struct.OKflag == 0 % fatal error
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open the file: ' lookup_x_init_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.outstruct.error_str, 'File Error', 'error', 'modal');
   return 
end

lookup_x_init = lookup_x_init_struct.arr; % square array, actually it is Delta H
lkx1 = size(lookup_x_init, 1);
lkx2 = size(lookup_x_init, 2);

if lkx1 ~= lkx2
   return_struct.OKflag = 0; % error
   return_struct.error_str = 'Error: lookup_x_init array is not square';
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
   return 
end 

%*************************************************************************

lookup_y_init_struct = rd_dlm_a(lookup_y_init_name); 

if lookup_y_init_struct.OKflag == 0 % fatal error
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open the file: ' lookup_y_init_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   return 
end

lookup_y_init = lookup_y_init_struct.arr; % square array, actually it is Delta V
lky1 = size(lookup_y_init, 1); 
lky2 = size(lookup_y_init, 2);

if lky1 ~= lky2
   return_struct.OKflag = 0; % error
   return_struct.error_str = 'Error: lookup_y_init array is not square';
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
   return 
end 

%*************************************************************************

if ~isequal(size(meshgrid_x), size(meshgrid_y), size(lookup_x_init), size(lookup_y_init))
    
   return_struct.OKflag = 0; % error
   return_struct.error_str = 'Error: lookup arrays do not have the same dimensions';
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
   return 
end

%########################################################################

% Read the Emul fitting lookup files (for further comparison)

% Assuming meshgrids are the same with the init ones

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

lookup_x_emul_struct = rd_dlm_a(lookup_x_emul_name); 

   if lookup_x_emul_struct.OKflag == 0 % fatal error
      return_struct.OKflag = 0; % error
      return_struct.error_str = ['Failed to open the file: ' lookup_x_emul_name ];
      % fprintf('\n');
      % fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
      return_struct.erhandle = msgbox(return_struct.outstruct.error_str, 'File Error', 'error', 'modal');
      return 
   end

   lookup_x_emul = lookup_x_emul_struct.arr; % square array, actually it is Delta H
   lkx1e = size(lookup_x_emul, 1);
   lkx2e = size(lookup_x_emul, 2);

   if lkx1e ~= lkx2e
      return_struct.OKflag = 0; % error
      return_struct.error_str = 'Error: lookup_x_emul array is not square';
      fprintf('\n');
      fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
      return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
      return 
   end 

   %*************************************************************************

   lookup_y_emul_struct = rd_dlm_a(lookup_y_emul_name); 

   if lookup_y_emul_struct.OKflag == 0 % fatal error
      return_struct.OKflag = 0; % error
      return_struct.error_str = ['Failed to open the file: ' lookup_y_emul_name ];
      fprintf('\n');
      fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
      return_struct.erhandle = msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
      return 
   end

   lookup_y_emul = lookup_y_emul_struct.arr; % square array, actually it is Delta V
   lky1e = size(lookup_y_emul, 1); 
   lky2e = size(lookup_y_emul, 2);

   if lky1e ~= lky2e
      return_struct.OKflag = 0; % error
      return_struct.error_str = 'Error: lookup_y_emul array is not square';
      fprintf('\n');
      fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
      return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
      return 
   end 

   %*************************************************************************

   if ~isequal(size(meshgrid_x), size(meshgrid_y), size(lookup_x_emul), size(lookup_y_emul))
    
      return_struct.OKflag = 0; % error
      return_struct.error_str = 'Error: lookup arrays do not have the same dimensions';
      fprintf('\n');
      fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
      return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
      return 
   end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%#########################################################################

% Iterative Linearization

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%#########################################################################

lin_struct = iter_lin(process_number, var_count, num_cycles, target_array, meshgrid_x, meshgrid_y, ...
                      lookup_x_init, lookup_y_init, init_modelparams_vec);

%*************************************************************************

if lin_struct.OKflag == 0 
   return_struct.OKflag = 0; % error 
   return_struct.error_str = lin_struct.error_str;
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'DATA ERROR: %s\n\n', return_struct.error_str);
   fclose(fid0);
   return 
end

% results:

Hcomp = lin_struct.Hcomp;
Vcomp = lin_struct.Vcomp;
Hmeas = lin_struct.Hmeas;
Vmeas = lin_struct.Vmeas;

xyz_t = lin_struct.xyz_t;
xyz_p = lin_struct.xyz_p;

T = lin_struct.final_transform;
rot_matrix = lin_struct.rot_matrix;
offset_vector = lin_struct.offset_vector;

params_final = lin_struct.final_modelparams_vec;

%*************************************************************************

% Saving meshgrids and obtained lookup tables in the folder :

% 1) meshgrid_x:

fid1 = fopen(out_mesgrid_x_name, 'wt'); %#ok<MCABF>
if fid1 == -1
   return_struct.OKflag = 0;  % fatal error
   return_struct.error = ['Failed to open file for writing: ' out_mesgrid_x_name ];
   errorstr = ['Failed to open file for writing: ' out_mesgrid_x_name '. Program will exit now.'];
   return_struct.erhandle = msgbox(errorstr, 'File Error', 'error', 'modal');
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error);
   fclose(fid0);
   return 
else
   for i = 1:length(vector_x)
       for j = 1 : length(vector_x)
         fprintf(fid1, ' %.2f', meshgrid_x(i,j));
       end
         fprintf(fid1, '\n');
    end
   fclose(fid1);
end

% 2) meshgrid_y:

fid2 = fopen(out_mesgrid_y_name, 'wt'); %#ok<MCABF>
if fid2 == -1
   return_struct.OKflag = 0;  % fatal error
   return_struct.error = ['Failed to open file for writing: ' out_mesgrid_y_name ];
   errorstr = ['Failed to open file for writing: ' out_mesgrid_y_name '. Program will exit now.'];
   return_struct.erhandle = msgbox(errorstr, 'File Error', 'error', 'modal');
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error);
   fclose(fid0);
   return 
else
   for i = 1:length(vector_x)
       for j = 1 : length(vector_x)
         fprintf(fid2, ' %.2f', meshgrid_y(i,j));
       end
         fprintf(fid2, '\n');
    end
   fclose(fid2);
end

% 3) lookup_x:

fid3 = fopen(out_lookup_x_name, 'wt'); %#ok<MCABF>
if fid3 == -1
   return_struct.OKflag = 0;  % fatal error
   return_struct.error = ['Failed to open file for writing: ' out_lookup_x_name ];
   errorstr = ['Failed to open file for writing: ' out_lookup_x_name '. Program will exit now.'];
   return_struct.erhandle = msgbox(errorstr, 'File Error', 'error', 'modal');
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error);
   fclose(fid0);
   return 
else
   for i = 1:length(vector_x)
       for j = 1 : length(vector_x)
         fprintf(fid3, ' %.2f', lin_struct.lookup_x(i,j));
       end
         fprintf(fid3, '\n');
    end
   fclose(fid3);
end

% 4) lookup_y:

fid4 = fopen(out_lookup_y_name, 'wt'); %#ok<MCABF>
if fid4 == -1
   return_struct.OKflag = 0;  % fatal error
   return_struct.error = ['Failed to open file for writing: ' out_lookup_y_name ];
   errorstr = ['Failed to open file for writing: ' out_lookup_y_name '. Program will exit now.'];
   return_struct.erhandle = msgbox(errorstr, 'File Error', 'error', 'modal');
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error);
   fclose(fid0);
   return 
else
   for i = 1:length(vector_x)
       for j = 1 : length(vector_x)
         fprintf(fid4, ' %.2f', lin_struct.lookup_y(i,j));
       end
         fprintf(fid4, '\n');
    end
   fclose(fid4);
end

%#########################################################################

% Presenting results of the last iterative lin calibration

%#########################################################################

% Variable parameters names:

short_param_names = {
    'LIR Theta', 'LIR Phi', 'LIR X', 'LIR Y', 'LIR Z', ...
    'XGalvo Theta', 'XGalvo Phi', 'XGalvo X', 'XGalvo Y', 'XGalvo Z', ...
    'YGalvo Theta', 'YGalvo Phi', 'YGalvo X', 'YGalvo Y', 'YGalvo Z', ...
    'XMirror Theta', 'XMirror Phi', 'XMirror X', 'XMirror Y', 'XMirror Z', ...
    'YMirror Theta', 'YMirror Phi', 'YMirror X', 'YMirror Y', 'YMirror Z', ...
    'XGalvo K', 'YGalvo K', 'Param 28', 'Param 29', 'Param 30', ...
    'Param 31', 'Param 32', 'Param 33', 'Param 34', 'Param 35', ...
    'X Cubic 1', 'X Cubic 2', 'X Cubic 3', 'Y Cubic 1', 'Y Cubic 2', 'Y Cubic 3'
    };

param_names{1}  = 'LaserInputRayThetaRadians';
param_names{2}  = 'LaserInputRayPhiRadians';
param_names{3}  = 'LaserInputRayXMM';
param_names{4}  = 'LaserInputRayYMM';
param_names{5}  = 'LaserInputRayZMM';
param_names{6}  = 'XGalvoAxisThetaRadians';
param_names{7}  = 'XGalvoAxisPhiRadians';
param_names{8}  = 'XGalvoAxisPointX';
param_names{9}  = 'XGalvoAxisPointY';
param_names{10} = 'XGalvoAxisPointZ';
param_names{11} = 'YGalvoAxisThetaRadians';
param_names{12} = 'YGalvoAxisPhiRadians';
param_names{13} = 'YGalvoAxisPointX';
param_names{14} = 'YGalvoAxisPointZ';
param_names{15} = 'XMirrorNormalThetaRadians';
param_names{16} = 'XMirrorNormalPhiRadians';
param_names{17} = 'XMirrorNormalPointX';
param_names{18} = 'XMirrorNormalPointY';
param_names{19} = 'XMirrorNormalPointZ';
param_names{20} = 'YMirrorNormalThetaRadians';
param_names{21} = 'YMirrorNormalPhiRadians';
param_names{22} = 'YMirrorNormalPhiRadians';
param_names{23} = 'YMirrorNormalPointX';
param_names{24} = 'YMirrorNormalPointY';
param_names{25} = 'YMirrorNormalPointZ';
param_names{26} = 'XGalvoRadiansPerCount';
param_names{27} = 'YGalvoRadiansPerCount';
param_names{28} = 'WindowIndexOfRefraction';
param_names{29} = 'WindowThicknessInches';
param_names{30} = 'WindowFace1NormalPointZInches';
param_names{31} = 'WindowNormalThetaRadians';
param_names{32} = 'WindowNormalPhiRadians';
param_names{33} = 'WindowNormalPointX';
param_names{34} = 'WindowNormalPointY';
param_names{35} = 'WindowNormalPointZ';
param_names{36} = 'XCubicFitP1';
param_names{37} = 'XCubicFitP2';
param_names{38} = 'XCubicFitP3';
param_names{39} = 'YCubicFitP1';
param_names{40} = 'YCubicFitP2';
param_names{41} = 'YCubicFitP3';

%***********************************************************************

% % Display the results

fprintf('\n');
fprintf('Calculated Transformation:\n');
fprintf('%-+15.10f %-+15.10f %-+15.10f\n', T(1,1:3));
fprintf('%-+15.10f %-+15.10f %-+15.10f\n', T(2,1:3));
fprintf('%-+15.10f %-+15.10f %-+15.10f\n', T(3,1:3));
fprintf('%-+15.10f %-+15.10f %-+15.10f\n\n', T(4,1:3)); % raw vector TX, TY, TZ


fprintf(fid0, 'Calculated Transformation:\n');
fprintf(fid0, '%-+15.10f %-+15.10f %-+15.10f\n', T(1,1:3));
fprintf(fid0, '%-+15.10f %-+15.10f %-+15.10f\n', T(2,1:3));
fprintf(fid0, '%-+15.10f %-+15.10f %-+15.10f\n', T(3,1:3));
fprintf(fid0, '%-+15.10f %-+15.10f %-+15.10f\n\n', T(4,1:3)); % raw vector TX, TY, TZ


if transform_comparison_enable == 1
   
    fprintf('Initial Transform :\n');
    fprintf('%-+15.10f %-+15.10f %-+15.10f\n', rot_matrix_init(1,1:3));
    fprintf('%-+15.10f %-+15.10f %-+15.10f\n', rot_matrix_init(2,1:3));
    fprintf('%-+15.10f %-+15.10f %-+15.10f\n', rot_matrix_init(3,1:3));
    fprintf('%-+15.10f %-+15.10f %-+15.10f\n\n', offset_vector_init(1:3)); % raw vector TX, TY, TZ

    fprintf(fid0, 'Initial Transform :\n');
    fprintf(fid0, '%-+15.10f %-+15.10f %-+15.10f\n', rot_matrix_init(1,1:3));
    fprintf(fid0, '%-+15.10f %-+15.10f %-+15.10f\n', rot_matrix_init(2,1:3));
    fprintf(fid0, '%-+15.10f %-+15.10f %-+15.10f\n', rot_matrix_init(3,1:3));
    fprintf(fid0, '%-+15.10f %-+15.10f %-+15.10f\n\n', offset_vector_init(1:3)); % raw vector TX, TY, TZ

end

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

fprintf('-------------------------------------------\n');
fprintf('Calculated variable model parameters:\n\n');

fprintf('Idx  Parameter    Final Value      Emul Value       Deviation (Final-Emul)\n');
if var_count == 7
   for i = [1,2,4,5,7,26,27] % indices of the arkslope parameters
       deviation = params_final(i) - emul_modelparams_vec(i);
       fprintf('%2d   %-11s %+.10f    %+.10f   %+.10f\n', i, short_param_names{i}, params_final(i), emul_modelparams_vec(i), deviation);
   end
else % assume var_count = 5
   for i = [1,2,7,26,27] % indices of the arkdirslope parameters
       deviation = params_final(i) - emul_modelparams_vec(i);
       fprintf('%2d   %-11s %+.10f    %+.10f   %+.10f\n', i, short_param_names{i}, params_final(i), emul_modelparams_vec(i), deviation);
   end
end
fprintf('\n');
fprintf('-------------------------------------------------------------------\n\n');

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

fprintf(fid0, '-------------------------------------------\n');
fprintf(fid0, 'Calculated variable model parameters:\n\n');

fprintf(fid0, 'Idx  Parameter    Final Value      Emul Value       Deviation (Final-Emul)\n');
if var_count == 7
   for i = [1,2,4,5,7,26,27] % indices of the arkslope parameters
       deviation = params_final(i) - emul_modelparams_vec(i);
       fprintf(fid0, '%2d   %-11s %+.10f    %+.10f   %+.10f\n', i, short_param_names{i}, params_final(i), emul_modelparams_vec(i), deviation);
   end
else % assume var_count = 5
   for i = [1,2,7,26,27] % indices of the arkdirslope parameters
       deviation = params_final(i) - emul_modelparams_vec(i);
       fprintf(fid0, '%2d   %-11s %+.10f    %+.10f   %+.10f\n', i, short_param_names{i}, params_final(i), emul_modelparams_vec(i), deviation);
   end
end
fprintf(fid0, '\n');
fprintf(fid0, '-------------------------------------------------------------------\n\n');

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

fprintf('CALCULATING RESIDUALS...\n');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Image points in the Ideal Frame:

% pre-allocate column vectors:

Xgcp = zeros(numtargets,1);
Ygcp = zeros(numtargets,1);
Zgcp = zeros(numtargets,1);

Xgmp = zeros(numtargets,1);
Ygmp = zeros(numtargets,1);
Zgmp = zeros(numtargets,1);

gmp_dot_prod = zeros(numtargets,1);
gcp_dot_prod = zeros(numtargets,1);

Xvmp = zeros(1,numtargets);
Yvmp = zeros(1,numtargets);
Zvmp = zeros(1,numtargets);
Xvcp = zeros(1,numtargets);
Yvcp = zeros(1,numtargets);
Zvcp = zeros(1,numtargets);

for i = 1 : numtargets

    Xgcp(i) = (e*cos(Vcomp(i))-xyz_p(i,3))*tan(Hcomp(i));
    Ygcp(i) = -xyz_p(i,3)*tan(Vcomp(i));
    Zgcp(i) = xyz_p(i,3);

    Xgmp(i) = (e*cos(Vmeas(i))-xyz_p(i,3))*tan(Hmeas(i));
    Ygmp(i) = -xyz_p(i,3)*tan(Vmeas(i));
    Zgmp(i) = xyz_p(i,3);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Other components:

P_Origin_vec = -rot_matrix'*offset_vector; % Column Vector 
PX = P_Origin_vec(1,1); %#ok<NASGU>
PY = P_Origin_vec(2,1); %#ok<NASGU>
PZ = P_Origin_vec(3,1);

n_t = [0;0;1]; % Wall's normal vector

n_p = rot_matrix*n_t;
nxp = n_p(1,1);
nyp = n_p(2,1);
nzp = n_p(3,1);

% Coordinates of the Deviation Points in the projector's frame:

for k = 1 : numtargets % form raw vectors
    
    gmp_dot_prod(k) = nxp*Xgmp(k)+nyp*Ygmp(k)+nzp*Zgmp(k);
    Xvmp(1,k) = (xyz_t(k,3)-PZ)*Xgmp(k)/(gmp_dot_prod(k));
    Yvmp(1,k) = (xyz_t(k,3)-PZ)*Ygmp(k)/(gmp_dot_prod(k));
    Zvmp(1,k) = (xyz_t(k,3)-PZ)*Zgmp(k)/(gmp_dot_prod(k));

    gcp_dot_prod(k) = nxp*Xgcp(k)+nyp*Ygcp(k)+nzp*Zgcp(k);
    Xvcp(1,k) = (xyz_t(k,3)-PZ)*Xgcp(k)/(gcp_dot_prod(k));
    Yvcp(1,k) = (xyz_t(k,3)-PZ)*Ygcp(k)/(gcp_dot_prod(k));
    Zvcp(1,k) = (xyz_t(k,3)-PZ)*Zgcp(k)/(gcp_dot_prod(k));

end

Vmp = [Xvmp; Yvmp; Zvmp]; % (3 x numtargets)
Vcp = [Xvcp; Yvcp; Zvcp]; % (3 x numtargets)


% transform deviation points into the tool frame:

Vmt_transposed = P_Origin_vec + rot_matrix'*Vmp; % (3 x numtargets)
Vct_transposed = P_Origin_vec + rot_matrix'*Vcp; % (3 x numtargets)

Vmt = Vmt_transposed';
Vct = Vct_transposed';

% finally, linear discrepancies, column vectors:

deltaX = Vmt(:,1) - Vct(:,1);
deltaY = Vmt(:,2) - Vct(:,2);

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% Forming tar_posdisc_array:

tar_posdisc_array = [xyz_t(:,1), xyz_t(:,2), deltaX, deltaY];

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% LInear discrepancy statistics

absDelta_X = zeros(1, numtargets);
absDelta_Y = zeros(1, numtargets);
Delta_X_sq = zeros(1, numtargets);
Delta_Y_sq = zeros(1, numtargets);
DeltaM_sq = zeros(1, numtargets);
DeltaM = zeros(1, numtargets);

for iii = 1:numtargets
  absDelta_X(iii) = abs(deltaX(iii));
  absDelta_Y(iii) = abs(deltaY(iii));
   
  Delta_X_sq(iii) = (deltaX(iii))^2;
  Delta_Y_sq(iii) = (deltaY(iii))^2;
 
  % Total error
  DeltaM_sq(iii) = Delta_X_sq(iii)+Delta_Y_sq(iii);
  DeltaM(iii) = sqrt(DeltaM_sq(iii));
  
end

[MAX_X, ixmax] = max(absDelta_X);
[MAX_Y, iymax] = max(absDelta_Y);
[MMAX, immax] = max(DeltaM);

RMS_X = sqrt(sum(Delta_X_sq)/numtargets);
RMS_Y = sqrt(sum(Delta_Y_sq)/numtargets);

% Total RMS
RMSM = sqrt(sum(DeltaM_sq)/numtargets);

% % Target Labels for the ixmax, iymax, and immax:
tl_xmax = label_string_cell_arr{ixmax}; % string
tl_ymax = label_string_cell_arr{iymax}; % string
tl_mmax = label_string_cell_arr{immax}; % string

% Finding a number of targets with the total error above the double RMS:

% RMSM2 = 2*RMSM;
% numabove = 0;
% 
% for kk = 1 : numtargets
%     if DeltaM(kk) > RMSM2
%         numabove = numabove +1;
%     end
% end
% 
% percents = 100*numabove/numtargets;

% Strings:

total_rms_str = num2str(RMSM, '%.4f');
% max_total_str = num2str(MMAX, '%.4f');
% percentage_str = num2str(percents, '%.1f %%' );

%######################################################################

% Computing angular residuals.

% Column vectors in optical radians:
% (Hmeas, Vmeas - emulated/measured)

DH = Hmeas - Hcomp;
DV = Vmeas - Vcomp;

% Composing (numtargets x 2) angular residuals arrays:

HdH_optrad_arr = [Hmeas DH];

VdV_optrad_arr = [Vmeas DV];

% In Mech. Degrees:

HdH = (90/pi).*HdH_optrad_arr;
VdV = (90/pi).*VdV_optrad_arr;

%######################################################################

% Forming the Output Array:

%  Preallocating:

out_vec_arr = zeros(numtargets, 9);

  for k = 1:numtargets
    out_vec_arr(k,1) = xyz_t(k,1);   % - Xtarget
    out_vec_arr(k,2) = xyz_t(k,2);   % - Ytarget
    out_vec_arr(k,3) = xyz_t(k,3);   % - Ztarget

    out_vec_arr(k,4) = deltaX(k);   % deltaX
    out_vec_arr(k,5) = deltaY(k);   % deltaY
    out_vec_arr(k,6) = sqrt((deltaX(k))^2+(deltaY(k))^2); % - DeltaM = DTotal

    out_vec_arr(k,7) = DH(k);  % - DH, Optical Radians
    out_vec_arr(k,8) = DV(k);  % - DVH, Optical Radians
  end
%#######################################################################

% Printing Linear Discrepancies Statistics, inches:

fprintf('\n');
fprintf('#################################################################\n\n');
fprintf('LINEAR DISCREPANCY STATISTICS (inches):\n\n');
fprintf('Max X discrepancy of %+.5f inches occurred at target with label # %s\n', MAX_X*sign(deltaX(ixmax)), tl_xmax);
fprintf('Max Y discrepancy of %+.5f inches occurred at target with label # %s\n', MAX_Y*sign(deltaY(iymax)), tl_ymax);
fprintf('Max Total discrepancy of %.5f inches occurred at target with label # %s\n', MMAX, tl_mmax);
fprintf('\n');
fprintf('RMS of X discrepancies is %.5f inches\n', RMS_X);
fprintf('RMS of Y discrepancies is %.5f inches\n\n', RMS_Y);

fprintf('RMS of Total Discrepancies is %.5f inches\n\n', RMSM);
% fprintf('Percentage of targets with a total discrepancy value above the double RMS:  %.1f%% of total number of targets \n\n', percents);
fprintf('*****************************************************************\n');

fprintf(fid0, '#################################################################\n\n');
fprintf(fid0, 'LINEAR DISCREPANCY STATISTICS (inches):\n\n');
fprintf(fid0, 'Max X discrepancy of %+.5f inches occurred at target with label # %s\n', MAX_X*sign(deltaX(ixmax)), tl_xmax);
fprintf(fid0, 'Max Y discrepancy of %+.5f inches occurred at target with label # %s\n', MAX_Y*sign(deltaY(iymax)), tl_ymax);
fprintf(fid0, 'Max Total discrepancy of %.5f inches occurred at target with label # %s\n', MMAX, tl_mmax);
fprintf(fid0, '\n');
fprintf(fid0, 'RMS of X discrepancies is %.5f inches\n', RMS_X);
fprintf(fid0, 'RMS of Y discrepancies is %.5f inches\n\n', RMS_Y);

fprintf(fid0, 'RMS of Total Discrepancies is %.5f inches\n\n', RMSM);
% fprintf(fid0, 'Percentage of targets with a total discrepancy value above the double RMS:  %.1f%% of total number of targets \n\n', percents);
fprintf(fid0, '*****************************************************************\n');

%########################################################################

% Plotting  angular residuals scattered data in mech. degrees:
 
figure('NumberTitle', 'off', 'Name', 'H Mech. Angular Residuals Plot', 'Units', 'normalized', 'Position', [0.132  0.132    0.745    0.745], 'Visible', 'on');

plot(HdH(:,1), HdH(:,2), '.b', 'MarkerSize' , 6);
title(headingH, 'Interpreter', 'none');
xlim([-15 15]);
xticks([-15.0 -12.5 -10.0 -7.5 -5.0 -2.5 0.0 2.5 5.0 7.5 10.0 12.5 15.0]);
ylim([-ylimit_scatter ylimit_scatter]);
xlabel('X Galvo Angle, mech. degrees');
ylabel('H Angular Residuals, mech. degrees');
grid on;

Hresid_handle = gcf;


figure('NumberTitle', 'off', 'Name', 'V Mech. Angular Residuals Plot', 'Units', 'normalized', 'Position', [0.132  0.132    0.745    0.745], 'Visible', 'on');

plot(VdV(:,1), VdV(:,2),  '.r', 'MarkerSize' , 6);
title(headingV, 'Interpreter', 'none');
axis([-15, 15, -ylimit_scatter, ylimit_scatter]);
xticks([-15.0 -12.5 -10.0 -7.5 -5.0 -2.5 0.0 2.5 5.0 7.5 10.0 12.5 15.0]);
xlabel('Y Galvo Angle, mech. degrees');
ylabel('V Angular Residuals, mech. degrees');
grid on;

Vresid_handle = gcf;

%@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

% Plotting linear discrepancies:

figure('NumberTitle', 'off', 'Name', 'X-Y Discrepancies ', 'Units', 'normalized', 'Position', [0.132  0.132    0.745    0.745]);
t = plot_cells(headingXY, cell_pitch, 'X', 'Y', field_limit_arr, arrowsize, 'inches');
plot_discrep(cell_pitch, tar_posdisc_array, guardband, arrowsize, Style, 'r');
ax = gca;
ax.Title.HorizontalAlignment = 'center';
st = subtitle({['Processed on:  ' time_str];  ['Emulator Note: ' emil_note_str] ; ['Reg.Check Note: ' note_str] ; ['Total RMS = ' total_rms_str ' inches']}, 'interpreter', 'none'); %#ok<NASGU>
t.FontSize = 14;
ax.Subtitle.HorizontalAlignment = 'left';

map_handle = gcf;

%#######################################################################

% plotting final lin correction vector fits (raw vectors)
% and their diferences with emul non-linearity:

%***********************************************************************

% Extractig final non-lin corrections:

Hcorr_vec = lin_struct.lookup_x(1, :);       % dacs
Vcorr_vec = (lin_struct.lookup_y(:, 1))';    % dacs

Hcorr_mech_vec = Hcorr_vec*15/32767;
Vcorr_mech_vec = Vcorr_vec*15/32767;

Hemul_vec = lookup_x_emul(1, :);
Vemul_vec = (lookup_y_emul(:, 1))';

Hdiff_vec = Hcorr_vec - Hemul_vec;   % dacs
Vdiff_vec = Vcorr_vec - Vemul_vec;   % dacs

Hdiff_mech_vec = Hdiff_vec*15/32767;
Vdiff_mech_vec = Vdiff_vec*15/32767;

%***********************************************************************

% X and Y Galvo non-linearity plots:
    
figure('NumberTitle', 'off', 'Name', 'X Galvo Non-linearity', 'Units', 'normalized', 'Position', [0.132  0.132    0.745    0.745], 'Visible', 'on');
  
plot(vector_x_mechdeg, Hcorr_mech_vec);
title(headingH_fit, 'Interpreter', 'none');
axis([-15, 15, -ylimit_non_lin, ylimit_non_lin]);
set(gca, 'xtick', [-15.0 -12.5 -10.0 -7.5 -5.0 -2.5 0.0 2.5 5.0 7.5 10.0 12.5 15.0]);
xlabel('X Galvo Angle, mech. degrees');
ylabel('Non-Linearity Correction, mech. degrees');
grid on;
x_nonlin_handle = gcf;


figure('NumberTitle', 'off', 'Name', 'Y Galvo Non-linearity', 'Units', 'normalized', 'Position', [0.132  0.132    0.745    0.745], 'Visible', 'on');
  
plot(vector_x_mechdeg, Vcorr_mech_vec);
title(headingV_fit, 'Interpreter', 'none');
axis([-15, 15, -ylimit_non_lin, ylimit_non_lin]);
set(gca, 'xtick', [-15.0 -12.5 -10.0 -7.5 -5.0 -2.5 0.0 2.5 5.0 7.5 10.0 12.5 15.0]);
xlabel('Y Galvo Angle, mech. degrees');
ylabel('Non-Linearity Correction, mech. degrees');
grid on;
y_nonlin_handle = gcf;


%***********************************************************************

% X and Y Galvo non-linearity difference  plots:
    
figure('NumberTitle', 'off', 'Name', 'X Galvo Non-linearity Diff. from Emul', 'Units', 'normalized', 'Position', [0.132  0.132    0.745    0.745], 'Visible', 'on');
  
plot(vector_x_mechdeg, Hdiff_mech_vec);
title(headingH_fit_diff, 'Interpreter', 'none');
axis([-15, 15, -ylimit_diff, ylimit_diff]);
set(gca, 'xtick', [-15.0 -12.5 -10.0 -7.5 -5.0 -2.5 0.0 2.5 5.0 7.5 10.0 12.5 15.0]);
xlabel('X Galvo Angle, mech. degrees');
ylabel('Non-Linearity Diff. from Emul, mech. degrees');
grid on;
x_nonlin_diff_handle = gcf;

figure('NumberTitle', 'off', 'Name', 'Y Galvo Non-linearity  Diff. from Emul', 'Units', 'normalized', 'Position', [0.132  0.132    0.745    0.745], 'Visible', 'on');
  
plot(vector_x_mechdeg, Vdiff_mech_vec);
title(headingV_fit_diff, 'Interpreter', 'none');
axis([-15, 15, -ylimit_diff, ylimit_diff]);
set(gca, 'xtick', [-15.0 -12.5 -10.0 -7.5 -5.0 -2.5 0.0 2.5 5.0 7.5 10.0 12.5 15.0]);
xlabel('Y Galvo Angle, mech. degrees');
ylabel('Non-Linearity Diff. from Emul, mech. degrees');
grid on;
y_nonlin_diff_handle = gcf;



% Save plots:

print(map_handle, '-dtiff','-r150', discrepancy_map_name);
print(Hresid_handle, '-dtiff','-r150',H_plot_name);
print(Vresid_handle, '-dtiff','-r150', V_plot_name);
print(x_nonlin_handle, '-dtiff','-r150', H_fit_plot_name);
print(y_nonlin_handle, '-dtiff','-r150', V_fit_plot_name);
print(x_nonlin_diff_handle, '-dtiff','-r150', H_fit_diff_plot_name);
print(y_nonlin_diff_handle, '-dtiff','-r150', V_fit_diff_plot_name);

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
% Save discrepancy data:

fid2 = fopen(discrepancy_data_name, 'wt');
if fid2 == -1
   return_struct.OKflag = 0; % error
   return_struct.error = ['Failed to open file for writing: ' discrepancy_data_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
   msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
else

   fprintf(fid2, ['This File: ' strrep(discrepancy_data_name, '\', '\\') '\n\n']);
   fprintf(fid2, 'Linear results are presented in inches:\n\n');
   fprintf(fid2, 'Trg     X          Y          Z         Delta X    Delta Y   Delta Total   DH (rad)   DV(rad)\n');
   fprintf(fid2, '\n');
   for ii = 1:numtargets
      fprintf(fid2, '%-5s ',  label_string_cell_arr{ii});
      fprintf(fid2, '%-+10.4f %-+10.4f %-+10.4f %-+10.5f %-+10.5f %-+10.5f %-+10.7f  %-+10.7f' , ...
           [out_vec_arr(ii,1:3) out_vec_arr(ii,4:6) out_vec_arr(ii,7:8)]);
      fprintf(fid2, '\n');
   end
   fclose(fid2);
end

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
% save solved transform

fid3 = fopen(solved_transform_name, 'wt');
if fid3 == -1
   return_struct.OKflag = 0; % error
   return_struct.error = ['Failed to open file for writing: ' solved_transform_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
   msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
else
   fprintf(fid3, '%-+15.10f %-+15.10f %-+15.10f\n', T(1,1:3));
   fprintf(fid3, '%-+15.10f %-+15.10f %-+15.10f\n', T(2,1:3));
   fprintf(fid3, '%-+15.10f %-+15.10f %-+15.10f\n', T(3,1:3));
   fprintf(fid3, '%-+15.10f %-+15.10f %-+15.10f\n', T(4,1:3));
   fclose(fid3);
end

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
% save final/solved model parameters

fid4 = fopen(solved_modelparameters_name, 'wt');
if fid4 == -1
   return_struct.OKflag = 0; % error
   return_struct.error = ['Failed to open file for writing: ' solved_modelparameters_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
   msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
else
   for k = 1 : 41
     fprintf(fid4, '%s %.10f\n', param_names{k}, params_final(k));
   end
   fclose(fid4);
end

%########################################################################

% Copy the input directory Lin_Check_input_name into the directory containing
% all simulation results for the given simulation test:

% Check: if it does not exist - create it:

if ~isfolder(output_results_name)
    mkdir(output_results_name);
end

[status, mess, ~] = copyfile(Lin_Check_input_name, strcat(output_results_name, '\', Lin_Check_input_shortname), 'f'); 
if ~status
   return_struct.OKflag = 0;  % fatal error
   return_struct.error = mess;
   errorstr = [mess '.' ' Program will exit now.'];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error);
   return_struct.erhandle = msgbox(errorstr, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
end 

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Copy the output directory Lin_Check_output into the directory containing
% all simulation results for the given simulation test:

% Check: if it does not exist - create it:

if ~isfolder(output_results_name)
    mkdir(output_results_name);
end

[status, mess, ~] = copyfile(Lin_Check_output_name, strcat(output_results_name, '\', Lin_Check_output_shortname), 'f');
if ~status
   return_struct.OKflag = 0;  % fatal error
   return_struct.error = mess;
   errorstr = [mess '.' ' Program will exit now.'];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error);
   return_struct.erhandle = msgbox(errorstr, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
end 

return_struct.OKflag = 1;

% REPORT FILE:

fclose(fid0);

disp('DONE!');

end % function

