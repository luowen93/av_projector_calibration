% run_lr_regcheck.m - Run registration_check on LEFT and RIGHT scans
% Uses model parameters and fitting files from data/16567/
% Results saved to Proj_Sim_Result/Data_16567/{left,right}/

proj_root = 'C:/Users/owen_/Documents/aligned-vision/av_projector_matlab';
ps_root = 'C:/Users/owen_/Downloads/ProjectionSimulation_Dec_25/ProjectionSimulation_Dec_25';
cd(ps_root);

data_dir = fullfile(proj_root, 'data', '16567');
input_dir = fullfile(ps_root, 'Sim_Data', 'RegistrationCheck_Input');
output_dir = fullfile(ps_root, 'Sim_Data', 'RegistrationCheck_Output');
fit_dir = fullfile(input_dir, 'Reg_Fitting');
result_base = fullfile(ps_root, 'Proj_Sim_Result', 'Data_16567');

% Create result folder structure
if ~exist(result_base, 'dir'), mkdir(result_base); end

%% Copy model parameters (same for both scans)
copyfile(fullfile(data_dir, 'modelparameters_solved.txt'), ...
         fullfile(input_dir, 'reg_modelparameters.txt'));
fprintf('Copied reg_modelparameters.txt from data/16567/\n');

%% Copy fitting files from Solved_Fitting/
src_fit = fullfile(data_dir, 'Solved_Fitting');
copyfile(fullfile(src_fit, 'lookup_x.txt'), fullfile(fit_dir, 'lookup_x.txt'));
copyfile(fullfile(src_fit, 'lookup_y.txt'), fullfile(fit_dir, 'lookup_y.txt'));
copyfile(fullfile(src_fit, 'meshgrid_x.txt'), fullfile(fit_dir, 'meshgrid_x.txt'));
copyfile(fullfile(src_fit, 'meshgrid_y.txt'), fullfile(fit_dir, 'meshgrid_y.txt'));
fprintf('Copied fitting files from data/16567/Solved_Fitting/\n');

%% Write transform_init.txt (same for both)
fid = fopen(fullfile(input_dir, 'transform_init.txt'), 'w');
fprintf(fid, '+1.0000000000   +0.0000000000   +0.0000000000  \n');
fprintf(fid, '-0.0000000000   +1.0000000000   +0.0000000000  \n');
fprintf(fid, '+0.0000000000   -0.0000000000   +1.0000000000  \n');
fprintf(fid, '-7.0000000000   +0.0000000000   -120.0000000000\n');
fclose(fid);
fprintf('Wrote transform_init.txt\n');

%% Patch registration_check.m once (restore at end)
rc_file = fullfile(ps_root, 'registration_check.m');
rc_text = fileread(rc_file);
rc_backup = [rc_file '.bak'];
copyfile(rc_file, rc_backup);

% We'll set the note dynamically via a global variable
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

%% Define scans to process
scans = struct( ...
    'name', {'left', 'right'}, ...
    'file', {fullfile(data_dir, 'left_scannedFounddacs.txt'), ...
             fullfile(data_dir, 'right_scannedFounddacs.txt')}, ...
    'case_name', {'Data_16567_LEFT', 'Data_16567_RIGHT'}, ...
    'note', {'Data_16567 left scan unit 16567', ...
             'Data_16567 right scan unit 16567'} ...
);

global REGCHECK_NOTE;

for s = 1:length(scans)
    scan = scans(s);
    fprintf('============================================================\n');
    fprintf('  Processing %s scan: %s\n', upper(scan.name), scan.case_name);
    fprintf('============================================================\n\n');

    %% Convert scan file to targets.txt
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

    %% Write emulator_note.txt
    fid = fopen(fullfile(input_dir, 'emulator_note.txt'), 'w');
    fprintf(fid, '%s\n', scan.note);
    fclose(fid);

    %% Set note and run
    REGCHECK_NOTE = [scan.case_name ' batch run'];
    fprintf('\n--- Running registration_check(''%s'') ---\n\n', scan.case_name);
    try
        result = registration_check(scan.case_name);
        fprintf('\n--- %s COMPLETE ---\n', scan.case_name);
        if isfield(result, 'OKflag')
            fprintf('OKflag = %d\n', result.OKflag);
        end
    catch ME
        fprintf('\nERROR in %s: %s\n', scan.case_name, ME.message);
        for k = 1:length(ME.stack)
            fprintf('  %s (line %d)\n', ME.stack(k).name, ME.stack(k).line);
        end
    end

    %% Copy results to subfolder
    dest = fullfile(result_base, scan.name);
    if ~exist(dest, 'dir'), mkdir(dest); end

    % Copy from RegistrationCheck_Output
    out_files = dir(fullfile(output_dir, '*'));
    for f = 1:length(out_files)
        if ~out_files(f).isdir
            copyfile(fullfile(output_dir, out_files(f).name), ...
                     fullfile(dest, out_files(f).name));
        end
    end

    % Also copy from Proj_Sim_Result case folder if it exists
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
end

%% Restore original registration_check.m
copyfile(rc_backup, rc_file);
delete(rc_backup);
fprintf('\nRestored original registration_check.m\n');

%% Summary
fprintf('\n============================================================\n');
fprintf('  ALL DONE - Results in:\n');
fprintf('    %s/left/\n', result_base);
fprintf('    %s/right/\n', result_base);
fprintf('============================================================\n');
