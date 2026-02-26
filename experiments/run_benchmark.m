% run_benchmark.m - Benchmark all reorganized projector data using arkdirslope
%                   (5-variable) iterative linearization with loess1d2d.
%
% Writes results to benchmark.md as a summary table.
%
% Nominals:
%   LASER  side -> data/reorganized/nominals/long_throw_nominals.txt
%   VISION side -> data/reorganized/nominals/lv_nominals.txt
%
% Config: arkdirslope (5 vars), loess1d2d, Phase1=0.25, Phase2=0.20, 2D=0.15
%         e = 0.72 in (long throw galvo separation)

clear; clc; close all;

ps_root = fileparts(fileparts(mfilename('fullpath')));
cd(ps_root);

%% ========================================================================
%  CONFIGURATION
%  ========================================================================

e = 0.72;  % galvo separation (inches) - same hardware for LASER and VISION

smooth_opts = struct();
smooth_opts.fit_method   = 'loess1d2d';
smooth_opts.span_phase1  = 0.25;
smooth_opts.span_phase2  = 0.20;
smooth_opts.phase2_start = 16;
smooth_opts.method       = 'quadratic';
smooth_opts.loess2d_span = 0.15;

var_count  = 5;   % arkdirslope
num_cycles = 20;
errorthres = 1e-5;

% Meshgrid for lookup tables (101x101, full DAC range)
grid_pts = linspace(-32767, 32767, 101);
[mg_x, mg_y] = meshgrid(grid_pts, grid_pts);

% Load nominal parameter files
laser_nominals  = load_params(fullfile(ps_root, 'data', 'reorganized', 'nominals', 'long_throw_nominals.txt'));
vision_nominals = load_params(fullfile(ps_root, 'data', 'reorganized', 'nominals', 'lv_nominals.txt'));

fprintf('Loaded LASER  nominals: long_throw_nominals.txt (param14=%.4f)\n', laser_nominals(14));
fprintf('Loaded VISION nominals: lv_nominals.txt         (param14=%.4f)\n\n', vision_nominals(14));

%% ========================================================================
%  DISCOVER ALL SCAN FOLDERS
%  ========================================================================

reorg_dir = fullfile(ps_root, 'data', 'reorganized');
serial_dirs = dir(fullfile(reorg_dir, '13*'));
serial_dirs = serial_dirs([serial_dirs.isdir]);

% Build a list of jobs: each job = one calibration run
jobs = struct('serial', {}, 'test_type', {}, 'side', {}, 'scan', {}, ...
              'scan_dir', {}, 'center_file', {}, 'left_file', {}, ...
              'right_file', {}, 'val3d_files', {}, 'val3d_labels', {}, ...
              'nominals', {}, 'side_label', {});

