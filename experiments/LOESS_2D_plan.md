# Plan: 2D LOESS Final Surface Fit

## Motivation

After 20 cycles of iterative linearization, `iter_lin.m` produces two 1D correction
curves — one for H (row) and one for V (column) — that are `repmat`'d into 101x101
lookup tables. This assumes the galvo non-linearity is fully separable: H correction
depends only on H angle, V correction depends only on V angle. Any cross-coupling
(H correction that varies with V position, or vice versa) is invisible to the current
approach.

The idea: after the iterative linearization loop finishes, compute residuals at all
target points one final time. These residuals live in 2D (H, V) space. Fit them with
2D LOESS to capture any cross-axis structure the 1D fits missed, then add the fitted
2D surface to the existing 1D-based lookup tables. The result is a genuinely 2D
correction surface evaluated on the 101x101 grid.

---

## Current Data Flow (what we have)

```
iter_lin cycle loop (20 iterations):
  1. Apply lookup correction: interp2(meshgrid, lookup, targets)
  2. Calibrate: solve model params + R/T transform
  3. Project: compute expected DACs from 3D points
  4. Residuals: DH = measured - computed (1D vectors at target H angles)
               DV = measured - computed (1D vectors at target V angles)
  5. 1D fit:  fit_dH = local_smooth_fit(H_targets, DH, H_grid)  → 101 pts
              fit_dV = local_smooth_fit(V_targets, DV, V_grid)  → 101 pts
  6. Expand:  lookup_x = repmat(xraw_new, 101, 1)   ← all rows identical
              lookup_y = repmat(ycolumn_new, 1, 101) ← all cols identical
  7. Repeat
```

---

## Proposed Change

Add a **post-loop 2D refinement step** after the cycle loop exits but before
composing the return struct. This step does NOT change the iterative loop itself.

```
After cycle loop exits:
  1. Recompute residuals at all targets using final params + final 1D lookup tables
     → DH_final(k), DV_final(k) at each target (H_k, V_k)     [~304 scatter pts]
  2. Fit 2D LOESS surfaces:
     surface_dH = loess_2d(H_targets, V_targets, DH_final, H_grid, V_grid, span)
     surface_dV = loess_2d(H_targets, V_targets, DV_final, H_grid, V_grid, span)
     → each is 101x101
  3. Add to existing lookup tables:
     lookup_x = lookup_x + surface_dH   (dacs)
     lookup_y = lookup_y + surface_dV   (dacs)
  4. Return the refined 2D lookup tables
```

---

## Implementation Steps

### Step 1: Create `+functional/loess_2d_fit.m`

New function that performs 2D local regression on scattered (x, y, z) data and
evaluates the fit on a regular grid.

```matlab
function Z_grid = loess_2d_fit(x_data, y_data, z_data, x_grid, y_grid, span)
% LOESS_2D_FIT - 2D local quadratic regression on scattered data
%
%   Inputs:
%     x_data, y_data - N x 1 scatter point coordinates
%     z_data         - N x 1 values to fit
%     x_grid         - 1 x M row vector (grid x-coordinates)
%     y_grid         - P x 1 column vector (grid y-coordinates)
%     span           - fraction of data points in each neighborhood
%
%   Output:
%     Z_grid         - P x M matrix of fitted values on the grid
```

**Approach:** Use MATLAB's `fit()` with `'lowess'` or `'loess'` fittype, which
natively accepts 2D input (two-column X). This is the surface fitting mode that
R2022a supports — the same one that failed for 1D, but here we actually want 2D.

```matlab
ft = fit([x_data(:), y_data(:)], z_data(:), 'loess', 'Span', span);
[Xq, Yq] = meshgrid(x_grid, y_grid);
Z_grid = ft(Xq(:), Yq(:));
Z_grid = reshape(Z_grid, size(Xq));
```

This is the correct use case for `fit()` with `'loess'` — it requires two independent
variables, which is exactly what we have (H angle, V angle).

### Step 2: Modify `iter_lin.m` — add post-loop 2D refinement

After the `end % cycles` line (currently line 382) and before composing the return
struct, insert:

