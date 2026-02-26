% export_results.m - Export MV-CLR and SV-center solved params + fitting files
[script_dir, ~, ~] = fileparts(mfilename('fullpath'));
proj_root = fullfile(script_dir, '..', '..');
addpath(proj_root);
cd(proj_root);

load(fullfile(script_dir, 'multiview_experiment_results.mat'));

% Parameter names (matching modelparameters_solved.txt format)
param_names = {
    'LaserInputRayThetaRadians'
    'LaserInputRayPhiRadians'
    'LaserInputRayXMM'
    'LaserInputRayYMM'
    'LaserInputRayZMM'
    'XGalvoAxisThetaRadians'
    'XGalvoAxisPhiRadians'
    'XGalvoAxisPointX'
    'XGalvoAxisPointY'
    'XGalvoAxisPointZ'
    'YGalvoAxisThetaRadians'
    'YGalvoAxisPhiRadians'
    'YGalvoAxisPointX'
    'YGalvoAxisPointZ'
    'XMirrorNormalThetaRadians'
    'XMirrorNormalPhiRadians'
    'XMirrorNormalPointX'
    'XMirrorNormalPointY'
    'XMirrorNormalPointZ'
    'YMirrorNormalThetaRadians'
    'YMirrorNormalPhiRadians'
    'YMirrorNormalPhiRadians'
    'YMirrorNormalPointX'
    'YMirrorNormalPointY'
    'YMirrorNormalPointZ'
    'XGalvoRadiansPerCount'
    'YGalvoRadiansPerCount'
    'WindowIndexOfRefraction'
    'WindowThicknessInches'
    'WindowFace1NormalPointZInches'
    'WindowNormalThetaRadians'
    'WindowNormalPhiRadians'
    'WindowNormalPointX'
    'WindowNormalPointY'
    'WindowNormalPointZ'
    'XCubicFitP1'
    'XCubicFitP2'
    'XCubicFitP3'
    'YCubicFitP1'
    'YCubicFitP2'
    'YCubicFitP3'
};

% Load meshgrids (same for all)
fit_folder = 'data/16567/Solved_Fitting';
meshgrid_x = utils.rd_dlm_a(fullfile(fit_folder, 'meshgrid_x.txt')).arr;
meshgrid_y = utils.rd_dlm_a(fullfile(fit_folder, 'meshgrid_y.txt')).arr;

% Export MV-CLR-arkdir (experiment 1)
out_dir = fullfile('outputs', 'MV-CLR_16567');
if ~exist(out_dir, 'dir'), mkdir(out_dir); end
export_one(1, out_dir, cal_params, cal_lookup_x, cal_lookup_y, ...
    meshgrid_x, meshgrid_y, param_names, experiments);

% Export SV-center-arkdir (experiment 11)
out_dir = fullfile('outputs', 'SV-CLR_16567');
if ~exist(out_dir, 'dir'), mkdir(out_dir); end
export_one(11, out_dir, cal_params, cal_lookup_x, cal_lookup_y, ...
    meshgrid_x, meshgrid_y, param_names, experiments);

fprintf('\nDone.\n');


function export_one(idx, out_dir, cal_params, cal_lookup_x, cal_lookup_y, ...
    meshgrid_x, meshgrid_y, param_names, experiments)
    fprintf('Exporting %s to %s\n', experiments(idx).name, out_dir);
    p = cal_params{idx};
    lx = cal_lookup_x{idx};
    ly = cal_lookup_y{idx};

    % Write model parameters
    fid = fopen(fullfile(out_dir, 'modelparameters_solved.txt'), 'w');
    for i = 1:41
        fprintf(fid, '%s %.10f\n', param_names{i}, p(i));
    end
    fclose(fid);
    fprintf('  Wrote modelparameters_solved.txt\n');

    % Write lookup tables
    dlmwrite(fullfile(out_dir, 'lookup_x.txt'), lx, 'delimiter', '\t', 'precision', '%.10f');
    dlmwrite(fullfile(out_dir, 'lookup_y.txt'), ly, 'delimiter', '\t', 'precision', '%.10f');
    fprintf('  Wrote lookup_x.txt, lookup_y.txt\n');

    % Write meshgrids
    dlmwrite(fullfile(out_dir, 'meshgrid_x.txt'), meshgrid_x, 'delimiter', '\t', 'precision', '%.10f');
    dlmwrite(fullfile(out_dir, 'meshgrid_y.txt'), meshgrid_y, 'delimiter', '\t', 'precision', '%.10f');
    fprintf('  Wrote meshgrid_x.txt, meshgrid_y.txt\n');
end
