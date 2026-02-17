function return_struct = proj_emulator(case_name, noise_flag, extrinsic_type)
% proj_emulator.m - Projector Emulator, projector is in the tool frame

% Inputs:  points.txt      - input points file.  Format - (n x 4):
%                            (Label, X, Y, Z).

%      modelparameters.txt - modelparameters file, format (1 x 41).

%   extrinsic parameters: - if extrinsic_type = 0, by providing AG-transform
%                            (3 x 4) matrix - in_transform.txt
%                                  
%                           Else, if extrinsic_type = 1,
%                           it is a set of projector's location
%                           parameters: PX, PY, PZ, omega, phi,
%                           kappa - only for an exchange frame
%                           orientation - extrinsics.txt.
 
%   galvo non-linearity   - in a form of 4 fitting files:
%        lookup tables      meshgrid_x, meshgrid_y, lookup_x, lookup_y
%                           in the local foder "Fitting".


%  Outputs:               - copy of the input files.

%                         - a file targets.txt comtaining the computed
%                             beam steering angles in dacs and input targets data.
%                             Its format(n x 6): (Label, X, Y, Z, dacH, dacV).
%                             NOTE: Except noise_flag = 1, the dacX and dacY
%                             are presented as floating
%                             point numbers with two digits after the
%                             decimal point.

%                         - a file targets_rad.txt comtaining the computed
%                             beam steering angles in optical radians and input targets data.
%                             Its format(n x 6): (Label, X, Y, Z, H, V,).

%                         - a file fd_targets.txt - the same information as in
%                             the file targets.txt but in the "founddacs"
%                             AG format.

%                         - an output AG-transform file transform_init.txt.

%                         - report file


%                         Units are inches.

%************************************************************************

%                        The noise is being added only to the output dac values
%                        as follows:

%                        noise_flag = 0 - no noise, the output dac values
%                                         are with two digita after decimal
%                                         points.
%                        noise_flag = 1 - the output dac values are 16 bit
%                                         integers, that produces some rounding noise.
%                        noise_flag = 2 - pseudorandom additive noise with a
%                                         uniform distribution
%                                         within peak-to-peak limits as
%                                         noise_multiplier*(± 8 urad opt.) =
%                                         noise_multiplier*(± 0.5 dac).
%                        noise_flag = 3 - pseudorandom additive noise with a
%                                         Gaussian distribution
%                                         within peak-to-peak (4 sigma) limits as
%                                         noise_multiplier*(± 8 urad opt.) =
%                                         noise_multiplier*(± 0.5 dac).

      % NOTES:           1) The noise_multiplier is hard coded below.  
      %                  2) This Emulator program takes the Galvo Linearity
%                           Correction Lookup Tables as an input. But there is 
%                           no actual physical galvo system to correct! Apparenlly,
%                           because of that, it produces a projection angular data with 
%                           non-linearity errors that are equal to the inversed
%                           inputted Non-Linearity Correction data!
%                           Accordingly, when the emulated targets.txt data
%                           outputted from this emulator are inputted into
%                           the registration_check code, the galvo angles are being
%                           compensated back using reversed lookup 
%                           (if the correction Lookup Tables are the same!) 

%*************************************************************************

% Modular Structure:


%************************************************************************

% Author:  A.Savikovsky, Dec-9-2025

% Revised:

%#########################################################################

% WORKING DIRECTORY: C:\Local Math\MATLAB-VM-Local\ProjectionSimulation_Dec_25

%#########################################################################

% Algorithm Switches (hard coded):

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
% Projection Solver Algorithm:

% Previous Projection Solver (points2dacs) that includs some non-linearity
% correction (3rd order fitting defined in model parameters): new_solver_enabled = 0

% Or, New Projection Solver, Geometry only: new_solver_enabled = 1

new_solver_enabled = 1;

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
% Using dacs Fitting Interpolation (non-linearity correction)

dacs_interpolation_enabled = 1;

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% HERE ARE THE FILENAMES: ***********************************************

% NOTE: Relatively to the Working Directory C:\Local Math\MATLAB-VM-Local\ProjectionSimulation_Dec_25

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
% inputs...

