% run_16567_benchmark.m - 16567 short throw, arkdirslope, 0.25->0.20, 2D=0.15

clear; clc; close all;
ps_root = fileparts(fileparts(mfilename('fullpath')));
cd(ps_root);

e = 0.38;
smooth_opts = struct();
smooth_opts.fit_method   = 'loess1d2d';
smooth_opts.span_phase1  = 0.25;
smooth_opts.span_phase2  = 0.20;
smooth_opts.phase2_start = 16;
smooth_opts.method       = 'quadratic';
smooth_opts.loess2d_span = 0.15;

grid_pts = linspace(-32767, 32767, 101);
[mg_x, mg_y] = meshgrid(grid_pts, grid_pts);

params_raw = readmatrix('data/reorganized/nominals/short_throw_nominals.txt');
init_params = params_raw(1:41, 2)';
fprintf('Short throw nominals loaded, param14=%.4f\n', init_params(14));

data_dir = 'data/16567';
tar_center = get_targets_fd_nofitting(fullfile(data_dir, 'center_scannedFounddacs.txt'));
target_array = [tar_center.xyz, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs];
fprintf('Center targets: %d\n', tar_center.numtargets);

fprintf('Running iter_lin (arkdirslope, loess1d2d, 0.25->0.20, 2D=0.15)...\n');
lin = iter_lin(1, 5, 20, target_array, mg_x, mg_y, ...
    zeros(size(mg_x)), zeros(size(mg_y)), init_params, smooth_opts);
if lin.OKflag == 0, error('iter_lin failed: %s', lin.error_str); end

params_solved = lin.final_modelparams_vec;
R = lin.rot_matrix; T = lin.offset_vector;
lx = lin.lookup_x; ly = lin.lookup_y;

