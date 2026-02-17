function return_struct = iter_lin(process_number, var_count, num_cycles, target_array, meshgrid_x, meshgrid_y, ...
                                 lookup_x_init, lookup_y_init, init_modelparams_vec, smooth_opts)
% iter_lin.m - Iterative Linearization Process.  Optionally runs final
%              calibration at the end.

% Inputs: 
% 
%                var_count - the number of unknown variable parameters
%                            to be solved by the calibration solver
%                            at each linearization iteration: 

%                            var_count = 7. (cal_type = 'arkslope')
%                            Variables: 
%                            LaserInputRayThetaRadians (epsilon)
%                            LaserInputRayPhiRadians   (gamma)
%                            LaserInputRayYMM          (fy)
%                            LaserInputRayZMM          (fz)
%                            XGalvoAxisPhiRadians      (rho)
%                            XGalvoRadiansPerCount     (slopeX)
%                           YGalvoRadiansPerCount     (slopeY)


%                            var_count = 5. (cal_type = 'arkdirslope')
%                            Variables: 
%                            LaserInputRayThetaRadians (epsilon)
%                            LaserInputRayPhiRadians   (gamma)
%                            XGalvoAxisPhiRadians      (rho)
%                            XGalvoRadiansPerCount     (slopeX)
%                            YGalvoRadiansPerCount     (slopeY)

% 
%          targets data    - in the dac short format (m x 5) in the world
%                            coordinate system:
%                            (X, Y, Z, dacH, dacV).

%    galvo non-linearity   - in a form of 4 matrices:
%          lookup tables     meshgrid_x, meshgrid_y, lookup_x_init, 
%                            and lookup_y_init.  
%                            The lookup_x_init and lookup_y_init usually
%                            contain all zeros.
%                            in the local foder with "Fitting".

%     init_modelparams_vec - inputted modelparameters vector, format (1 x 41).
%                             It includes nominal values for constants and 
%                             and variables parameters.

%  Outputs:                - a return_struct containing iteration results:

%                               - final lookup tables.
%      
%                               - a final solved transform.

%                               - a final set of new modelparameters

%                               - OKflag


%                         Units are inches.

%************************************************************************

% Author:  A.Savikovsky, Jan-26-2026

% Revised:

%#########################################################################

% Process figures:

fig_x = figure('NumberTitle', 'off', 'Name', 'H Fit' , 'MenuBar', 'none', 'Units', 'normalized', 'Position', [0.016  0.043    0.475    0.475]);
fig_y = figure('NumberTitle', 'off', 'Name', 'V Fit' , 'MenuBar', 'none', 'Units', 'normalized', 'Position', [0.510  0.043    0.475    0.475]);

%########################################################################

% LINEARIZATION CONSTANTS:

% Local regression smoothing parameters (overridable via smooth_opts):
if nargin >= 10 && ~isempty(smooth_opts)
    smooth_span_coarse  = smooth_opts.span_phase1;
    smooth_span_fine    = smooth_opts.span_phase2;
    smooth_refine_cycle = smooth_opts.phase2_start;
    smooth_method       = smooth_opts.method;
else
    smooth_span_coarse  = 0.30;    % span for initial cycles (30%)
    smooth_span_fine    = 0.15;    % span for refinement cycles (15%)
    smooth_refine_cycle = 16;      % cycle at which to switch to fine span
    smooth_method       = 'quadratic'; % 'linear' (lowess) or 'quadratic' (loess)
end

% Bracket margins for the whole angular arrays span to assure generation of satisfactory fits:

H_min_margin = -12.5; % (mech. degrees)  -13.5
H_max_margin = +12.5; % (mech. degrees)   +13.5
V_min_margin = -12.5; % (mech. degrees)   -13.5
V_max_margin = +12.5; % (mech. degrees)   +13.5

%@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

if var_count == 7
   cal_type = 'arkslope';
elseif var_count == 3
   cal_type = 'arkdir';
else % assume 'arkdirslope'
   cal_type = 'arkdirslope';
end

% parsing the target_array:

xyz_t      = target_array(:,1:3);
Hangles_ls = target_array(:,4);
Vangles_ls = target_array(:,5);

num_targets = size(target_array, 1);

lookup_x = lookup_x_init;
lookup_y = lookup_y_init;

