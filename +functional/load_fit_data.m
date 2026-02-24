function fit_data = load_fit_data(fitfolder_name)
% LOAD_FIT_DATA - Build fitting lookup-table struct from folder of text files
%
% Usage:
%   fit_data = functional.load_fit_data('./Fitting/');
%   [R, T, err, flag] = functional.register_lsq(dacs, world_pts, params_vec, 1e-6, ...
%       'FitData', fit_data);
%
% Expected files in fitfolder_name:
%   meshgrid_x.txt, meshgrid_y.txt, lookup_x.txt, lookup_y.txt

fit_data.meshgrid_x = utils.rd_dlm_a(fullfile(fitfolder_name, 'meshgrid_x.txt')).arr;
fit_data.meshgrid_y = utils.rd_dlm_a(fullfile(fitfolder_name, 'meshgrid_y.txt')).arr;
fit_data.lookup_x   = utils.rd_dlm_a(fullfile(fitfolder_name, 'lookup_x.txt')).arr;
fit_data.lookup_y   = utils.rd_dlm_a(fullfile(fitfolder_name, 'lookup_y.txt')).arr;

end