```matlab
%% ===== 2D LOESS refinement of lookup tables =====
% Recompute residuals with the final 1D-based lookup tables:
Hsteer_final = Hangles_ls - interp2(meshgrid_x, meshgrid_y, ...
                    lookup_x, Hangles_ls, Vangles_ls, 'linear');
Vsteer_final = Vangles_ls - interp2(meshgrid_x, meshgrid_y, ...
                    lookup_y, Hangles_ls, Vangles_ls, 'linear');

% Re-calibrate and project to get final computed DACs:
[params_2d, R_2d, T_2d, ~] = functional.calibrate_joint(...
    init_modelparams_vec, cal_type, {[Hsteer_final Vsteer_final]}, {xyz_t});
rot_matrix = R_2d{1};
offset_vector = T_2d{1};
xyz_p_2d = (offset_vector + rot_matrix * xyz_t')';
dacs_2d = points2dacs_new(params_2d, xyz_p_2d);
Hcomp_2d = dacs_2d.dacs(:,1);
Vcomp_2d = dacs_2d.dacs(:,2);

% Residuals in DACs (scattered at target locations):
DH_residual = Hsteer_final - Hcomp_2d;    % N x 1
DV_residual = Vsteer_final - Vcomp_2d;    % N x 1

% Fit 2D LOESS surfaces on the 101x101 grid:
surface_dH = functional.loess_2d_fit(Hsteer_mech, Vsteer_mech, ...
                 DH_residual * 15/32767, Hangle_mechdegrees, ...
                 Vangle_mechdegrees, 0.10);
surface_dV = functional.loess_2d_fit(Hsteer_mech, Vsteer_mech, ...
                 DV_residual * 15/32767, Hangle_mechdegrees, ...
                 Vangle_mechdegrees, 0.10);

% Convert back to DACs and add to lookup tables:
lookup_x = lookup_x + surface_dH * 32767/15;
lookup_y = lookup_y + surface_dV * 32767/15;

% Update final calibration variables for return struct:
params_final = params_2d;
T = [rot_matrix; offset_vector'];
```

**Note on units:** The 2D fit is done in mechanical degrees (same coordinate space as
the 1D fits), then converted back to DACs for the lookup table.

### Step 3: Modify `run_16567.m` / `run_16567_sweep.m` — no changes needed

The downstream code already uses `interp2(meshgrid_x, meshgrid_y, lookup_x, ...)`
which works with any 2D matrix. The registration checks are unchanged.

### Step 4: Flag for `lin_check.m`

`lin_check.m` lines 1406-1407 extract `lookup_x(1, :)` and `lookup_y(:, 1)` assuming
all rows/columns are identical. With true 2D tables, this assumption breaks.

Options:
- **Don't touch lin_check.m yet.** The 1D extraction will still give the "average"
  1D correction (row 1 / col 1), which is fine for diagnostic plots. The actual
  correction applied via `interp2` will use the full 2D table correctly.
- If exact 1D diagnostic plots are needed, add a flag to `iter_lin` return struct
  indicating whether the lookup tables are 1D or 2D.

**Recommendation:** Leave `lin_check.m` as-is for now. It still works — the 1D
slice is a valid diagnostic, just not the whole picture.

---

## Parameters

| Parameter | Value | Rationale |
|---|---|---|
| 2D LOESS span | 0.10 | Small span to capture local 2D structure. The residuals are already small and smooth after 20 cycles of 1D correction, so a tight span won't overfit. |
| Method | `'loess'` (quadratic) | Quadratic captures curvature in the cross-coupling surface. |
| Grid | 101 x 101 | Same as existing meshgrid ([-32767, 32767] DACs = [-15, 15] mech deg). |
| Targets | ~304 scatter points | Same center-scan targets used during iterative linearization. |

---

## Risks and Mitigations

1. **304 points on a 101x101 grid is sparse.** The targets only cover a subset of
   the full scan field. LOESS with span=0.10 means ~30 nearest neighbors per fit
   point, which is adequate. At grid edges far from any target, `fit()` will
   extrapolate — monitor edge behavior.

2. **Overfitting.** If span is too small, the 2D surface will track noise. Start with
   0.10 and increase if left/right registration degrades.

3. **Performance.** `fit()` with `'loess'` on 304 points evaluated at 10201 grid
   points will take a few seconds. Acceptable since it runs once after the loop, not
   per-cycle.

---

## Validation

Run the existing sweep comparing:
- **Before:** 1D repmat lookup tables (current)
- **After:** 1D + 2D LOESS refinement

Check center RMS (should stay the same or improve slightly) and especially left/right
RMS (the main potential beneficiary of cross-coupling correction).