extrinsic_set_name       = 'Sim_Data\Proj_Emul_Input\extrinsics.txt';
input_transform_name     = 'Sim_Data\Proj_Emul_Input\in_transform.txt';
points_name              = 'Sim_Data\Proj_Emul_Input\points.txt';
modelparams_name         = 'Sim_Data\Proj_Emul_Input\emul_modelparameters.txt';

fitfolder_name     = 'Sim_Data\Proj_Emul_Input\Emul_Fitting';

% fitting file names:

mesgrid_x_name = strcat(fitfolder_name, '\', 'meshgrid_x.txt');
mesgrid_y_name = strcat(fitfolder_name, '\', 'meshgrid_y.txt');
lookup_x_name  = strcat(fitfolder_name, '\', 'lookup_x.txt');
lookup_y_name  = strcat(fitfolder_name, '\', 'lookup_y.txt');

% outputs:

targets_name = 'Sim_Data\Proj_Emul_Output\targets.txt';  % emulated targets data file name
rad_targets_name = 'Sim_Data\Proj_Emul_Output\targets_rad.txt';  % emulated targets data file name, H and V angles are in optical radians
fd_targets_name = 'Sim_Data\Proj_Emul_Output\fd_targets.txt';  % emulated targets data file name in "founddacs" format

emulator_note_name = 'Sim_Data\Proj_Emul_Output\emulator_note.txt';

output_transform_name     = 'Sim_Data\Proj_Emul_Output\transform_init.txt';

report_file_name = 'Sim_Data\Proj_Emul_Output\proj_emulator_report.txt';

%**************************************************************
% Output folders names:

proj_emul_output_name = 'Sim_Data\Proj_Emul_Output';
proj_emul_output_shortname = 'Proj_Emul_Output';

proj_emul_input_name = 'Sim_Data\Proj_Emul_Input';
proj_emul_input_shortname = 'Proj_Emul_Input';

dest_proj_emul_name = 'Sim_Data\RegistrationCheck_Input';
cal_dest_proj_emul_name = 'Sim_Data\CalibrationCheck_Input';
lin_dest_proj_emul_name = 'Sim_Data\Lin_Check_Input';
lin_dest_fit_emul_name =  'Sim_Data\Lin_Check_Input\Emul_Fitting';

output_results_name = strcat('Proj_Sim_Result\Proj_Sim_Out_', case_name);

%&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&

% Output forder preparation

% Clear the Output folder from the previous files:

warning off
delete([proj_emul_output_name '\*.*']);
warning on 

%*************************************************************************

% Date and time:

time_str = datestr(clock); %#ok<CLOCK,DATST>

%*************************************************************************

% Constants:

noise_multiplier = 3;

FOV_limit = 14.5; % mech. degrees

%*************************************************************************

% Initial info lines:

fprintf('********************************************\n');
disp('PROJECTOR EMULATOR');
fprintf('********************************************\n\n');
fprintf('CASE NAME = %s\n\n', case_name);
fprintf('Processed on: %s\n\n', time_str);
fprintf('Additive Noise Flag: %d\n', noise_flag);
if noise_flag == 0
    fprintf('No noise added, output dacs are in floating format\n\n');
elseif noise_flag == 1
    fprintf('No noise added, output dacs are rounded to integer format\n\n');
elseif  noise_flag == 2
    fprintf('Noise with a uniform distribution. Peak-to-peak span = %.2f dacs lsb\n\n', noise_multiplier);
else  % assume noise_flag = 3
    fprintf('Noise with a Gaussian distribution. Peak-to-peak span (4 sigma) = %.2f dacs lsb\n\n', noise_multiplier);
end
if extrinsic_type == 0
    fprintf('Using the inputted AG Transform\n\n');
else % extrinsic_type = 1
    fprintf('AG Transform is being calculated form the inputted extrinsic set\n\n');
end
if new_solver_enabled == 0
     fprintf('Using the Previous AG Projection Solver\n\n');
else % new_solver_enabled = 1
     fprintf('Using the New Projection Solver\n\n');
end
if dacs_interpolation_enabled == 0
     fprintf('NO dacs fitting interpolation/non-linearity correction in use\n\n');
else % dacs_interpolation_enabled = 1
     fprintf('Using dacs fitting interpolation/non-linearity correction!\n\n');
end

fprintf('***************************************************************\n\n');

% Type a note as needed:
rsp = input('Enter your Emulator Note string: ', 's');
if isempty(rsp)
    note_str = 'none';
else
     note_str = rsp;
end
fprintf('*********\n');
fprintf('EMULATOR NOTE: %s\n\n', note_str);
fprintf('*********\n\n');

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
fprintf(fid0, 'Projector Emulator \n\n');
fprintf(fid0, 'CASE NAME = %s\n\n', case_name);
fprintf(fid0, 'Processed on: %s\n\n', time_str);
fprintf(fid0, 'Additive Noise Flag: %d\n', noise_flag);
if noise_flag == 0
    fprintf(fid0, 'No noise added, output dacs are in floating format\n\n');
elseif noise_flag == 1
    fprintf(fid0, 'No noise added, output dacs are rounded to integer format\n\n');
elseif  noise_flag == 2
    fprintf(fid0, 'Noise with a uniform distribution. Peak-to-peak span = %.2f dacs lsb\n\n', noise_multiplier);
else  % assume noise_flag = 3
    fprintf(fid0, 'Noise with a Gaussian distribution. Peak-to-peak span (4 sigma) = %.2f dacs lsb\n\n', noise_multiplier);
end
if extrinsic_type == 0
    fprintf(fid0, 'Using the inputted AG Transform\n\n');
else % extrinsic_type = 1
    fprintf(fid0, 'AG Transform is being calculated form the inputted extrinsic set\n\n');
end
if new_solver_enabled == 0
     fprintf(fid0, 'Using the Previous AG Projection Solver\n\n');
else % new_solver_enabled = 1
     fprintf(fid0, 'Using the New Projection Solver\n\n');
end
if dacs_interpolation_enabled == 0
     fprintf(fid0, 'NO dacs fitting interpolation/non-linearity correction in use\n\n');
else % dacs_interpolation_enabled = 1
     fprintf(fid0, 'Using dacs fitting interpolation/non-linearity correction!\n\n');
end

fprintf(fid0, '*********\n');
fprintf(fid0, 'Entered Emulator Note: %s\n\n', note_str);

fprintf(fid0, '***************************************************************\n\n');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Reading Files:

% 1) Read the model parameters (intrinsics, etc.):

try
  params = readmatrix(modelparams_name);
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

modelparams_vec = params(1 : 41, 2)'; % Parameters as a 1x41 floating point raw vector

% 2) Reading fitting lookup tables:

meshgrid_x_struct = rd_dlm_a(mesgrid_x_name); 

if meshgrid_x_struct.OKflag == 0 % fatal error
    return_struct.OKflag = 0; % error
    return_struct.error_str = ['Failed to open the file: ' mesgrid_x_name ];
    fprintf('\n');
    fprintf('FILE ERROR: %s\n\n', return_struct. error_str);
    fprintf(fid0, '\n');
    fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct. error_str);
    return_struct.erhandle = msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
    fclose(fid0);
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
   fprintf(fid0, '\n');
   fprintf(fid0, 'DATA ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
   fclose(fid0);
   return 
end 

%*************************************************************************

meshgrid_y_struct = rd_dlm_a(mesgrid_y_name); 

if meshgrid_y_struct.OKflag == 0 % fatal error
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open the file: ' mesgrid_y_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   fclose(fid0);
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
   fprintf(fid0, '\n');
   fprintf(fid0, 'DATA ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
   fclose(fid0);
   return 
end 

%*************************************************************************

lookup_x_struct = rd_dlm_a(lookup_x_name); 

if lookup_x_struct.OKflag == 0 % fatal error
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open the file: ' lookup_x_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
end

lookup_x = lookup_x_struct.arr; % square array, actually it is Delta H
lkx1 = size(lookup_x,1);
lkx2 = size(lookup_x,2);


if lkx1 ~= lkx2
   return_struct.OKflag = 0; % error
   return_struct.error_str = 'Error: lookup_x array is not square';
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'DATA ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
   fclose(fid0);
   return 
end 

%*************************************************************************

lookup_y_struct = rd_dlm_a(lookup_y_name); 

if lookup_y_struct.OKflag == 0 % fatal error
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open the file: ' lookup_y_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
end

lookup_y = lookup_y_struct.arr; % square array, actually it is Delta V
lky1 = size(lookup_y,1);
lky2 = size(lookup_y,2);


if lky1 ~= lky2
   return_struct.OKflag = 0; % error
   return_struct.OKflag = 0; % errorerror_str = 'Error: lookup_y array is not square';
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'DATA ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
   fclose(fid0);
   return 
end 

%*************************************************************************

if ~isequal(size(meshgrid_x), size(meshgrid_y), size(lookup_x), size(lookup_x))
    
   return_struct.OKflag = 0; % error
   return_struct.error_str = 'Error: lookup arrays do not have the same dimensions';
   fprintf('\n');
   fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'DATA ERROR: %s\n\n', return_struct.error_str);
   return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
   fclose(fid0);
   return 
end

%@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

% 3) Reading Input Points:

fid = fopen(points_name,'rt');

if ~(fid < 0)
    
   elements_cellarray = textscan(fid, '%s %s %s %s');
     
   % It creates 1 x 4 cell array. Each cell contains n x 1 column 
   % of elements, each one is a particular string field of the initial file.
   % % Access to a k-field in the i-line(point number i): 
   % elements_cellarray{k}(i) if it is a number
   % and elements_cellarray{k}{i} if it is a string
                                                                        
   % close file
   fclose(fid);
else
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open the file: ' points_name, ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
   msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
end % if file open was successful

% Extracting variables:

numpoints = size(elements_cellarray{1},1);

% pre-allocation:

points_arr = zeros(numpoints, 3);

for i = 1 :  numpoints

    points_arr(i, 1) = str2double(elements_cellarray{2}{i}); % X
    points_arr(i, 2) = str2double(elements_cellarray{3}{i}); % Y
    points_arr(i, 3) = str2double(elements_cellarray{4}{i}); % Z

    labels_vector{i} = elements_cellarray{1}{i}; %#ok<AGROW> % label string

end

%@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

% 4) Reading Transform or extrinsics:

if extrinsic_type == 0
    % reading the (3 x 4)  transform:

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

    rot_matrix = transform_struct.array(1:3, 1:3); % (3x3) matrix M
    offset_vector = transform_struct.array(4, 1:3); % raw vector TX, TY, TZ

else % assuming extrinsic_type == 1
    % reading the 6-components extrinsic set:
    
    try
      extrinsics = readmatrix(extrinsic_set_name);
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

    extrinsics_vec = extrinsics(1 : 6, 2); % 6 x 1 floating point column vector

    % notations:
    PX = extrinsics_vec(1);
    PY = extrinsics_vec(2);
    PZ = extrinsics_vec(3);
    omega = extrinsics_vec(4);
    phi = extrinsics_vec(5);
    kappa = extrinsics_vec(6);

    proj_vec = [PX; PY; PZ]; % (3 x 1) column vector

    % Computing the Rotation Matrix M:

    rot_matrix(1,1) = cos(phi)*cos(kappa);
    rot_matrix(1,2) = sin(omega)*sin(phi)*cos(kappa)+cos(omega)*sin(kappa);
    rot_matrix(1,3) = -cos(omega)*sin(phi)*cos(kappa)+sin(omega)*sin(kappa);
    rot_matrix(2,1) = -cos(phi)*sin(kappa);
    rot_matrix(2,2) = -sin(omega)*sin(phi)*sin(kappa)+cos(omega)*cos(kappa);
    rot_matrix(2,3) = cos(omega)*sin(phi)*sin(kappa)+sin(omega)*cos(kappa);
    rot_matrix(3,1) = sin(phi);
    rot_matrix(3,2) = -sin(omega)*cos(phi);
    rot_matrix(3,3) = cos(omega)*cos(phi);

    % Offset Vector:

    offset_vector_transposed = -rot_matrix*proj_vec; % (3 x 1) column vector

    offset_vector = offset_vector_transposed'; % (1 x 3) raw vector (TX, TY, TZ)

