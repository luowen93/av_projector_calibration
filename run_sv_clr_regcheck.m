% run_sv_clr_regcheck.m - Set up and run registration_check for SV-CLR_16567
% Copies model params, fitting files, and center scan targets into
% RegistrationCheck_Input, then runs registration_check('SV_CLR_16567').

proj_root = 'C:/Users/owen_/Documents/aligned-vision/av_projector_matlab';
ps_root = 'C:/Users/owen_/Downloads/ProjectionSimulation_Dec_25/ProjectionSimulation_Dec_25';
cd(ps_root);

input_dir = fullfile(ps_root, 'Sim_Data', 'RegistrationCheck_Input');
fit_dir = fullfile(input_dir, 'Reg_Fitting');
sv_dir = fullfile(proj_root, 'outputs', 'SV-CLR_16567');

%% 1. Copy model parameters
copyfile(fullfile(sv_dir, 'modelparameters_solved.txt'), ...
         fullfile(input_dir, 'reg_modelparameters.txt'));
fprintf('Copied reg_modelparameters.txt\n');

%% 2. Copy fitting files
copyfile(fullfile(sv_dir, 'lookup_x.txt'), fullfile(fit_dir, 'lookup_x.txt'));
copyfile(fullfile(sv_dir, 'lookup_y.txt'), fullfile(fit_dir, 'lookup_y.txt'));
copyfile(fullfile(sv_dir, 'meshgrid_x.txt'), fullfile(fit_dir, 'meshgrid_x.txt'));
copyfile(fullfile(sv_dir, 'meshgrid_y.txt'), fullfile(fit_dir, 'meshgrid_y.txt'));
fprintf('Copied fitting files to Reg_Fitting/\n');

%% 3. Convert center scan to targets.txt short format
% Input format: RAW_X: val  RAW_Y: val  X: val  Y: val  Z: val TARGET: TGT_N
% Output format: Label  X  Y  Z  dacH  dacV
scan_file = fullfile(proj_root, 'data', '16567', 'center_scannedFounddacs.txt');
raw_text = fileread(scan_file);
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
fprintf('Wrote targets.txt (%d targets)\n', count);

%% 4. Create transform_init.txt (identity rotation + approximate translation)
fid = fopen(fullfile(input_dir, 'transform_init.txt'), 'w');
fprintf(fid, '+1.0000000000   +0.0000000000   +0.0000000000  \n');
fprintf(fid, '-0.0000000000   +1.0000000000   +0.0000000000  \n');
fprintf(fid, '+0.0000000000   -0.0000000000   +1.0000000000  \n');
fprintf(fid, '-7.0000000000   +0.0000000000   -120.0000000000\n');
fclose(fid);
fprintf('Wrote transform_init.txt\n');

%% 5. Write emulator_note.txt
fid = fopen(fullfile(input_dir, 'emulator_note.txt'), 'w');
fprintf(fid, 'SV-CLR_16567 center scan unit 16567\n');
fclose(fid);
fprintf('Wrote emulator_note.txt\n');

%% 6. Temporarily patch registration_check.m to skip interactive input()
rc_file = fullfile(ps_root, 'registration_check.m');
rc_text = fileread(rc_file);
rc_backup = [rc_file '.bak'];
copyfile(rc_file, rc_backup);

% Replace the input() call with a fixed string
rc_patched = strrep(rc_text, ...
    "rsp = input('Enter your RegistrationCheck Note string: ', 's');", ...
    "rsp = 'SV-CLR_16567 batch run';");

% Replace MEX calls with pure MATLAB equivalents (MEX may not load on this system)
rc_patched = strrep(rc_patched, ...
    'functional_register_mex(dacs, xyz_t, modelparams_vec, errorthres, 500)', ...
    'functional.register(dacs, xyz_t, modelparams_vec, errorthres, 500)');
rc_patched = strrep(rc_patched, ...
    'functional_solve_projection_mex(params, points, 3, false)', ...
    'functional.solve_projection(params, points, 3, false)');

fid = fopen(rc_file, 'w');
fwrite(fid, rc_patched);
fclose(fid);
fprintf('Patched registration_check.m (input() bypassed, MEX replaced with pure MATLAB)\n');

%% 7. Run registration_check
fprintf('\n========== RUNNING REGISTRATION CHECK ==========\n\n');
try
    result = registration_check('SV_CLR_16567');
    fprintf('\n========== REGISTRATION CHECK COMPLETE ==========\n');
    if isfield(result, 'OKflag')
        fprintf('OKflag = %d\n', result.OKflag);
    end
catch ME
    fprintf('\nERROR: %s\n', ME.message);
    fprintf('Stack:\n');
    for k = 1:length(ME.stack)
        fprintf('  %s (line %d)\n', ME.stack(k).name, ME.stack(k).line);
    end
end

%% 8. Restore original registration_check.m
copyfile(rc_backup, rc_file);
delete(rc_backup);
fprintf('\nRestored original registration_check.m\n');