for si = 1:length(serial_dirs)
    serial = serial_dirs(si).name;
    serial_path = fullfile(reorg_dir, serial);

    % Each serial can have AV and/or BOEING test types
    test_types = dir(serial_path);
    test_types = test_types([test_types.isdir] & ~ismember({test_types.name}, {'.', '..'}));

    for ti = 1:length(test_types)
        test_type = test_types(ti).name;
        tt_path = fullfile(serial_path, test_type);

        % Each test type can have LASER and/or VISION
        sides = dir(tt_path);
        sides = sides([sides.isdir] & ~ismember({sides.name}, {'.', '..'}));

        for sdi = 1:length(sides)
            side = sides(sdi).name;
            side_path = fullfile(tt_path, side);

            % Each side has scan_1, scan_2, etc.
            scans = dir(fullfile(side_path, 'scan_*'));
            scans = scans([scans.isdir]);

            for sci = 1:length(scans)
                scan_name = scans(sci).name;
                scan_path = fullfile(side_path, scan_name);

                % Find center file (may have prefix like "13FT_")
                center_match = dir(fullfile(scan_path, '*center_scannedFounddacs.txt'));
                if isempty(center_match)
                    fprintf('SKIP: %s/%s/%s/%s - no center scan found\n', ...
                            serial, test_type, side, scan_name);
                    continue;
                end

                % Find left/right
                left_match  = dir(fullfile(scan_path, '*left_scannedFounddacs.txt'));
                right_match = dir(fullfile(scan_path, '*right_scannedFounddacs.txt'));

                left_file  = '';
                right_file = '';
                if ~isempty(left_match)
                    left_file = fullfile(scan_path, left_match(1).name);
                end
                if ~isempty(right_match)
                    right_file = fullfile(scan_path, right_match(1).name);
                end

                % Find 3D/EI validation files
                val3d_files  = {};
                val3d_labels = {};

                % Pattern 1: 3D_scannedFounddacs.txt
                f3d = dir(fullfile(scan_path, '3D_scannedFounddacs.txt'));
                if ~isempty(f3d)
                    val3d_files{end+1}  = fullfile(scan_path, f3d(1).name);
                    val3d_labels{end+1} = '3D';
                end

                % Pattern 2: 3D_TargetDacs*.txt
                f3d_td = dir(fullfile(scan_path, '3D_TargetDacs*.txt'));
                for fi = 1:length(f3d_td)
                    val3d_files{end+1}  = fullfile(scan_path, f3d_td(fi).name);
                    val3d_labels{end+1} = strrep(f3d_td(fi).name, '.txt', '');
                end

                % Pattern 3: TargetDacsCamera.txt (EI test)
                f_ei_cam = dir(fullfile(scan_path, 'TargetDacsCamera.txt'));
                if ~isempty(f_ei_cam)
                    val3d_files{end+1}  = fullfile(scan_path, f_ei_cam(1).name);
                    val3d_labels{end+1} = 'EI_Camera';
                end

                % Pattern 4: TargetDacsLaser.txt (EI test)
                f_ei_las = dir(fullfile(scan_path, 'TargetDacsLaser.txt'));
                if ~isempty(f_ei_las)
                    val3d_files{end+1}  = fullfile(scan_path, f_ei_las(1).name);
                    val3d_labels{end+1} = 'EI_Laser';
                end

                % Select nominals
                if strcmpi(side, 'VISION')
                    nominals = vision_nominals;
                else
                    nominals = laser_nominals;
                end

                % Build job
                job.serial      = serial;
                job.test_type   = test_type;
                job.side        = upper(side);
                job.scan        = scan_name;
                job.scan_dir    = scan_path;
                job.center_file = fullfile(scan_path, center_match(1).name);
                job.left_file   = left_file;
                job.right_file  = right_file;
                job.val3d_files  = val3d_files;
                job.val3d_labels = val3d_labels;
                job.nominals    = nominals;
                job.side_label  = upper(side);

                jobs(end+1) = job; %#ok<SAGROW>
            end
        end
    end
end

fprintf('\nDiscovered %d calibration jobs.\n\n', length(jobs));

%% ========================================================================
%  RUN ALL JOBS
%  ========================================================================

results = struct('label', {}, 'serial', {}, 'test_type', {}, 'side', {}, ...
                 'scan', {}, 'center_rms', {}, 'lr_avg_rms', {}, ...
                 'left_rms', {}, 'right_rms', {}, ...
                 'val3d_rms', {}, 'val3d_label', {}, ...
                 'status', {}, 'error_msg', {});

total_jobs = length(jobs);
t_benchmark_start = tic;