end

%&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&
% transform in use:

T = [rot_matrix; offset_vector];

%***********************************************************************

%  Display the transform

fprintf('Transform in use:\n');
fprintf('%-+15.10f %-+15.10f %-+15.10f\n', T(1,1:3));
fprintf('%-+15.10f %-+15.10f %-+15.10f\n', T(2,1:3));
fprintf('%-+15.10f %-+15.10f %-+15.10f\n', T(3,1:3));
fprintf('%-+15.10f %-+15.10f %-+15.10f\n\n', T(4,1:3));


fprintf(fid0,'Transform in use:\n');
fprintf(fid0,'%-+15.10f %-+15.10f %-+15.10f\n', T(1,1:3));
fprintf(fid0,'%-+15.10f %-+15.10f %-+15.10f\n', T(2,1:3));
fprintf(fid0,'%-+15.10f %-+15.10f %-+15.10f\n', T(3,1:3));
fprintf(fid0,'%-+15.10f %-+15.10f %-+15.10f\n\n', T(4,1:3));

fprintf('CALCULATING...\n');

% %########################################################################

% Transforming points from the object's coordinate frame to the projector's 

%########################################################################

%  (n x 3) format:
% object_points = points_arr;

% Points in Projector's frame:

proj_points_transposed = offset_vector' + rot_matrix*points_arr'; % (3 x n)

