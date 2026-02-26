% run_loess_span_sweep.m - Sweep LOESS 1D span parameters with loess1d2d
%
% All configs use loess1d2d (quadratic) with 2D post-refinement span=0.10.
% Sweeps phase1 span (wide, cycles 1-15) and phase2 span (tight, cycles 16-20).
% Uses ST Nominal parameters (corrected YGalvo PtY = 10.15).

clear; clc; close all;
ps_root = fileparts(fileparts(mfilename('fullpath')));
cd(ps_root);

%% Configuration
data_dir = 'data/16567';
fit_dir  = fullfile(data_dir, 'Solved_Fitting');
center_file = fullfile(data_dir, 'center_scannedFounddacs.txt');
left_file   = fullfile(data_dir, 'left_scannedFounddacs.txt');
right_file  = fullfile(data_dir, 'right_scannedFounddacs.txt');
params_file = fullfile(data_dir, 'SHORTTHROW NOMINAL modelparameters.txt');
e = 0.38;

%% Load data
fprintf('Loading data...\n');
params_raw = readmatrix(params_file);
init_modelparams_vec = params_raw(1:41, 2)';
fprintf('  param(14) = %.6f (YGalvo PtY - ST Nominal)\n', init_modelparams_vec(14));

meshgrid_x = readmatrix(fullfile(fit_dir, 'meshgrid_x.txt'));
meshgrid_y = readmatrix(fullfile(fit_dir, 'meshgrid_y.txt'));

tar_center = get_targets_fd_nofitting(center_file);
tar_left   = get_targets_fd_nofitting(left_file);
tar_right  = get_targets_fd_nofitting(right_file);

target_array = [tar_center.xyz, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs];
fprintf('Data loaded: %d center, %d left, %d right targets.\n\n', ...
    tar_center.numtargets, tar_left.numtargets, tar_right.numtargets);

%% Define sweep grid
phase1_spans = [0.15, 0.20, 0.25, 0.30, 0.35, 0.40, 0.50];
phase2_spans = [0.05, 0.08, 0.10, 0.12, 0.15, 0.20];

configs = struct([]);
idx = 0;
for p1 = phase1_spans
    for p2 = phase2_spans
        if p2 >= p1
            continue  % phase2 must be tighter than phase1
        end
        idx = idx + 1;
        configs(idx).name = sprintf('%.2f->%.2f', p1, p2);
        configs(idx).span_phase1 = p1;
        configs(idx).span_phase2 = p2;
    end
end

num_configs = length(configs);
fprintf('Sweep grid: %d phase1 x %d phase2 = %d valid configs\n\n', ...
    length(phase1_spans), length(phase2_spans), num_configs);

%% Shared settings
num_cycles = 20;
phase2_start = 16;
process_number = 1;
var_count = 7;
errorthres = 1e-5;
loess2d_span = 0.10;

%% Storage
results = struct([]);

