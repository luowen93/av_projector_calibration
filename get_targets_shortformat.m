function outstruct = get_targets_shortformat(targets_name, angles_flag, fitfolder_name, fitting_flag)
% get_targets_shortformat.m -  reads a short format targets file, parses it
%                              into an array and applies a reverse linearity fitting correction

% 

%   Inputs:    targets_name - a flie name of the targets data.

%               data format - Label, X, Y, Z, angleH, angleV.
%                             angleH and angleV are the doubles that could
%                             be dacs or optical radians

%     galvo non-linearity   - in a form of 4 fitting files:
%          lookup tables      meshgrid_x, meshgrid_y, lookup_x, lookup_y
%                             in the local foder with "Fitting".
%
%              angles_flag   - if angles_flag == 0, the input angular data
%                             interpreted as they are in dacs (laser steps).
%                           - elseif angles_flag == 1, the input angular
%                             data interpreted as they are in optical
%                             radians.
%            fitting_flag   - if fitting_flag == 0, dacs Fitting Interpolation
%                             (non-linearity correction) is disabled.
%                             if fitting_flag == 1, it is enabled.


%   Output:   outstruct - a structure containing OKflag, and an output array (n x 5) 
%                         with reversed non-Linearity correction applied
%                         (if if fitting_flag = 1) - tar_HV_arr,
%                          and a cell array (n x 1) label_string containing
%                         targets labels strings.
%                         tar_HV_arr format:
%                         X, Y, Z, angleH, angleV).
%                         X, Y, Z - nominal targets coordinates in the tool
%                         frame (inches).
%                         angleH, angleV - Emulated beam steering angles in dacs or 
%                         optical radians depending on angles_flag.


%***********************************************************************

% Author:   A. Savikovsky,  Dec-12-2025
% Revised:

%************************************************************************

% Read the two-dimensional fitting lookup group files

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

%fitting file names:

mesgrid_x_name = strcat(fitfolder_name, '\', 'meshgrid_x.txt');
mesgrid_y_name = strcat(fitfolder_name, '\', 'meshgrid_y.txt');
lookup_x_name  = strcat(fitfolder_name, '\', 'lookup_x.txt');
lookup_y_name  = strcat(fitfolder_name, '\', 'lookup_y.txt');

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

if fitting_flag == 1

% reading fitting files:

   meshgrid_x_struct = rd_dlm_a(mesgrid_x_name); 

   if meshgrid_x_struct.OKflag == 0 % fatal error
       outstruct.OKflag = 0; % error
       outstruct.error_str = ['Failed to open the file: ' mesgrid_x_name ];
       % fprintf('\n');
       % fprintf('FILE ERROR: %s\n\n',outstruct. error_str);
       outstruct.erhandle = msgbox(outstruct.error_str, 'File Error', 'error', 'modal');
       return 
   end

   meshgrid_x = meshgrid_x_struct.arr; % square array
   msx1 = size(meshgrid_x,1);
   msx2 = size(meshgrid_x,2);

   if msx1 ~= msx2
      outstruct.OKflag = 0; % error
      outstruct.error_str = 'Error: meshgrid_x array is not square';
      % fprintf('\n');
      % fprintf('DATA ERROR: %s\n\n', outstruct.error_str);
      outstruct.erhandle = msgbox(outstruct.error_str, 'Data Error', 'error', 'modal');
      return 
   end 

   %*************************************************************************

   meshgrid_y_struct = rd_dlm_a(mesgrid_y_name); 

   if meshgrid_y_struct.OKflag == 0 % fatal error
      outstruct.OKflag = 0; % error
      outstruct.error_str = ['Failed to open the file: ' mesgrid_y_name ];
      % fprintf('\n');
      % fprintf('FILE ERROR: %s\n\n', outstruct.error_str);
      outstruct.erhandle = msgbox(outstruct.error_str, 'File Error', 'error', 'modal');
      return 
   end

   meshgrid_y = meshgrid_y_struct.arr; % square array 
   msy1 = size(meshgrid_y,1);
   msy2 = size(meshgrid_y,2);

   if msy1 ~= msy2
      outstruct.OKflag = 0; % error
      outstruct.error_str = 'Error: meshgrid_y array is not square';
      % fprintf('\n');
      % fprintf('DATA ERROR: %s\n\n', outstruct.error_str);
      outstruct.erhandle = msgbox(outstruct.error_str, 'Data Error', 'error', 'modal');
      return 
   end 

   %*************************************************************************

   lookup_x_struct = rd_dlm_a(lookup_x_name); 

   if lookup_x_struct.OKflag == 0 % fatal error
      outstruct.OKflag = 0; % error
      outstruct.error_str = ['Failed to open the file: ' lookup_x_name ];
      % fprintf('\n');
      % fprintf('FILE ERROR: %s\n\n', outstruct.error_str);
      outstruct.erhandle = msgbox(outstruct.outstruct.error_str, 'File Error', 'error', 'modal');
      return 
   end

   lookup_x = lookup_x_struct.arr; % square array, actually it is Delta H
   lkx1 = size(lookup_x,1);
   lkx2 = size(lookup_x,2);

   if lkx1 ~= lkx2
      outstruct.OKflag = 0; % error
      outstruct.error_str = 'Error: lookup_x array is not square';
      % fprintf('\n');
      % fprintf('DATA ERROR: %s\n\n', outstruct.error_str);
      outstruct.erhandle = msgbox(outstruct.error_str, 'Data Error', 'error', 'modal');
      return 
   end 

   %*************************************************************************

   lookup_y_struct = rd_dlm_a(lookup_y_name); 

   if lookup_y_struct.OKflag == 0 % fatal error
      outstruct.OKflag = 0; % error
      outstruct.error_str = ['Failed to open the file: ' lookup_y_name ];
      % fprintf('\n');
      % fprintf('FILE ERROR: %s\n\n', outstruct.error_str);
      outstruct.erhandle = msgbox(outstruct.error_str, 'File Error', 'error', 'modal');
      return 
   end

   lookup_y = lookup_y_struct.arr; % square array, actually it is Delta V
   lky1 = size(lookup_y,1);
   lky2 = size(lookup_y,2);

   if lky1 ~= lky2
      outstruct.OKflag = 0; % error
      outstruct.OKflag = 0; % errorerror_str = 'Error: lookup_y array is not square';
      % fprintf('\n');
      % fprintf('DATA ERROR: %s\n\n', outstruct.error_str);
      outstruct.erhandle = msgbox(outstruct.error_str, 'Data Error', 'error', 'modal');
      return 
   end 

   %*************************************************************************

   if ~isequal(size(meshgrid_x), size(meshgrid_y), size(lookup_x), size(lookup_x))
    
      outstruct.OKflag = 0; % error
      outstruct.error_str = 'Error: lookup arrays do not have the same dimensions';
      % fprintf('\n');
      % fprintf('DATA ERROR: %s\n\n', outstruct.error_str);
      outstruct.erhandle = msgbox(outstruct.error_str, 'Data Error', 'error', 'modal');
      return 
   end

end % if fitting_flag

%#######################################################################

% Read the targets data file:

target_struct = rd_targets_shortformat(targets_name);

if target_struct.OKflag == 0 
   outstruct.OKflag = 0; % error 
   outstruct.error_str = target_struct.error_str;
   outstruct.erhandle = target_struct.erhandle;
   return 
end

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

% Column Vectors: (emulated or measured angles)

Hraw = target_struct.tar_arr(:,4);
Vraw = target_struct.tar_arr(:,5);

if angles_flag == 1
    % convert optical radians to dacs (doubles):
    Hsteer_dacs = Hraw*180*32767/2/15/pi;
    Vsteer_dacs = Vraw*180*32767/2/15/pi;
elseif (angles_flag == 0) && (fitting_flag == 0)
    Hsteer_dacs = Hraw;
    Vsteer_dacs = Vraw;
elseif (angles_flag == 0) && (fitting_flag == 1)

    % Applying the inversed non-linearity correction by applying a fitting lookup 
    % Perform 2D interpolation (vectorized usage):

    Hsteer_dacs = Hraw - interp2(meshgrid_x, meshgrid_y, ...
                         lookup_x, Hraw, Vraw, 'linear');
    Vsteer_dacs = Vraw - interp2(meshgrid_x, meshgrid_y, ...
                         lookup_y, Hraw, Vraw, 'linear');

else
    % wrong flag values set:

   outstruct.OKflag = 0;
   outstruct.error_str = 'Wrong Flags for angles/fitting entered!';
   outstruct.erhandle = msgbox(outstruct.error_str, 'Data Error', 'error', 'modal');
   return
end

% Convert corrected dacs (and, for commonality, other variants too) to
% optical radians.  It will be used later for discrepancy computation.

Hsteer_rads = Hsteer_dacs*2*15*pi/180/32767;
Vsteer_rads = Vsteer_dacs*2*15*pi/180/32767;

% Outputs:

outstruct.xyz = target_struct.tar_arr(:,1:3);
outstruct.Hsteer_dacs = Hsteer_dacs;
outstruct.Vsteer_dacs = Vsteer_dacs;
outstruct.Hsteer_rads = Hsteer_rads;
outstruct.Vsteer_rads = Vsteer_rads;

outstruct.label_string = target_struct.label_string; % (n x 1) cell array
outstruct.numtargets = target_struct.numtargets;

outstruct.OKflag = 1;

end