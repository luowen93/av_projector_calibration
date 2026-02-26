% run_new_solver.m - Solve from ST Nominal (correct YGalvo PtY=10.15),
% save results to data/16567/new_solver/, then run registration check.

clear; clc; close all;

ps_root = fileparts(fileparts(mfilename('fullpath')));
cd(ps_root);

%% ========================================================================
%  PART 1: Run iter_lin from ST Nominal
%  ========================================================================

data_dir = 'data/16567';
fit_dir  = fullfile(data_dir, 'Solved_Fitting');
center_file = fullfile(data_dir, 'center_scannedFounddacs.txt');
params_file = fullfile(data_dir, 'SHORTTHROW NOMINAL modelparameters.txt');
e = 0.38;

fprintf('Loading ST Nominal parameters...\n');
params_raw = readmatrix(params_file);
init_params = params_raw(1:41, 2)';
fprintf('  param(14) = %.6f (YGalvo PtY)\n\n', init_params(14));

meshgrid_x = readmatrix(fullfile(fit_dir, 'meshgrid_x.txt'));
meshgrid_y = readmatrix(fullfile(fit_dir, 'meshgrid_y.txt'));

tar_center = get_targets_fd_nofitting(center_file);
target_array = [tar_center.xyz, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs];

smooth_opts = struct();
smooth_opts.fit_method = 'loess1d2d';
smooth_opts.span_phase1 = 0.30;
smooth_opts.span_phase2 = 0.15;
smooth_opts.phase2_start = 16;
smooth_opts.method = 'quadratic';
smooth_opts.loess2d_span = 0.10;

fprintf('Running iter_lin (loess1d2d, 20 cycles, 7 vars)...\n\n');
lin_struct = iter_lin(1, 7, 20, target_array, ...
    meshgrid_x, meshgrid_y, zeros(size(meshgrid_x)), zeros(size(meshgrid_y)), ...
    init_params, smooth_opts);

if lin_struct.OKflag == 0
    error('iter_lin FAILED: %s', lin_struct.error_str);
end

params_solved = lin_struct.final_modelparams_vec;
lookup_x_solved = lin_struct.lookup_x;
lookup_y_solved = lin_struct.lookup_y;

fprintf('\nSolve complete.\n');
fprintf('Solved param(14) = %.6f\n\n', params_solved(14));

%% ========================================================================
%  PART 2: Save results to data/16567/new_solver/
%  ========================================================================

out_dir = fullfile(data_dir, 'new_solver');
out_fit = fullfile(out_dir, 'Solved_Fitting');
if ~exist(out_fit, 'dir'), mkdir(out_fit); end