%% Run sweep
t_start = tic;
for c = 1:num_configs
    cfg = configs(c);
    fprintf('================================================================\n');
    fprintf('  RUN %d/%d: %s\n', c, num_configs, cfg.name);
    fprintf('================================================================\n\n');

    smooth_opts = struct();
    smooth_opts.fit_method = 'loess1d2d';
    smooth_opts.span_phase1 = cfg.span_phase1;
    smooth_opts.span_phase2 = cfg.span_phase2;
    smooth_opts.phase2_start = phase2_start;
    smooth_opts.method = 'quadratic';
    smooth_opts.loess2d_span = loess2d_span;

    lookup_x_init = zeros(size(meshgrid_x));
    lookup_y_init = zeros(size(meshgrid_y));

    try
        t_run = tic;
        lin_struct = iter_lin(process_number, var_count, num_cycles, target_array, ...
                              meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, ...
                              init_modelparams_vec, smooth_opts);

        if lin_struct.OKflag == 0
            fprintf('  FAILED: %s\n\n', lin_struct.error_str);
            results(c).name = cfg.name;
            results(c).span_phase1 = cfg.span_phase1;
            results(c).span_phase2 = cfg.span_phase2;
            results(c).status = 'FAILED';
            results(c).center_rms = NaN;
            results(c).left_rms = NaN;
            results(c).right_rms = NaN;
            results(c).avg_lr = NaN;
            continue
        end

        params_solved = lin_struct.final_modelparams_vec;
        rot_matrix = lin_struct.rot_matrix;
        offset_vector = lin_struct.offset_vector;
        lookup_x_solved = lin_struct.lookup_x;
        lookup_y_solved = lin_struct.lookup_y;

        % Center discrepancies (with lookup correction)
        Hc = tar_center.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_x_solved, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
        Vc = tar_center.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_y_solved, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
        tar_c = tar_center;
        tar_c.Hsteer_dacs = Hc;
        tar_c.Vsteer_dacs = Vc;
        [cs, ~] = compute_discrepancies(tar_c, params_solved, rot_matrix, offset_vector, e);

        % Left registration
        Hl = tar_left.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_x_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
        Vl = tar_left.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_y_solved, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
        [R_l, T_l, ~, ~] = functional.register([Hl, Vl], tar_left.xyz, params_solved, errorthres);
        tar_l = tar_left; tar_l.Hsteer_dacs = Hl; tar_l.Vsteer_dacs = Vl;
        [ls, ~] = compute_discrepancies(tar_l, params_solved, R_l, T_l, e);

        % Right registration
        Hr = tar_right.Hsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_x_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
        Vr = tar_right.Vsteer_dacs - interp2(meshgrid_x, meshgrid_y, ...
            lookup_y_solved, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
        [R_r, T_r, ~, ~] = functional.register([Hr, Vr], tar_right.xyz, params_solved, errorthres);
        tar_r = tar_right; tar_r.Hsteer_dacs = Hr; tar_r.Vsteer_dacs = Vr;
        [rs, ~] = compute_discrepancies(tar_r, params_solved, R_r, T_r, e);

        elapsed = toc(t_run);

        results(c).name = cfg.name;
        results(c).span_phase1 = cfg.span_phase1;
        results(c).span_phase2 = cfg.span_phase2;
        results(c).status = 'OK';
        results(c).center_rms = cs.RMSM;
        results(c).center_rms_x = cs.RMS_X;
        results(c).center_rms_y = cs.RMS_Y;
        results(c).center_max = cs.MMAX;
        results(c).left_rms = ls.RMSM;
        results(c).left_rms_x = ls.RMS_X;
        results(c).left_rms_y = ls.RMS_Y;
        results(c).left_max = ls.MMAX;
        results(c).right_rms = rs.RMSM;
        results(c).right_rms_x = rs.RMS_X;
        results(c).right_rms_y = rs.RMS_Y;
        results(c).right_max = rs.MMAX;
        results(c).avg_lr = (ls.RMSM + rs.RMSM) / 2;
        results(c).elapsed = elapsed;

        fprintf('  -> Ctr=%.5f  L=%.5f  R=%.5f  (%.1fs)\n\n', ...
            cs.RMSM, ls.RMSM, rs.RMSM, elapsed);

    catch ME
        fprintf('  ERROR: %s\n\n', ME.message);
        results(c).name = cfg.name;
        results(c).span_phase1 = cfg.span_phase1;
        results(c).span_phase2 = cfg.span_phase2;
        results(c).status = ['ERROR: ' ME.message];
        results(c).center_rms = NaN;
        results(c).left_rms = NaN;
        results(c).right_rms = NaN;
        results(c).avg_lr = NaN;
    end

    close all;
end
total_elapsed = toc(t_start);

%% Print summary table
fprintf('\n\n');
fprintf('================================================================\n');
fprintf('  LOESS SPAN SWEEP RESULTS (loess1d2d, quadratic, 2D span=0.10)\n');
fprintf('  Parameters: ST Nominal (YGalvo PtY=10.15), var_count=7, 20 cycles\n');
fprintf('================================================================\n\n');

fprintf('  %-14s  %8s  %8s  %8s  %8s  %8s  %8s  %8s  %8s\n', ...
    'Spans (P1->P2)', 'Ctr RMS', 'Ctr Max', 'Lft RMS', 'Lft Max', 'Rgt RMS', 'Rgt Max', 'Avg L/R', 'Time');
fprintf('  %s\n', repmat('-', 1, 100));

for c = 1:length(results)
    r = results(c);
    if strcmp(r.status, 'OK')
        fprintf('  %-14s  %8.5f  %8.5f  %8.5f  %8.5f  %8.5f  %8.5f  %8.5f  %6.1fs\n', ...
            r.name, r.center_rms, r.center_max, ...
            r.left_rms, r.left_max, r.right_rms, r.right_max, r.avg_lr, r.elapsed);
    else
        fprintf('  %-14s  %8s\n', r.name, 'FAIL');
    end
end

%% Find best configs
ok_mask = strcmp({results.status}, 'OK');
ok_results = results(ok_mask);

if ~isempty(ok_results)
    [~, best_ctr_idx] = min([ok_results.center_rms]);
    [~, best_lr_idx]  = min([ok_results.avg_lr]);

    % Composite score: weighted center + L/R
    scores = 0.5*[ok_results.center_rms] + 0.5*[ok_results.avg_lr];
    [~, best_bal_idx] = min(scores);

    fprintf('\n  BEST CENTER:   %s  (Ctr=%.5f, Avg L/R=%.5f)\n', ...
        ok_results(best_ctr_idx).name, ok_results(best_ctr_idx).center_rms, ok_results(best_ctr_idx).avg_lr);
    fprintf('  BEST L/R:      %s  (Ctr=%.5f, Avg L/R=%.5f)\n', ...
        ok_results(best_lr_idx).name, ok_results(best_lr_idx).center_rms, ok_results(best_lr_idx).avg_lr);
    fprintf('  BEST BALANCED: %s  (Ctr=%.5f, Avg L/R=%.5f)\n', ...
        ok_results(best_bal_idx).name, ok_results(best_bal_idx).center_rms, ok_results(best_bal_idx).avg_lr);
end

fprintf('\n  Total sweep time: %.1f min\n', total_elapsed/60);
fprintf('\nDONE.\n');

%% Save results to file
report_file = '16567_loess_span_sweep_report.md';
fid = fopen(report_file, 'w');
fprintf(fid, '# Projector 16567 - LOESS Span Parameter Sweep\n\n');
fprintf(fid, 'Generated: %s\n\n', datestr(now, 'dd-mmm-yyyy HH:MM:SS'));
fprintf(fid, '## Configuration\n\n');
fprintf(fid, '| Parameter | Value |\n');
fprintf(fid, '|---|---|\n');
fprintf(fid, '| Initial parameters | ST Nominal (corrected YGalvo PtY=10.15) |\n');
fprintf(fid, '| Fitting method | loess1d2d (quadratic + 2D LOESS span=0.10) |\n');
fprintf(fid, '| Calibration type | arkdirslope |\n');
fprintf(fid, '| Variable count | 7 |\n');
fprintf(fid, '| Linearization cycles | 20 (phase2 starts cycle 16) |\n');
fprintf(fid, '| Projector type | Short Throw (e=0.38 in) |\n');
fprintf(fid, '| Phase1 spans swept | %s |\n', strjoin(arrayfun(@(x) sprintf('%.2f',x), phase1_spans, 'UniformOutput', false), ', '));
fprintf(fid, '| Phase2 spans swept | %s |\n', strjoin(arrayfun(@(x) sprintf('%.2f',x), phase2_spans, 'UniformOutput', false), ', '));
fprintf(fid, '| Total configs | %d |\n\n', num_configs);

fprintf(fid, '## Results\n\n');
fprintf(fid, '| Phase1 | Phase2 | Ctr RMS | Ctr Max | Left RMS | Left Max | Right RMS | Right Max | Avg L/R |\n');
fprintf(fid, '|---|---|---|---|---|---|---|---|---|\n');
for c = 1:length(results)
    r = results(c);
    if strcmp(r.status, 'OK')
        fprintf(fid, '| %.2f | %.2f | %.5f | %.5f | %.5f | %.5f | %.5f | %.5f | %.5f |\n', ...
            r.span_phase1, r.span_phase2, r.center_rms, r.center_max, ...
            r.left_rms, r.left_max, r.right_rms, r.right_max, r.avg_lr);
    else
        fprintf(fid, '| %.2f | %.2f | FAIL | | | | | | |\n', r.span_phase1, r.span_phase2);
    end
end

if ~isempty(ok_results)
    fprintf(fid, '\n## Best Configurations\n\n');
    fprintf(fid, '| Criterion | Spans | Center RMS | Avg L/R RMS |\n');
    fprintf(fid, '|---|---|---|---|\n');
    fprintf(fid, '| Best Center | %s | **%.5f** | %.5f |\n', ...
        ok_results(best_ctr_idx).name, ok_results(best_ctr_idx).center_rms, ok_results(best_ctr_idx).avg_lr);
    fprintf(fid, '| Best L/R | %s | %.5f | **%.5f** |\n', ...
        ok_results(best_lr_idx).name, ok_results(best_lr_idx).center_rms, ok_results(best_lr_idx).avg_lr);
    fprintf(fid, '| Best Balanced | %s | %.5f | %.5f |\n', ...
        ok_results(best_bal_idx).name, ok_results(best_bal_idx).center_rms, ok_results(best_bal_idx).avg_lr);

    fprintf(fid, '\n## Key Finding: YGalvo PtY Correction\n\n');
    fprintf(fid, 'The original `modelparameters_solved.txt` had `YGalvoAxisPointY = 19.15` at index 14.\n');
    fprintf(fid, 'The correct value from the Short Throw Nominal file is `10.15` (a 9.0 mm data entry error).\n\n');
    fprintf(fid, '| Metric | Old (PtY=19.15) | Best New (PtY=10.15) | Change |\n');
    fprintf(fid, '|---|---|---|---|\n');
    fprintf(fid, '| Center RMS | 0.00209 | %.5f | %.0f%% |\n', ...
        ok_results(best_ctr_idx).center_rms, (ok_results(best_ctr_idx).center_rms/0.00209-1)*100);
    fprintf(fid, '| Avg L/R RMS | 0.01046 | %.5f | %.0f%% |\n', ...
        ok_results(best_lr_idx).avg_lr, (ok_results(best_lr_idx).avg_lr/0.01046-1)*100);
end

fclose(fid);
fprintf('\nReport saved to: %s\n', report_file);

%% ========================================================================
%  Local functions
%  ========================================================================

function [stats, ang] = compute_discrepancies(tar_struct, params, rot_matrix, offset_vector, e)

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

    Zgcp = xyz_p(:,3);
    Zgmp = xyz_p(:,3);

    P_Origin_vec = -rot_matrix' * offset_vector;
    PZ = P_Origin_vec(3);

    n_p = rot_matrix * [0;0;1];
    nxp = n_p(1); nyp = n_p(2); nzp = n_p(3);

    deltaX = zeros(numtargets, 1);
    deltaY = zeros(numtargets, 1);

    for k = 1:numtargets
        gmp_dp = nxp*Xgmp(k) + nyp*Ygmp(k) + nzp*Zgmp(k);
        scale_m = (xyz_t(k,3) - PZ) / gmp_dp;
        Xvmp = scale_m * Xgmp(k);
        Yvmp = scale_m * Ygmp(k);
        Zvmp = scale_m * Zgmp(k);

        gcp_dp = nxp*Xgcp(k) + nyp*Ygcp(k) + nzp*Zgcp(k);
        scale_c = (xyz_t(k,3) - PZ) / gcp_dp;
        Xvcp = scale_c * Xgcp(k);
        Yvcp = scale_c * Ygcp(k);
        Zvcp = scale_c * Zgcp(k);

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
    stats.deltaX = deltaX;
    stats.deltaY = deltaY;

    ang.DH = Hmeas - Hcomp;
    ang.DV = Vmeas - Vcomp;
    ang.Hmeas = Hmeas;
    ang.Vmeas = Vmeas;
end