for ji = 1:total_jobs
    job = jobs(ji);
    label = sprintf('%s/%s/%s/%s', job.serial, job.test_type, job.side, job.scan);

    % Progress bar
    pct = (ji-1) / total_jobs * 100;
    bar_len = 30;
    filled = round(bar_len * (ji-1) / total_jobs);
    bar_str = [repmat('#', 1, filled), repmat('-', 1, bar_len - filled)];
    if ji > 1
        elapsed = toc(t_benchmark_start);
        avg_per_job = elapsed / (ji - 1);
        eta_sec = avg_per_job * (total_jobs - ji + 1);
        eta_str = sprintf('ETA %dm %ds', floor(eta_sec/60), round(mod(eta_sec,60)));
    else
        eta_str = 'ETA --';
    end
    fprintf('\n================================================================\n');
    fprintf('  [%s] %3.0f%%  Job %d/%d  |  %s\n', bar_str, pct, ji, total_jobs, eta_str);
    fprintf('  >> %s\n', label);
    fprintf('================================================================\n\n');

    r = struct();
    r.label     = label;
    r.serial    = job.serial;
    r.test_type = job.test_type;
    r.side      = job.side;
    r.scan      = job.scan;
    r.center_rms = NaN;
    r.lr_avg_rms = NaN;
    r.left_rms   = NaN;
    r.right_rms  = NaN;
    r.val3d_rms   = [];
    r.val3d_label = {};
    r.status     = 'OK';
    r.error_msg  = '';

    t_job_start = tic;

    try
        % Load center scan
        tar_center = get_targets_fd_nofitting(job.center_file);
        if tar_center.OKflag == 0
            error('Failed to load center: %s', tar_center.error_str);
        end
        target_array = [tar_center.xyz, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs];

        fprintf('  Center targets: %d\n', tar_center.numtargets);

        % Run iterative linearization
        fprintf('  Running iter_lin (arkdirslope, loess1d2d, 20 cycles)...\n');
        lin_struct = iter_lin(1, var_count, num_cycles, target_array, ...
            mg_x, mg_y, zeros(size(mg_x)), zeros(size(mg_y)), ...
            job.nominals, smooth_opts);

        if lin_struct.OKflag == 0
            error('iter_lin failed: %s', lin_struct.error_str);
        end

        params_solved = lin_struct.final_modelparams_vec;
        rot_matrix    = lin_struct.rot_matrix;
        offset_vector = lin_struct.offset_vector;
        lookup_x      = lin_struct.lookup_x;
        lookup_y      = lin_struct.lookup_y;

        fprintf('  Solve complete (%.1fs).\n', toc(t_job_start));

        % Evaluate center
        cs = eval_scan(tar_center, params_solved, rot_matrix, offset_vector, ...
                       lookup_x, lookup_y, mg_x, mg_y, e);
        r.center_rms = cs.RMSM;
        fprintf('  Center RMS = %.5f in\n', cs.RMSM);

        % Evaluate left
        if ~isempty(job.left_file)
            tar_left = get_targets_fd_nofitting(job.left_file);
            if tar_left.OKflag ~= 0
                ls = eval_validation(tar_left, params_solved, lookup_x, lookup_y, ...
                                     mg_x, mg_y, e, errorthres);
                r.left_rms = ls.RMSM;
                fprintf('  Left  RMS = %.5f in\n', ls.RMSM);
            end
        end

        % Evaluate right
        if ~isempty(job.right_file)
            tar_right = get_targets_fd_nofitting(job.right_file);
            if tar_right.OKflag ~= 0
                rs = eval_validation(tar_right, params_solved, lookup_x, lookup_y, ...
                                     mg_x, mg_y, e, errorthres);
                r.right_rms = rs.RMSM;
                fprintf('  Right RMS = %.5f in\n', rs.RMSM);
            end
        end

        % Average L/R
        if ~isnan(r.left_rms) && ~isnan(r.right_rms)
            r.lr_avg_rms = (r.left_rms + r.right_rms) / 2;
            fprintf('  Avg L/R RMS = %.5f in\n', r.lr_avg_rms);
        end

        % Evaluate 3D/EI validation sets
        for vi = 1:length(job.val3d_files)
            tar_val = get_targets_fd_nofitting(job.val3d_files{vi});
            if tar_val.OKflag ~= 0
                vs = eval_validation(tar_val, params_solved, lookup_x, lookup_y, ...
                                     mg_x, mg_y, e, errorthres);
                r.val3d_rms(end+1)    = vs.RMSM;
                r.val3d_label{end+1}  = job.val3d_labels{vi};
                fprintf('  %s RMS = %.5f in\n', job.val3d_labels{vi}, vs.RMSM);
            else
                r.val3d_rms(end+1)   = NaN;
                r.val3d_label{end+1} = job.val3d_labels{vi};
                fprintf('  %s FAILED to load\n', job.val3d_labels{vi});
            end
        end

    catch ME
        r.status = 'FAIL';
        r.error_msg = ME.message;
        fprintf('  *** FAILED: %s\n', ME.message);
        for ki = 1:length(ME.stack)
            fprintf('    %s (line %d)\n', ME.stack(ki).name, ME.stack(ki).line);
        end
    end

    results(end+1) = r; %#ok<SAGROW>
    close all;

    % Print live results table after each job
    fprintf('\n  ---- RESULTS SO FAR (%d/%d done, %.0fs elapsed) ----\n', ...
            ji, total_jobs, toc(t_benchmark_start));
    fprintf('  %-28s | %-6s | %-7s | %-7s | %-7s | %-6s\n', ...
            'Job', 'Center', 'AvgL/R', 'Left', 'Right', 'Status');
    fprintf('  %s\n', repmat('-', 1, 78));
    for ri = 1:length(results)
        rv = results(ri);
        fprintf('  %-28s | %s | %s | %s | %s | %s\n', ...
            rv.label, ...
            fmt_rms_short(rv.center_rms), ...
            fmt_rms_short(rv.lr_avg_rms), ...
            fmt_rms_short(rv.left_rms), ...
            fmt_rms_short(rv.right_rms), ...
            rv.status);
    end
    fprintf('\n');
end

%% ========================================================================
%  WRITE benchmark.md
%  ========================================================================