proj_points = proj_points_transposed';

%########################################################################

% Running Projection Solver:

if new_solver_enabled == 0

    dacs_struct = points2dacs(modelparams_vec, proj_points);

    if dacs_struct.status ~= 0 % error
       return_struct.OKflag = 0;
       return_struct.error_str = dacs_struct.error_str;
       fprintf('\n');
       fprintf('COMPUTATION ERROR: %s\n\n', return_struct.error_str);
       fprintf(fid0, '\n');
       fprintf(fid0, 'COMPUTATION ERROR: %s\n\n', return_struct.error_str);
       return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
       fclose(fid0);
       return
    else
       dacs_arr = dacs_struct.dacs;
    end
   
    Hangles_ls_comp =  dacs_arr(:,1); % column vector
    Vangles_ls_comp =  dacs_arr(:,2); % column vector

    % convert to optical radians:

    H = Hangles_ls_comp*2*15*pi/180/32767;
    V = Vangles_ls_comp*2*15*pi/180/32767;
    % reshape to column vectors for sure:
    H = H(:);
    V = V(:);

else % new solver enabled

    dacs_struct = points2dacs_new(modelparams_vec, proj_points);

    if dacs_struct.status ~= 0 % error
       return_struct.OKflag = 0;
       return_struct.error_str = dacs_struct.error_str;
       fprintf('\n');
       fprintf('COMPUTATION ERROR: %s\n\n', return_struct.error_str);
       fprintf(fid0, '\n');
       fprintf(fid0, 'COMPUTATION ERROR: %s\n\n', return_struct.error_str);
       return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
       fclose(fid0);
       return
    else
       dacs_arr = dacs_struct.dacs;
    end

    Hangles_ls_comp =  dacs_arr(:,1); % column vector
    Vangles_ls_comp =  dacs_arr(:,2); % column vector

    ang_struct = points2angles(modelparams_vec, proj_points, true);

    if ang_struct.status ~= 0 % error
       return_struct.OKflag = 0;
       return_struct.error_str = ang_struct.error_str;
       fprintf('\n');
       fprintf('COMPUTATION ERROR: %s\n\n', return_struct.error_str);
       fprintf(fid0, '\n');
       fprintf(fid0, 'COMPUTATION ERROR: %s\n\n', return_struct.error_str);
       return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
       fclose(fid0);
       return
     else
       ang_arr = ang_struct.angles;

       Hangles_comp =  ang_arr(:,1); % column vector
       Vangles_comp =  ang_arr(:,2); % column vector

       % convert to optical radians:

       H = 2*Hangles_comp;
       V = 2*Vangles_comp;
       % reshape to column vectors for sure:
       H = H(:);
       V = V(:);
     end
end % if new_solver_enabled

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% If enabled, Interpolation and Fitting to correct for Galvo Non-linearity:

if dacs_interpolation_enabled == 1

    % Perform 2D interpolation (vectorized usage) and correction
   lstepsH = Hangles_ls_comp + interp2(meshgrid_x, meshgrid_y, ...
                                                lookup_x, Hangles_ls_comp, Vangles_ls_comp, 'linear');
   lstepsV = Vangles_ls_comp + interp2(meshgrid_x, meshgrid_y, ...
                                                lookup_y, Hangles_ls_comp, Vangles_ls_comp, 'linear');
else % no linearity correction/interpolation

   lstepsH = Hangles_ls_comp;
   lstepsV = Vangles_ls_comp;

end
%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

% preallocation:

lstepsH_processed = zeros(numpoints, 1);
lstepsV_processed = zeros(numpoints, 1);

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

if noise_flag == 0

   lstepsH_processed = lstepsH;
   lstepsV_processed = lstepsV;

   % reshape to column vectors for sure:
   lstepsH_processed = lstepsH_processed(:);
   lstepsV_processed = lstepsV_processed(:);

elseif noise_flag == 1 % Round to the nearest integer

    lstepsH_processed = (round(lstepsH));
    lstepsV_processed = (round(lstepsV));

   % reshape to column vectors for sure:
   lstepsH_processed = lstepsH_processed(:);
   lstepsV_processed = lstepsV_processed(:);

elseif noise_flag == 2 
% pceudorandom noise with uniform distribution  peak-to-peak = noise_mult*(± 8 urad opt.)
% = noise_mult*(± 0.5 dac).

   for nn = 1 : numpoints  
     lstepsH_processed(nn,1) = lstepsH(nn,1) + (rand-0.5)*noise_multiplier;  % dac noise, column vector
     lstepsV_processed(nn,1) = lstepsV(nn,1) + (rand-0.5)*noise_multiplier;  % dac noise, column vector
   end

elseif noise_flag == 3
% pceudorandom noise with Gaussian distribution 4*sigma peak-to-peak = noise_mult*(± 8 urad opt.)
% = noise_mult*(± 0.5 dac).

   for nn = 1 : numpoints  
     lstepsH_processed(nn,1) = lstepsH(nn,1) + 0.25*randn*noise_multiplier;  % dac noise, column vector
     lstepsV_processed(nn,1) = lstepsV(nn,1) + 0.25*randn*noise_multiplier;  % dac noise, column vector
   end
else
    % wrong noise flag value set:

       return_struct.OKflag = 0;
       return_struct.error_str = 'Wrong Noise Flag Parameter Entered!';
       fprintf('\n');
       fprintf('DATA ERROR: %s\n\n', return_struct.error_str);
       fprintf(fid0, '\n');
       fprintf(fid0, 'DATA ERROR: %s\n\n', return_struct.error_str);
       return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
       fclose(fid0);
       return
end

%########################################################################

% Checking generated angles limits in mech. degrees:

Hmech = lstepsH_processed*15/32767;
Vmech = lstepsV_processed*15/32767;

[HmechMAX, ~] = max(Hmech); 
[HmechMIN, ~] = min(Hmech); 
[VmechMAX, ~] = max(Vmech); 
[VmechMIN, ~] = min(Vmech); 

if 1
    
    fprintf('\n');
    fprintf('Projecting H angle variation (mech. degrees):  Max. H angle = %-+10.4f, Min. H angle = %-+10.4f\n', HmechMAX, HmechMIN);
    fprintf('Projecting V angle variation (mech. degrees):  Max. V angle = %-+10.4f, Min. V angle = %-+10.4f\n', VmechMAX, VmechMIN);
    fprintf('\n');
end
    
if 1
    
    fprintf(fid0, '\n');
    fprintf(fid0, 'Projecting H angle variation (mech. degrees):  Max. H angle = %-+10.4f, Min. H angle = %-+10.4f\n', HmechMAX, HmechMIN);
    fprintf(fid0, 'Projecting V angle variation (mech. degrees):  Max. V angle = %-+10.4f, Min. V angle = %-+10.4f\n', VmechMAX, VmechMIN);
    fprintf(fid0, '\n');
end