% Center
Hc = tar_center.Hsteer_dacs - interp2(mg_x, mg_y, lx, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
Vc = tar_center.Vsteer_dacs - interp2(mg_x, mg_y, ly, tar_center.Hsteer_dacs, tar_center.Vsteer_dacs, 'linear');
tc = tar_center; tc.Hsteer_dacs = Hc; tc.Vsteer_dacs = Vc;
cs = compute_disc(tc, params_solved, R, T, e);

% Left
tar_left = get_targets_fd_nofitting(fullfile(data_dir, 'left_scannedFounddacs.txt'));
Hl = tar_left.Hsteer_dacs - interp2(mg_x, mg_y, lx, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
Vl = tar_left.Vsteer_dacs - interp2(mg_x, mg_y, ly, tar_left.Hsteer_dacs, tar_left.Vsteer_dacs, 'linear');
tl = tar_left; tl.Hsteer_dacs = Hl; tl.Vsteer_dacs = Vl;

% Standard registration (R/T only)
[Rl, Tl] = functional.register([Hl, Vl], tar_left.xyz, params_solved, 1e-5);
ls = compute_disc(tl, params_solved, Rl, Tl, e);

% Scale-adjusted registration (R/T + XY galvo scales)
[Rl_s, Tl_s, ~, params_left_s, flag_ls] = functional.register_lsq_scale( ...
    [Hl, Vl], tar_left.xyz, params_solved, 1e-5, 'xy');
if flag_ls.value ~= 0, error('Left scale reg failed: %s', flag_ls.desc); end
ls_s = compute_disc(tl, params_left_s, Rl_s, Tl_s, e);

% Right
tar_right = get_targets_fd_nofitting(fullfile(data_dir, 'right_scannedFounddacs.txt'));
Hr = tar_right.Hsteer_dacs - interp2(mg_x, mg_y, lx, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
Vr = tar_right.Vsteer_dacs - interp2(mg_x, mg_y, ly, tar_right.Hsteer_dacs, tar_right.Vsteer_dacs, 'linear');
tr = tar_right; tr.Hsteer_dacs = Hr; tr.Vsteer_dacs = Vr;

% Standard registration (R/T only)
[Rr, Tr] = functional.register([Hr, Vr], tar_right.xyz, params_solved, 1e-5);
rs = compute_disc(tr, params_solved, Rr, Tr, e);

% Scale-adjusted registration (R/T + XY galvo scales)
[Rr_s, Tr_s, ~, params_right_s, flag_rs] = functional.register_lsq_scale( ...
    [Hr, Vr], tar_right.xyz, params_solved, 1e-5, 'xy');
if flag_rs.value ~= 0, error('Right scale reg failed: %s', flag_rs.desc); end
rs_s = compute_disc(tr, params_right_s, Rr_s, Tr_s, e);

fprintf('\n========================================\n');
fprintf('  16567 SHORT THROW arkdirslope (0.25->0.20, 2D=0.15)\n');
fprintf('========================================\n');
fprintf('  Center RMS = %.5f in\n', cs.RMSM);
fprintf('  Center MAX = %.5f in\n', cs.MMAX);
fprintf('----------------------------------------\n');
fprintf('  STANDARD REGISTRATION (R/T only)\n');
fprintf('  Left   RMS = %.5f in\n', ls.RMSM);
fprintf('  Right  RMS = %.5f in\n', rs.RMSM);
fprintf('  Avg LR RMS = %.5f in\n', (ls.RMSM+rs.RMSM)/2);
fprintf('  Left   MAX = %.5f in\n', ls.MMAX);
fprintf('  Right  MAX = %.5f in\n', rs.MMAX);
fprintf('----------------------------------------\n');
fprintf('  SCALE-ADJUSTED REGISTRATION (R/T + XY scales)\n');
fprintf('  Left   RMS = %.5f in\n', ls_s.RMSM);
fprintf('  Right  RMS = %.5f in\n', rs_s.RMSM);
fprintf('  Avg LR RMS = %.5f in\n', (ls_s.RMSM+rs_s.RMSM)/2);
fprintf('  Left   MAX = %.5f in\n', ls_s.MMAX);
fprintf('  Right  MAX = %.5f in\n', rs_s.MMAX);
fprintf('----------------------------------------\n');
fprintf('  SCALE DRIFT FROM CENTER CALIBRATION\n');
fprintf('  Center kX = %.10f  kY = %.10f\n', params_solved(26), params_solved(27));
fprintf('  Left   kX = %.10f  kY = %.10f\n', params_left_s(26), params_left_s(27));
fprintf('  Right  kX = %.10f  kY = %.10f\n', params_right_s(26), params_right_s(27));
fprintf('  Left   dkX = %+.4e  dkY = %+.4e\n', params_left_s(26)-params_solved(26), params_left_s(27)-params_solved(27));
fprintf('  Right  dkX = %+.4e  dkY = %+.4e\n', params_right_s(26)-params_solved(26), params_right_s(27)-params_solved(27));
fprintf('========================================\n');

%% Save outputs to data/16567/new_solver/
out_dir = fullfile(data_dir, 'new_solver');
out_fit = fullfile(out_dir, 'Solved_Fitting');
if ~exist(out_fit, 'dir'), mkdir(out_fit); end

% modelparameters_solved.txt
labels = {
    'LaserInputRayThetaRadians'; 'LaserInputRayPhiRadians';
    'LaserInputRayXMM'; 'LaserInputRayYMM'; 'LaserInputRayZMM';
    'XGalvoAxisThetaRadians'; 'XGalvoAxisPhiRadians';
    'XGalvoAxisPointX'; 'XGalvoAxisPointY'; 'XGalvoAxisPointZ';
    'YGalvoAxisThetaRadians'; 'YGalvoAxisPhiRadians';
    'YGalvoAxisPointX'; 'YGalvoAxisPointY'; 'YGalvoAxisPointZ';
    'XMirrorNormalThetaRadians'; 'XMirrorNormalPhiRadians';
    'XMirrorNormalPointX'; 'XMirrorNormalPointY'; 'XMirrorNormalPointZ';
    'YMirrorNormalThetaRadians'; 'YMirrorNormalPhiRadians';
    'YMirrorNormalPointX'; 'YMirrorNormalPointY'; 'YMirrorNormalPointZ';
    'XGalvoRadiansPerCount'; 'YGalvoRadiansPerCount';
    'WindowIndexOfRefraction'; 'WindowThicknessInches';
    'WindowFace1NormalPointZInches';
    'WindowNormalThetaRadians'; 'WindowNormalPhiRadians';
    'WindowNormalPointX'; 'WindowNormalPointY'; 'WindowNormalPointZ';
    'XCubicFitP1'; 'XCubicFitP2'; 'XCubicFitP3';
    'YCubicFitP1'; 'YCubicFitP2'; 'YCubicFitP3'};
fid = fopen(fullfile(out_dir, 'modelparameters_solved.txt'), 'w');
for i = 1:41
    fprintf(fid, '%s %.10f\n', labels{i}, params_solved(i));
end
fclose(fid);

% Lookup tables and meshgrids
dlmwrite(fullfile(out_fit, 'lookup_x.txt'), lx, 'delimiter', '\t', 'precision', '%.10f');
dlmwrite(fullfile(out_fit, 'lookup_y.txt'), ly, 'delimiter', '\t', 'precision', '%.10f');
dlmwrite(fullfile(out_fit, 'meshgrid_x.txt'), mg_x, 'delimiter', '\t', 'precision', '%.10f');
dlmwrite(fullfile(out_fit, 'meshgrid_y.txt'), mg_y, 'delimiter', '\t', 'precision', '%.10f');

fprintf('\nOutputs saved to: %s\n', out_dir);

function stats = compute_disc(tar_struct, params, rot_matrix, offset_vector, e)
    xyz_t = tar_struct.xyz; numtargets = tar_struct.numtargets;
    xyz_p = (offset_vector + rot_matrix * xyz_t')';
    [dacs_comp, ~] = functional.solve_projection(params, xyz_p, 3, false);
    Hcomp = dacs_comp(:,1)*2*15*pi/180/32767; Vcomp = dacs_comp(:,2)*2*15*pi/180/32767;
    Hmeas = tar_struct.Hsteer_dacs*2*15*pi/180/32767; Vmeas = tar_struct.Vsteer_dacs*2*15*pi/180/32767;
    Xgcp = (e*cos(Vcomp)-xyz_p(:,3)).*tan(Hcomp); Ygcp = -xyz_p(:,3).*tan(Vcomp);
    Xgmp = (e*cos(Vmeas)-xyz_p(:,3)).*tan(Hmeas); Ygmp = -xyz_p(:,3).*tan(Vmeas);
    P_Origin_vec = -rot_matrix'*offset_vector; PZ = P_Origin_vec(3);
    n_p = rot_matrix*[0;0;1]; nxp=n_p(1); nyp=n_p(2); nzp=n_p(3);
    deltaX = zeros(numtargets,1); deltaY = zeros(numtargets,1);
    for k=1:numtargets
        gmp_dp=nxp*Xgmp(k)+nyp*Ygmp(k)+nzp*xyz_p(k,3); scale_m=(xyz_t(k,3)-PZ)/gmp_dp;
        Xvmp=scale_m*Xgmp(k); Yvmp=scale_m*Ygmp(k); Zvmp=scale_m*xyz_p(k,3);
        gcp_dp=nxp*Xgcp(k)+nyp*Ygcp(k)+nzp*xyz_p(k,3); scale_c=(xyz_t(k,3)-PZ)/gcp_dp;
        Xvcp=scale_c*Xgcp(k); Yvcp=scale_c*Ygcp(k); Zvcp=scale_c*xyz_p(k,3);
        Vmt=P_Origin_vec+rot_matrix'*[Xvmp;Yvmp;Zvmp]; Vct=P_Origin_vec+rot_matrix'*[Xvcp;Yvcp;Zvcp];
        deltaX(k)=Vmt(1)-Vct(1); deltaY(k)=Vmt(2)-Vct(2);
    end
    DeltaM=sqrt(deltaX.^2+deltaY.^2);
    stats.RMSM=sqrt(mean(DeltaM.^2)); stats.MMAX=max(DeltaM);
    stats.RMS_X=sqrt(mean(deltaX.^2)); stats.RMS_Y=sqrt(mean(deltaY.^2));
    stats.MAX_X=max(abs(deltaX)); stats.MAX_Y=max(abs(deltaY));
end