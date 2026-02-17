function corrected_dacs = apply_fit(dacs, fitfolder_name)
% inverse_fit.m - applies a reverse linearity fitting correction
%
%   Inputs:    dacs - a n x 2 array of raw dac values [H, V]
%              fitfolder_name - a name of a folder that contains
%                              the personal lookup fitting files for a
%                              given calibrated projector:
%                              meshgrid_x.txt;
%                              meshgrid_y.txt;
%                              lookup_x.txt;
%                              lookup_y.txt
%
%   Output:   corrected_dacs - a n x 2 array of corrected dac values [H, V] (floating-point).

% Read the two-dimensional fitting lookup group files
mesgrid_x_name = fullfile(fitfolder_name, 'meshgrid_x.txt');
mesgrid_y_name = fullfile(fitfolder_name, 'meshgrid_y.txt');
lookup_x_name  = fullfile(fitfolder_name, 'lookup_x.txt');
lookup_y_name  = fullfile(fitfolder_name, 'lookup_y.txt');

% reading fitting files:
meshgrid_x_struct = utils.rd_dlm_a(mesgrid_x_name);

if meshgrid_x_struct.OKflag == 0 % fatal error
    error('Failed to open the file: %s', mesgrid_x_name);
end
meshgrid_x = meshgrid_x_struct.arr;

meshgrid_y_struct = utils.rd_dlm_a(mesgrid_y_name);
if meshgrid_y_struct.OKflag == 0 % fatal error
    error('Failed to open the file: %s', mesgrid_y_name);
end
meshgrid_y = meshgrid_y_struct.arr;

lookup_x_struct = utils.rd_dlm_a(lookup_x_name);
if lookup_x_struct.OKflag == 0 % fatal error
    error('Failed to open the file: %s', lookup_x_name);
end
lookup_x = lookup_x_struct.arr;

lookup_y_struct = utils.rd_dlm_a(lookup_y_name);
if lookup_y_struct.OKflag == 0 % fatal error
    error('Failed to open the file: %s', lookup_y_name);
end
lookup_y = lookup_y_struct.arr;

if ~isequal(size(meshgrid_x), size(meshgrid_y), size(lookup_x), size(lookup_y))
    error('Error: lookup arrays do not have the same dimensions');
end

Hmeas_raw_commamd_dacs = dacs(:,1);
Vmeas_raw_commamd_dacs = dacs(:,2);

Hmeas_steer_dacs = Hmeas_raw_commamd_dacs + interp2(meshgrid_x, meshgrid_y, ...
    lookup_x, Hmeas_raw_commamd_dacs, Vmeas_raw_commamd_dacs, 'linear');
Vmeas_steer_dacs = Vmeas_raw_commamd_dacs + interp2(meshgrid_x, meshgrid_y, ...
    lookup_y,Hmeas_raw_commamd_dacs, Vmeas_raw_commamd_dacs, 'linear');

corrected_dacs = [Hmeas_steer_dacs, Vmeas_steer_dacs];

end