fid = fopen(fullfile(ps_root, 'experiments', 'benchmark.md'), 'w');

fprintf(fid, '# Iterative Linearization Benchmark Results\n\n');
fprintf(fid, 'Generated: %s\n\n', datestr(now, 'dd-mmm-yyyy HH:MM:SS'));

fprintf(fid, '## Configuration\n\n');
fprintf(fid, '| Parameter | Value |\n');
fprintf(fid, '|---|---|\n');
fprintf(fid, '| Calibration type | arkdirslope (5 variables) |\n');
fprintf(fid, '| Variables | LIR Theta, LIR Phi, XGalvo Phi, XGalvo K, YGalvo K |\n');
fprintf(fid, '| Linearization cycles | %d |\n', num_cycles);
fprintf(fid, '| Fitting method | loess1d2d (quadratic) |\n');
fprintf(fid, '| Phase 1 span (cycles 1-15) | %.2f |\n', smooth_opts.span_phase1);
fprintf(fid, '| Phase 2 span (cycles 16-20) | %.2f |\n', smooth_opts.span_phase2);
fprintf(fid, '| 2D LOESS post-refinement span | %.2f |\n', smooth_opts.loess2d_span);
fprintf(fid, '| Galvo separation (e) | %.2f in |\n', e);
fprintf(fid, '| LASER nominals | long_throw_nominals.txt |\n');
fprintf(fid, '| VISION nominals | lv_nominals.txt |\n\n');

% Main results table
fprintf(fid, '## Results Summary (RMS in inches)\n\n');
fprintf(fid, '| Serial | Test | Side | Scan | Center RMS | Avg L/R RMS | Left RMS | Right RMS | 3D/EI RMS | Status |\n');
fprintf(fid, '|--------|------|------|------|------------|-------------|----------|-----------|-----------|--------|\n');

for ri = 1:length(results)
    r = results(ri);

    % Format 3D/EI column
    if isempty(r.val3d_rms)
        val3d_str = '-';
    else
        parts = {};
        for vi = 1:length(r.val3d_rms)
            if isnan(r.val3d_rms(vi))
                parts{end+1} = sprintf('%s: FAIL', r.val3d_label{vi});
            else
                parts{end+1} = sprintf('%s: %.5f', r.val3d_label{vi}, r.val3d_rms(vi));
            end
        end
        val3d_str = strjoin(parts, '; ');
    end

    fprintf(fid, '| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |\n', ...
        r.serial, r.test_type, r.side, r.scan, ...
        fmt_rms(r.center_rms), ...
        fmt_rms(r.lr_avg_rms), ...
        fmt_rms(r.left_rms), ...
        fmt_rms(r.right_rms), ...
        val3d_str, ...
        r.status);
end

% Errors section
failed = results(strcmp({results.status}, 'FAIL'));
if ~isempty(failed)
    fprintf(fid, '\n## Errors\n\n');
    for fi = 1:length(failed)
        fprintf(fid, '- **%s**: %s\n', failed(fi).label, failed(fi).error_msg);
    end
end

fprintf(fid, '\n## Notes\n\n');
fprintf(fid, '- All RMS values are total (sqrt of X^2 + Y^2) in inches\n');
fprintf(fid, '- L/R scans are validated by registering to center-solved params + lookup tables\n');
fprintf(fid, '- 3D/EI targets are validated the same way (register + lookup correction + discrepancy)\n');
fprintf(fid, '- 13041 skipped if no center/left/right split found (only has founddacs.txt)\n');

fclose(fid);
fprintf('\n================================================================\n');
fprintf('  BENCHMARK COMPLETE - %d jobs processed\n', length(results));
fprintf('  Report saved to: benchmark.md\n');
fprintf('================================================================\n');

%% ========================================================================
%  LOCAL FUNCTIONS
%  ========================================================================

function params = load_params(filepath)
    raw = readmatrix(filepath);
    params = raw(1:41, 2)';
end

function s = fmt_rms(val)
    if isnan(val)
        s = '-';
    else
        s = sprintf('%.5f', val);
    end
end

function s = fmt_rms_short(val)
    if isnan(val)
        s = '  -   ';
    else
        s = sprintf('%.5f', val);
    end
end

function stats = eval_scan(tar, params, rot_matrix, offset_vector, ...
                           lookup_x, lookup_y, mg_x, mg_y, e)
