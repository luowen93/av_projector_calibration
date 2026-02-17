% run_arkdirslope_regcheck.m - Registration check for arkdirslope calibrations
% Runs MV-CLR-arkdirslope and SV-CLR-arkdirslope on left & right scans

proj_root = 'C:/Users/owen_/Documents/aligned-vision/av_projector_matlab';
ps_root = 'C:/Users/owen_/Downloads/ProjectionSimulation_Dec_25/ProjectionSimulation_Dec_25';
cd(ps_root);

input_dir = fullfile(ps_root, 'Sim_Data', 'RegistrationCheck_Input');
output_dir = fullfile(ps_root, 'Sim_Data', 'RegistrationCheck_Output');
fit_dir = fullfile(input_dir, 'Reg_Fitting');

%% Patch registration_check.m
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

%% Write transform_init.txt
fid = fopen(fullfile(input_dir, 'transform_init.txt'), 'w');
fprintf(fid, '+1.0000000000   +0.0000000000   +0.0000000000  \n');
fprintf(fid, '-0.0000000000   +1.0000000000   +0.0000000000  \n');
fprintf(fid, '+0.0000000000   -0.0000000000   +1.0000000000  \n');
fprintf(fid, '-7.0000000000   +0.0000000000   -120.0000000000\n');
fclose(fid);

%% Define calibrations and scans
calibrations = struct( ...
    'name', {'MV-CLR-arkdirslope_16567', 'SV-CLR-arkdirslope_16567'}, ...
    'dir', {fullfile(proj_root, 'outputs', 'MV-CLR-arkdirslope_16567'), ...
            fullfile(proj_root, 'outputs', 'SV-CLR-arkdirslope_16567')} ...
);

scans = struct( ...
    'name', {'left', 'right'}, ...
    'file', {fullfile(proj_root, 'data', '16567', 'left_scannedFounddacs.txt'), ...
             fullfile(proj_root, 'data', '16567', 'right_scannedFounddacs.txt')} ...
);

global REGCHECK_NOTE;
summary = {};

for ci = 1:length(calibrations)
    cal = calibrations(ci);

    % Copy model parameters
    copyfile(fullfile(cal.dir, 'modelparameters_solved.txt'), ...
             fullfile(input_dir, 'reg_modelparameters.txt'));
    % Copy fitting files
    copyfile(fullfile(cal.dir, 'lookup_x.txt'), fullfile(fit_dir, 'lookup_x.txt'));
    copyfile(fullfile(cal.dir, 'lookup_y.txt'), fullfile(fit_dir, 'lookup_y.txt'));
    copyfile(fullfile(cal.dir, 'meshgrid_x.txt'), fullfile(fit_dir, 'meshgrid_x.txt'));
    copyfile(fullfile(cal.dir, 'meshgrid_y.txt'), fullfile(fit_dir, 'meshgrid_y.txt'));

    for si = 1:length(scans)
        scan = scans(si);
        case_name = sprintf('%s_%s', strrep(cal.name, '-', '_'), upper(scan.name));
        case_name = strrep(case_name, '.', '_');

        % Convert scan to targets.txt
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
            fprintf(fid_out, '%s     %+.5f  %+.5f   %+.5f     %.3f    %.3f\n', ...
                t{6}, str2double(t{3}), str2double(t{4}), str2double(t{5}), ...
                str2double(t{1}), str2double(t{2}));
            count = count + 1;
        end
        fclose(fid_out);

        fid = fopen(fullfile(input_dir, 'emulator_note.txt'), 'w');
        fprintf(fid, '%s %s scan\n', cal.name, scan.name);
        fclose(fid);

        REGCHECK_NOTE = [case_name ' batch run'];
        fprintf('--- %s / %s ---\n', cal.name, scan.name);
        try
            result = registration_check(case_name);
        catch ME
            fprintf('ERROR: %s\n', ME.message);
        end

        % Copy results
        dest = fullfile(ps_root, 'Proj_Sim_Result', cal.name, scan.name);
        if ~exist(dest, 'dir'), mkdir(dest); end
        out_files = dir(fullfile(output_dir, '*'));
        for f = 1:length(out_files)
            if ~out_files(f).isdir
                copyfile(fullfile(output_dir, out_files(f).name), fullfile(dest, out_files(f).name));
            end
        end

        rpt_file = fullfile(dest, 'RegistrationCheck_report.txt');
        if exist(rpt_file, 'file')
            rpt = fileread(rpt_file);
            rms_tok = regexp(rpt, 'RMS of Total Discrepancies is ([\d\.]+)', 'tokens');
            max_tok = regexp(rpt, 'Max Total discrepancy of ([\d\.]+)', 'tokens');
            if ~isempty(rms_tok) && ~isempty(max_tok)
                summary{end+1} = sprintf('%-35s %-6s  RMS=%-10s  Max=%s inches', ...
                    cal.name, scan.name, rms_tok{1}{1}, max_tok{1}{1});
            end
        end
        fprintf('\n');
    end
end

%% Restore
copyfile(rc_backup, rc_file);
delete(rc_backup);

fprintf('================================================================\n');
fprintf('  SUMMARY\n');
fprintf('================================================================\n');
for i = 1:length(summary)
    fprintf('  %s\n', summary{i});
end
fprintf('================================================================\n');