%^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

 Hangle_dacs = meshgrid_x(1, :); % (Angular range in dacs), raw vector
 Hangle_mechdegrees = Hangle_dacs*15/32767;
 Hnum_angles = length(Hangle_mechdegrees);

 Vangle_dacs = (meshgrid_y(:, 1))'; % (Angular range in dacs), raw vector
 Vangle_mechdegrees = Vangle_dacs*15/32767;
 Vnum_angles = length(Vangle_mechdegrees);

% *********  ITERATIVE LINEARIZATION CYCLE LOOPS:    **********

for cycle = 1 : num_cycles

   fprintf('\n');
   fprintf('PROCESS %d.  STARTING LINEARIZATION CYCLE  # %d...\n', process_number, cycle);   

   % Applying the inversed non-linearity correction by applying a fitting lookup 
   % Perform 2D interpolation (vectorized usage):

   Hsteer_dacs = Hangles_ls - interp2(meshgrid_x, meshgrid_y, ...
                         lookup_x, Hangles_ls, Vangles_ls, 'linear');
   Vsteer_dacs = Vangles_ls - interp2(meshgrid_x, meshgrid_y, ...
                         lookup_y, Hangles_ls, Vangles_ls, 'linear');


   steer_dacs = [Hsteer_dacs Vsteer_dacs];  % n x 2

   % Calibration Solver
   %*****************************

   % use of the functional.calibrate_joint to
   % solve the transformation between the world coordinate system and the
   % projector coordinate system and to solve for the unknown model parameters
   % listed in the cal_type.

   %*******************************************************************

   % Run the final Calibration Solver:
   
   
   [params_final, R_final, T_final, mean_error_final] = functional.calibrate_joint(...
                        init_modelparams_vec, cal_type, {steer_dacs}, {xyz_t}); %#ok<ASGLU>


   %  Note: offset_vector is (3 x 1)

   % Computed Transform:

   rot_matrix = R_final{1};
   offset_vector = T_final{1};

   T = [rot_matrix; offset_vector'];

   %######################################################################

   %********************* Computing discrepancies at targets

   % Composing n x 3 array of point vectors for using with projecting algorithm:

   % %########################################################################

   % Transforming points from the object's coordinate frame to the projector's 

   %########################################################################

   %  (n x 3) format:
   % object_points = xyz_t;

   % Points in Projector's frame:

   xyz_p_transposed = offset_vector + rot_matrix*xyz_t'; % (3 x n)

   xyz_p = xyz_p_transposed';

   %########################################################################

   % Running Projection Solver:

   dacs_struct = points2dacs_new(params_final, xyz_p);

   if dacs_struct.status ~= 0 % error
      return_struct.OKflag = 0;
      return_struct.error_str = dacs_struct.error_str;
      fprintf('\n');
      fprintf('COMPUTATION ERROR: %s\n\n', return_struct.error_str);
      return_struct.erhandle = msgbox(return_struct.error_str, 'Data Error', 'error', 'modal');
      return
   else
      dacs_arr = dacs_struct.dacs;
   end

   Hangles_ls_comp =  dacs_arr(:,1); % column vector
   Vangles_ls_comp =  dacs_arr(:,2); % column vector

   %^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

   % convert to mechanical degrees:

   Hcomp_mech = Hangles_ls_comp*15/32767;
   Vcomp_mech = Vangles_ls_comp*15/32767;
  
   % reshape to column vectors for sure:
   Hcomp_mech = Hcomp_mech(:);
   Vcomp_mech = Vcomp_mech(:);

   Hsteer_mech = Hsteer_dacs*15/32767;
   Vsteer_mech = Vsteer_dacs*15/32767;

   % reshape to column vectors for sure:
   Hsteer_mech = Hsteer_mech(:);
   Vsteer_mech = Vsteer_mech(:);

   %^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

   % convert to optical radians:

   Hcomp = Hcomp_mech*2*pi/180;
   Vcomp = Vcomp_mech*2*pi/180;

   Hmeas = Hsteer_mech*2*pi/180;
   Vmeas = Vsteer_mech*2*pi/180;

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   
   % angular residuals in mech.degrees
   DH = Hsteer_mech - Hcomp_mech;
   DV = Vsteer_mech - Vcomp_mech;

   HdH_arr = [Hsteer_mech DH];
   VdV_arr = [Vsteer_mech DV];

   %**********************************************************************
   % Checking range margins for angular arrays:

   H_min = min(HdH_arr(:,1));
   V_min = min(VdV_arr(:,1));
   H_max = max(HdH_arr(:,1));
   V_max = max(VdV_arr(:,1));

   if (H_min > H_min_margin) || (H_max < H_max_margin) || (V_min > V_min_margin) || (V_max < V_max_margin)
      fprintf('Projecting H angle variation (mech. degrees):  Max. H angle = %-+10.4f, Min. H angle = %-+10.4f\n\n', H_max, H_min);
      fprintf('Projecting V angle variation (mech. degrees):  Max. V angle = %-+10.4f, Min. V angle = %-+10.4f\n\n', V_max, V_min);
      return_struct.OKflag = 0; 
      return_struct.error_str = ['Measured angles do not cover sufficient scan region (min. +- ' num2str(H_max_margin) ' degrees) to compute fits! See console window.'];
      return
   end

   %***********************************************************************

   % Local regression fits (in mechanical degrees):

   if cycle < smooth_refine_cycle
       smooth_span = smooth_span_coarse;
   else
       smooth_span = smooth_span_fine;
   end

   fit_dH = functional.local_smooth_fit(HdH_arr(:,1), HdH_arr(:,2), ...
                                         Hangle_mechdegrees, smooth_span, smooth_method);

   fit_dV = functional.local_smooth_fit(VdV_arr(:,1), VdV_arr(:,2), ...
                                         Vangle_mechdegrees, smooth_span, smooth_method);

   %$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
   % PLOTTING
   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

   nmb = sprintf('Process #  = %d, Cycle #  = %d', process_number, cycle);

   % Plotting H angular discrepancies and the fit:
 
   figure(fig_x); 
   plot(HdH_arr(:,1),HdH_arr(:,2), '.b', 'MarkerSize' , 6);
   title(['H angular fit at targets.  ' nmb], 'FontWeight', 'bold');
   if cycle == 1
      axis([-15, 15, -0.02, 0.02]);
   else
      axis([-15, 15, -0.01, 0.01]);
   end
   set(gca, 'xtick', [-15.0 -12.5 -10.0 -7.5 -5.0 -2.5 0.0 2.5 5.0 7.5 10.0 12.5 15.0]);
   xlabel('X Galvo Angle, mech. degrees');
   ylabel('H Angular Residuals, mech. degrees');
   grid on;
   hold on;
   plot(Hangle_mechdegrees,fit_dH,'r');
   hold off;

   % **************************************************************************

   % Plotting V angular discrepancies and the fit:
  
   figure(fig_y);
   plot(VdV_arr(:,1),VdV_arr(:,2),'.g', 'MarkerSize' , 6);
   title(['V angular fit at targets.  ' nmb], 'FontWeight', 'bold');
   if cycle == 1
      axis([-15, 15, -0.02, 0.02]);
   else
      axis([-15, 15, -0.01, 0.01]);
   end
   set(gca, 'xtick', [-15.0 -12.5 -10.0 -7.5 -5.0 -2.5 0.0 2.5 5.0 7.5 10.0 12.5 15.0]);
   xlabel('Y Galvo Angle, mech. degrees');
   ylabel('V Angular Residuals, mech. degrees');
   grid on;
   hold on;
   plot(Vangle_mechdegrees,fit_dV,'m');
   hold off;

   %#####################################################################

   % Converting fitting vectors to dacs:

   fit_dH_dacs = fit_dH*32767/15;
   fit_dV_dacs = fit_dV*32767/15;


   %  ************* Correcting Global Lookup Tables

   % New first raw of the lookup_x:

   xraw_new = zeros(1, Hnum_angles);

   for m = 1 : Hnum_angles
        xraw_new(m) = lookup_x(1, m) + fit_dH_dacs(m);
   end

   % New first column of the lookup_y:

   ycolumn_new = zeros(Vnum_angles, 1);

   for n = 1 : Vnum_angles
        ycolumn_new(n) = lookup_y(n, 1) + fit_dV_dacs(n);
   end

   %^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

   % Updating 2D correction lookup tables. They have repeated rows and 
   % columns, so, effectively, they work like single-dimentional lookups on a
   % 2D mesh grid.

   % units are dacs:
   lookup_x = repmat(xraw_new, Hnum_angles, 1);
   lookup_y = repmat(ycolumn_new, 1, Vnum_angles);

   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   %##########################################################################
   %########################################################################

   % TEMPORARILY: 

%   To make pause at the end of the first 2 cycles  and the last cycle and to be able to take a
%   snapshot of the screen as needed:

   if ~batchStartupOptionUsed && ((cycle == 1) || (cycle == 2) || (cycle == num_cycles))

       msgbox('Hit any key TWICE to continue');
       pause;

   end

   %##########################################################################
   %##########################################################################
   %#########################################################################

end % cycles

delete(fig_x);
delete(fig_y);

%% ===== 2D LOESS refinement of lookup tables =====

% Determine 2D span from smooth_opts (0 or absent = skip 2D refinement):
if nargin >= 10 && ~isempty(smooth_opts) && isfield(smooth_opts, 'loess2d_span')
    loess2d_span = smooth_opts.loess2d_span;
else
    loess2d_span = 0.10;  % default
end

if loess2d_span > 0

    fprintf('\nStarting 2D LOESS refinement of lookup tables (span = %.2f)...\n', loess2d_span);

    % Recompute residuals with the final 1D-based lookup tables:
    Hsteer_2d = Hangles_ls - interp2(meshgrid_x, meshgrid_y, ...
                        lookup_x, Hangles_ls, Vangles_ls, 'linear');
    Vsteer_2d = Vangles_ls - interp2(meshgrid_x, meshgrid_y, ...
                        lookup_y, Hangles_ls, Vangles_ls, 'linear');

    % Re-calibrate and project to get final computed DACs:
    [params_2d, R_2d, T_2d, ~] = functional.calibrate_joint(...
        init_modelparams_vec, cal_type, {[Hsteer_2d Vsteer_2d]}, {xyz_t});

    rot_matrix = R_2d{1};
    offset_vector = T_2d{1};
    xyz_p_2d = (offset_vector + rot_matrix * xyz_t')';

    dacs_2d_struct = points2dacs_new(params_2d, xyz_p_2d);
    if dacs_2d_struct.status ~= 0
       return_struct.OKflag = 0;
       return_struct.error_str = dacs_2d_struct.error_str;
       fprintf('2D refinement projection failed: %s\n', return_struct.error_str);
       return
    end

    Hcomp_2d = dacs_2d_struct.dacs(:,1);
    Vcomp_2d = dacs_2d_struct.dacs(:,2);

    % Residuals in DACs at scattered target locations:
    DH_residual_dacs = Hsteer_2d - Hcomp_2d;
    DV_residual_dacs = Vsteer_2d - Vcomp_2d;

    % Convert target steer angles and residuals to mech. degrees for fitting:
    Hsteer_2d_mech = Hsteer_2d * 15/32767;
    Vsteer_2d_mech = Vsteer_2d * 15/32767;
    DH_residual_mech = DH_residual_dacs * 15/32767;
    DV_residual_mech = DV_residual_dacs * 15/32767;

    % Fit 2D LOESS surfaces on the 101x101 grid (in mech. degrees):
    surface_dH_mech = functional.loess_2d_fit(Hsteer_2d_mech, Vsteer_2d_mech, ...
                         DH_residual_mech, Hangle_mechdegrees, ...
                         Vangle_mechdegrees, loess2d_span);

    surface_dV_mech = functional.loess_2d_fit(Hsteer_2d_mech, Vsteer_2d_mech, ...
                         DV_residual_mech, Hangle_mechdegrees, ...
                         Vangle_mechdegrees, loess2d_span);

    % Convert back to DACs and add to lookup tables:
    lookup_x = lookup_x + surface_dH_mech * 32767/15;
    lookup_y = lookup_y + surface_dV_mech * 32767/15;

    % Update final calibration variables:
    params_final = params_2d;
    T = [rot_matrix; offset_vector'];

    fprintf('2D LOESS refinement complete.\n');

else
    fprintf('\n2D LOESS refinement skipped (span = 0).\n');
end

fprintf('2D LOESS refinement complete (span = %.2f).\n', loess2d_span);

%% =========================================================

% Composing return struct from the last iteration results:

return_struct.lookup_x = lookup_x;
return_struct.lookup_y = lookup_y;

return_struct.Hcomp = Hcomp;
return_struct.Vcomp = Vcomp;
return_struct.Hmeas = Hmeas;
return_struct.Vmeas = Vmeas;

return_struct.xyz_t = xyz_t;
return_struct.xyz_p = xyz_p;

return_struct.final_transform = T;
return_struct.rot_matrix = rot_matrix;
return_struct.offset_vector = offset_vector;

return_struct.final_modelparams_vec = params_final;

return_struct.OKflag = 1;

end % function

%*************************************************************************

function newdacs_struct  = points2dacs_new(params,points)
   
   [dacs, flag_struct] = functional.solve_projection(params, points, 3, false);

   newdacs_struct.dacs = dacs;
   newdacs_struct.status = flag_struct.value; % 0 -success, 1 - failure
   newdacs_struct.error_str = flag_struct.desc;
end