% Evaluate discrepancies for the center scan (already have R/T from solve)
    Hc = tar.Hsteer_dacs - interp2(mg_x, mg_y, lookup_x, ...
         tar.Hsteer_dacs, tar.Vsteer_dacs, 'linear');
    Vc = tar.Vsteer_dacs - interp2(mg_x, mg_y, lookup_y, ...
         tar.Hsteer_dacs, tar.Vsteer_dacs, 'linear');
    tar_c = tar;
    tar_c.Hsteer_dacs = Hc;
    tar_c.Vsteer_dacs = Vc;
    stats = compute_discrepancies(tar_c, params, rot_matrix, offset_vector, e);
end

function stats = eval_validation(tar, params, lookup_x, lookup_y, ...
                                 mg_x, mg_y, e, errorthres)
% Evaluate discrepancies for a validation scan (register first)
    Hl = tar.Hsteer_dacs - interp2(mg_x, mg_y, lookup_x, ...
         tar.Hsteer_dacs, tar.Vsteer_dacs, 'linear');
    Vl = tar.Vsteer_dacs - interp2(mg_x, mg_y, lookup_y, ...
         tar.Hsteer_dacs, tar.Vsteer_dacs, 'linear');
    [R, T, ~, ~, flag] = functional.register([Hl, Vl], tar.xyz, params, errorthres);
    if flag.value ~= 0
        fprintf('    WARNING: Registration issue: %s\n', flag.desc);
    end
    tar_v = tar;
    tar_v.Hsteer_dacs = Hl;
    tar_v.Vsteer_dacs = Vl;
    stats = compute_discrepancies(tar_v, params, R, T, e);
end

function stats = compute_discrepancies(tar_struct, params, rot_matrix, offset_vector, e)
% Compute projection discrepancies in inches

    xyz_t = tar_struct.xyz;
    numtargets = tar_struct.numtargets;
    xyz_p = (offset_vector + rot_matrix * xyz_t')';

    [dacs_comp, flag] = functional.solve_projection(params, xyz_p, 3, false);
    if flag.value ~= 0
        error('Projection solver failed: %s', flag.desc);
    end

    Hcomp = dacs_comp(:,1) * 2 * 15 * pi / 180 / 32767;
    Vcomp = dacs_comp(:,2) * 2 * 15 * pi / 180 / 32767;
    Hmeas = tar_struct.Hsteer_dacs * 2 * 15 * pi / 180 / 32767;
    Vmeas = tar_struct.Vsteer_dacs * 2 * 15 * pi / 180 / 32767;

    Xgcp = (e*cos(Vcomp) - xyz_p(:,3)) .* tan(Hcomp);
    Ygcp = -xyz_p(:,3) .* tan(Vcomp);
    Xgmp = (e*cos(Vmeas) - xyz_p(:,3)) .* tan(Hmeas);
    Ygmp = -xyz_p(:,3) .* tan(Vmeas);

    P_Origin_vec = -rot_matrix' * offset_vector;
    PZ = P_Origin_vec(3);
    n_p = rot_matrix * [0;0;1];
    nxp = n_p(1); nyp = n_p(2); nzp = n_p(3);

    deltaX = zeros(numtargets, 1);
    deltaY = zeros(numtargets, 1);

    for k = 1:numtargets
        gmp_dp = nxp*Xgmp(k) + nyp*Ygmp(k) + nzp*xyz_p(k,3);
        scale_m = (xyz_t(k,3) - PZ) / gmp_dp;
        Xvmp = scale_m * Xgmp(k);
        Yvmp = scale_m * Ygmp(k);
        Zvmp = scale_m * xyz_p(k,3);

        gcp_dp = nxp*Xgcp(k) + nyp*Ygcp(k) + nzp*xyz_p(k,3);
        scale_c = (xyz_t(k,3) - PZ) / gcp_dp;
        Xvcp = scale_c * Xgcp(k);
        Yvcp = scale_c * Ygcp(k);
        Zvcp = scale_c * xyz_p(k,3);

        Vmt = P_Origin_vec + rot_matrix' * [Xvmp; Yvmp; Zvmp];
        Vct = P_Origin_vec + rot_matrix' * [Xvcp; Yvcp; Zvcp];

        deltaX(k) = Vmt(1) - Vct(1);
        deltaY(k) = Vmt(2) - Vct(2);
    end

    DeltaM = sqrt(deltaX.^2 + deltaY.^2);
    stats.RMS_X = sqrt(mean(deltaX.^2));
    stats.RMS_Y = sqrt(mean(deltaY.^2));
    stats.RMSM  = sqrt(mean(DeltaM.^2));
    stats.MAX_X = max(abs(deltaX));
    stats.MAX_Y = max(abs(deltaY));
    stats.MMAX  = max(DeltaM);
end