if (HmechMAX >= FOV_limit) || (HmechMIN <= -FOV_limit)
     return_struct.OKflag = 0;
     return_struct.error_str = 'Warning! Projecting H angles are beyond FOV limits';
     fprintf(return_struct.error_str);
     fprintf('\n');
     fprintf('Projecting H angle variation (mech. degrees):  Max. H angle = %-+10.4f, Min. H angle = %-+10.4f\n', HmechMAX, HmechMIN);
     fprintf(fid0, return_struct.error_str);
     fprintf(fid0, '\n');
     fprintf(fid0, 'Projecting H angle variation (mech. degrees):  Max. H angle = %-+10.4f, Min. H angle = %-+10.4f\n', HmechMAX, HmechMIN);
     msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
     fclose(fid0);
     return 
 end

if (VmechMAX >= FOV_limit) || (VmechMIN <= -FOV_limit)
     return_struct.OKflag = 0;
     return_struct.error_str = 'Warning! Projecting V angles are beyond FOV limits';
     fprintf(return_struct.error_str);
     fprintf('\n');
     fprintf('Projecting V angle variation (mech. degrees):  Max. V angle = %-+10.4f, Min. V angle = %-+10.4f\n', VmechMAX, VmechMIN);
     fprintf(fid0, return_struct.error_str);
     fprintf(fid0, '\n');
     fprintf(fid0, 'Projecting V angle variation (mech. degrees):  Max. V angle = %-+10.4f, Min. V angle = %-+10.4f\n', VmechMAX, VmechMIN);
     msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
     fclose(fid0);
     return 
 end

%#########################################################################

% Forming and saving outputs:

% 1) targets.txt:

fid2 = fopen(targets_name, 'wt');
if fid2 == -1
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open file for writing: ' targets_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
   msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
else
   for ii = 1:numpoints
      fprintf(fid2, '%-5s ', labels_vector{ii});
      fprintf(fid2, '%-+10.5f %-+10.5f %-+10.5f %10.3f %10.3f', ...
                   [points_arr(ii,1:3) lstepsH_processed(ii) lstepsV_processed(ii)]);
      fprintf(fid2, '\n');
   end
   fclose(fid2);
end % if fid2

%**********************************************************************

% 2) targets_rad.txt:

if new_solver_enabled == 1

   fid21 = fopen(rad_targets_name, 'wt');
   if fid21 == -1
      return_struct.OKflag = 0; % error
      return_struct.error_str = ['Failed to open file for writing: ' rad_targets_name ];
      fprintf('\n');
      fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
      fprintf(fid0, '\n');
      fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
      msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
      fclose(fid0);
      return 
   else
      for ii = 1:numpoints
         fprintf(fid21, '%-5s ', labels_vector{ii});
         fprintf(fid21, '%-+10.5f %-+10.5f %-+10.5f %15.10f %15.10f', ...
                      [points_arr(ii,1:3) H(ii) V(ii)]);
         fprintf(fid21, '\n');
      end
      fclose(fid21);
   end % if fid21
end

%***********************************************************************

% 3) fd_targets.txt:  - tardets data in the "founddacs" format

fid22 = fopen(fd_targets_name, 'wt');
if fid22 == -1
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open file for writing: ' fd_targets_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
   msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
else
   for ii = 1:numpoints
      fprintf(fid22, '%-6s', 'RAW_X: ');
      fprintf(fid22, '%10.2f', lstepsH_processed(ii));
      fprintf(fid22, '%-6s', '  RAW_Y: ');
      fprintf(fid22, '%10.2f', lstepsV_processed(ii));
      fprintf(fid22, '%-3s', '  X: ');
      fprintf(fid22, '%10.5f', points_arr(ii,1));
      fprintf(fid22, '%-3s', '  Y: ');
      fprintf(fid22, '%10.5f', points_arr(ii,2));
      fprintf(fid22, '%-3s', '  Z: ');
      fprintf(fid22, '%10.5f', points_arr(ii,3));
      fprintf(fid22, '%-9s', '  TARGET ');
      fprintf(fid22, '%-8s', ['TGT_' labels_vector{ii}]);
      fprintf(fid2, '\n');
   end
   fclose(fid2);