% Write modelparameters_solved.txt with correct labels from ST Nominal
labels = {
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
    'YGalvoAxisPointY'
    'YGalvoAxisPointZ'
    'XMirrorNormalThetaRadians'
    'XMirrorNormalPhiRadians'
    'XMirrorNormalPointX'
    'XMirrorNormalPointY'
    'XMirrorNormalPointZ'
    'YMirrorNormalThetaRadians'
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

fid = fopen(fullfile(out_dir, 'modelparameters_solved.txt'), 'w');
for i = 1:41
    fprintf(fid, '%s %.10f\n', labels{i}, params_solved(i));
end
fclose(fid);
fprintf('Saved: %s/modelparameters_solved.txt\n', out_dir);

% Save fitting lookup tables
dlmwrite(fullfile(out_fit, 'lookup_x.txt'), lookup_x_solved, 'delimiter', '\t', 'precision', '%.10f');
dlmwrite(fullfile(out_fit, 'lookup_y.txt'), lookup_y_solved, 'delimiter', '\t', 'precision', '%.10f');
copyfile(fullfile(fit_dir, 'meshgrid_x.txt'), fullfile(out_fit, 'meshgrid_x.txt'));
copyfile(fullfile(fit_dir, 'meshgrid_y.txt'), fullfile(out_fit, 'meshgrid_y.txt'));
fprintf('Saved fitting files to: %s/\n\n', out_fit);

%% ========================================================================
%  PART 3: Registration check on left and right scans
%  ========================================================================

left_file  = fullfile(data_dir, 'left_scannedFounddacs.txt');
right_file = fullfile(data_dir, 'right_scannedFounddacs.txt');

input_dir  = fullfile(ps_root, 'Sim_Data', 'RegistrationCheck_Input');
output_dir = fullfile(ps_root, 'Sim_Data', 'RegistrationCheck_Output');
reg_fit_dir = fullfile(input_dir, 'Reg_Fitting');
result_base = fullfile(ps_root, 'Proj_Sim_Result', 'new_solver_16567');
if ~exist(result_base, 'dir'), mkdir(result_base); end

% Copy new solver params into RegistrationCheck_Input
copyfile(fullfile(out_dir, 'modelparameters_solved.txt'), ...
         fullfile(input_dir, 'reg_modelparameters.txt'));
copyfile(fullfile(out_fit, 'lookup_x.txt'), fullfile(reg_fit_dir, 'lookup_x.txt'));
copyfile(fullfile(out_fit, 'lookup_y.txt'), fullfile(reg_fit_dir, 'lookup_y.txt'));
copyfile(fullfile(out_fit, 'meshgrid_x.txt'), fullfile(reg_fit_dir, 'meshgrid_x.txt'));
copyfile(fullfile(out_fit, 'meshgrid_y.txt'), fullfile(reg_fit_dir, 'meshgrid_y.txt'));
fprintf('Copied new solver outputs to RegistrationCheck_Input\n');

% Write transform_init.txt
fid = fopen(fullfile(input_dir, 'transform_init.txt'), 'w');
fprintf(fid, '+1.0000000000   +0.0000000000   +0.0000000000  \n');
fprintf(fid, '-0.0000000000   +1.0000000000   +0.0000000000  \n');
fprintf(fid, '+0.0000000000   -0.0000000000   +1.0000000000  \n');
fprintf(fid, '-7.0000000000   +0.0000000000   -120.0000000000\n');
fclose(fid);

% Patch registration_check.m
rc_file = fullfile(ps_root, 'registration_check.m');
rc_text = fileread(rc_file);
rc_backup = [rc_file '.bak'];
copyfile(rc_file, rc_backup);

rc_patched = strrep(rc_text, ...
    "rsp = input('Enter your RegistrationCheck Note string: ', 's');", ...
    "global REGCHECK_NOTE; rsp = REGCHECK_NOTE;");
rc_patched = strrep(rc_patched, ...
    'functional_register_mex(dacs, xyz_t, modelparams_vec, errorthres, 500)', ...
    'functional.register(dacs, xyz_t, modelparams_vec, errorthres, 500)');
rc_patched = strrep(rc_patched, ...
    'functional_solve_projection_mex(params, points, 3, false)', ...
    'functional.solve_projection(params, points, 3, false)');

fid = fopen(rc_file, 'w');
fwrite(fid, rc_patched);
fclose(fid);
fprintf('Patched registration_check.m\n\n');

% Define scans
scans = struct( ...
    'name', {'left', 'right'}, ...
    'file', {left_file, right_file}, ...
    'case_name', {'NewSolver_LEFT', 'NewSolver_RIGHT'}, ...
    'note', {'new_solver left scan 16567 (corrected YGalvo PtY)', ...
             'new_solver right scan 16567 (corrected YGalvo PtY)'} ...
);

global REGCHECK_NOTE;

for s = 1:length(scans)
    scan = scans(s);
    fprintf('============================================================\n');
    fprintf('  Processing %s scan: %s\n', upper(scan.name), scan.case_name);
    fprintf('============================================================\n\n');

    % Convert scan file to targets.txt
    raw_text = fileread(scan.file);
    lines = strsplit(raw_text, '\n');

    fid_out = fopen(fullfile(input_dir, 'targets.txt'), 'w');
    count = 0;
    for i = 1:length(lines)
        line = strtrim(lines{i});
        if isempty(line), continue; end
        tokens = regexp(line, ...
            'RAW_X:\s*([\-\+\d\.]+)\s+RAW_Y:\s*([\-\+\d\.]+)\s+X:\s*([\-\+\d\.]+)\s+Y:\s*([\-\+\d\.]+)\s+Z:\s*([\-\+\d\.]+)\s+TARGET:\s*TGT_(\d+)', ...
            'tokens');
        if isempty(tokens), continue; end
        t = tokens{1};
        raw_x = str2double(t{1});
        raw_y = str2double(t{2});
        x = str2double(t{3});
        y = str2double(t{4});
        z = str2double(t{5});
        label = t{6};
        fprintf(fid_out, '%s     %+.5f  %+.5f   %+.5f     %.3f    %.3f\n', ...
                label, x, y, z, raw_x, raw_y);
        count = count + 1;
    end
    fclose(fid_out);
    fprintf('Wrote targets.txt (%d targets from %s scan)\n', count, scan.name);

    % Write emulator_note.txt
    fid = fopen(fullfile(input_dir, 'emulator_note.txt'), 'w');
    fprintf(fid, '%s\n', scan.note);
    fclose(fid);

    % Run registration check
    REGCHECK_NOTE = [scan.case_name ' batch run'];
    fprintf('\n--- Running registration_check(''%s'') ---\n\n', scan.case_name);
    try
        result = registration_check(scan.case_name);
        fprintf('\n--- %s COMPLETE ---\n', scan.case_name);
    catch ME
        fprintf('\nERROR in %s: %s\n', scan.case_name, ME.message);
        for k = 1:length(ME.stack)
            fprintf('  %s (line %d)\n', ME.stack(k).name, ME.stack(k).line);
        end
    end

    % Copy results to subfolder
    dest = fullfile(result_base, scan.name);
    if ~exist(dest, 'dir'), mkdir(dest); end

    out_files = dir(fullfile(output_dir, '*'));
    for f = 1:length(out_files)
        if ~out_files(f).isdir
            copyfile(fullfile(output_dir, out_files(f).name), ...
                     fullfile(dest, out_files(f).name));
        end
    end

    proj_case_dir = fullfile(ps_root, 'Proj_Sim_Result', ['Proj_Sim_Out_' scan.case_name]);
    if exist(proj_case_dir, 'dir')
        proj_files = dir(fullfile(proj_case_dir, '*'));
        for f = 1:length(proj_files)
            if ~proj_files(f).isdir
                copyfile(fullfile(proj_case_dir, proj_files(f).name), ...
                         fullfile(dest, proj_files(f).name));
            end
        end
    end

    fprintf('Results saved to: %s\n\n', dest);
    close all;
end

%% Restore original registration_check.m
copyfile(rc_backup, rc_file);
delete(rc_backup);
fprintf('Restored original registration_check.m\n');

fprintf('\n============================================================\n');
fprintf('  ALL DONE\n');
fprintf('  Solver outputs:  %s/\n', out_dir);
fprintf('  RegCheck results: %s/{left,right}/\n', result_base);
fprintf('============================================================\n');