end % if fid2

%***********************************************************************

% 4) Transform that was in use:

fid3 = fopen(output_transform_name, 'wt');
if fid3 == -1
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open file for writing: ' output_transform_name ];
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


%***********************************************************************

% 5) Emulator Note:

fid4 = fopen(emulator_note_name, 'wt');
if fid4 == -1
   return_struct.OKflag = 0; % error
   return_struct.error_str = ['Failed to open file for writing: ' emulator_note_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', return_struct.error_str);
   fprintf(fid0, '\n');
   fprintf(fid0, 'FILE ERROR: %s\n\n', return_struct.error_str);
   msgbox(return_struct.error_str, 'File Error', 'error', 'modal');
   fclose(fid0);
   return 
else
   fprintf(fid4, '%s\n', note_str);
   fclose(fid4);
end

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Copy the output files to their registration destination (the
% Input folder for Registration Check

[status, mess, ~] = copyfile(proj_emul_output_name, dest_proj_emul_name, 'f'); 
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

% Copy the output files to their calibration destination (the
% Input folder for Calibration Check

[status, mess, ~] = copyfile(proj_emul_output_name, cal_dest_proj_emul_name, 'f'); 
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

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Copy the input file emul_modelparameters.txt to the calibration destination (the
% Input folder for Calibration Check

[status, mess, ~] = copyfile(modelparams_name, cal_dest_proj_emul_name, 'f'); 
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

% Copy the output files to their linearization destination (the
% Input folder for Linearization Check

[status, mess, ~] = copyfile(proj_emul_output_name, lin_dest_proj_emul_name, 'f'); 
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

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Copy the input file emul_modelparameters.txt to the ltnearization destination (the
% Input folder for Linearization Check

[status, mess, ~] = copyfile(modelparams_name, lin_dest_proj_emul_name, 'f'); 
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

% Copy the Emulator fitting files files to their linearization destination (the
% Input folder/Emul_fitting subfolder for Linearization Check

[status, mess, ~] = copyfile(fitfolder_name, lin_dest_fit_emul_name, 'f'); 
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

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Copy the input directory Proj_Emul_Input into the directory containing
% all simulation results for the given simulation test:

% Check: if it does not exist - create it:

if ~isfolder(output_results_name)
    mkdir(output_results_name);
end

[status, mess, ~] = copyfile(proj_emul_input_name, strcat(output_results_name, '\', proj_emul_input_shortname), 'f'); 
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

% Copy the output directory Proj_Emul_Output into the directory containing
% all simulation results for the given simulation test:

% Check: if it does not exist - create it:

if ~isfolder(output_results_name)
    mkdir(output_results_name);
end

[status, mess, ~] = copyfile(proj_emul_output_name, strcat(output_results_name, '\', proj_emul_output_shortname), 'f');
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

%***********************************************************************

function dacs_struct = points2dacs(params, points)
  
   [dacs, flag_struct] = functional_calc_dacs_mex(params, points, 2); % Calculate the dacs (output is floating), the second argument specifies iterations

   dacs = round(dacs);
   dacs_struct.dacs = dacs;
   dacs_struct.status = flag_struct.value; % 0 -success, 1 - failure
   dacs_struct.error_str = flag_struct.desc;
end

%*************************************************************************

function newdacs_struct  = points2dacs_new(params,points)
   
   % [dacs, flag_struct] = functional.solve_projection(params, points, 3, false); % Calculate the dacs (output is floating), the second argument specifies iterations
   [dacs, flag_struct] = functional_solve_projection_mex(params, points, 3, false);
   
   newdacs_struct.dacs = dacs;
   newdacs_struct.status = flag_struct.value; % 0 -success, 1 - failure
   newdacs_struct.error_str = flag_struct.desc;
end

%*************************************************************************

% New helper function for Angle calculation in mechanical radians
function angles_struct = points2angles(params, points, output_in_radians)

   [angles, flag_struct] = functional.solve_projection(params, points, 3, output_in_radians); % Calculate angles

   angles_struct.angles = angles;
   angles_struct.status = flag_struct.value; % 0 -success, 1 - failure
   angles_struct.error_str = flag_struct.desc;
end




















