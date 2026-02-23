# LOESS 1D + 2D Modification Report

**Date:** Feb 2026 | **Branch:** `LOESS_2D` (from `master` @ `39b2ed2`)

---

## Overview

Replaced the piecewise 3-region polynomial curve fit in `iter_lin.m` with 1D LOESS
local regression (20 cycles, 2-phase span schedule), followed by a single-pass 2D
LOESS surface fit that captures cross-axis (H x V) residual structure. The result is
a genuinely 2D correction lookup table.

**To run calibration:** Call `iter_lin()` — it executes the full pipeline (1D loop +
2D refinement) and returns solved lookup tables, model parameters, and R/T transform.
The caller script (`lin_check.m` or `run_16567.m`) handles data loading, invocation,
and post-calibration registration checks.

---

## Modified Files (4)

### 1. `iter_lin.m`

**Signature change:** Added optional 10th argument `smooth_opts` struct.

```matlab
% Old:
function return_struct = iter_lin(process_number, var_count, num_cycles, ...
    target_array, meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, ...
    init_modelparams_vec)

% New:
function return_struct = iter_lin(process_number, var_count, num_cycles, ...
    target_array, meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, ...
    init_modelparams_vec, smooth_opts)
```

When called with 9 arguments (original signature), defaults are used. The optional
`smooth_opts` struct supports fields: `span_phase1`, `span_phase2`, `phase2_start`,
`method`, `loess2d_span`.

**Changes inside the cycle loop:**

Removed ~120 lines of piecewise polynomial fitting code:
- Order-9 polyfit for center region
- Order-2 polyfit for edge regions
- Order-4 polyfit after cycle 4
- Region splitting logic (buttpoints, subarrays)

Replaced with 2 calls to `functional.local_smooth_fit()`:

```matlab
if cycle < smooth_refine_cycle
    smooth_span = smooth_span_coarse;   % 0.30 for cycles 1-15
else
    smooth_span = smooth_span_fine;     % 0.15 for cycles 16-20
end

fit_dH = functional.local_smooth_fit(HdH_arr(:,1), HdH_arr(:,2), ...
                                      Hangle_mechdegrees, smooth_span, smooth_method);
fit_dV = functional.local_smooth_fit(VdV_arr(:,1), VdV_arr(:,2), ...
                                      Vangle_mechdegrees, smooth_span, smooth_method);
```

The lookup table update (repmat of 1D vectors → 101x101 grids) is unchanged.

**Post-loop 2D LOESS refinement (new block after cycle loop):**

After the 1D loop completes, residuals are recomputed at all target points using the
final 1D lookup tables. These scattered (H, V) residuals are fitted as 2D surfaces
using `functional.loess_2d_fit()` and added to the lookup tables:

```matlab
% Fit 2D surfaces on the 101x101 grid:
surface_dH = functional.loess_2d_fit(H_targets, V_targets, DH_residuals, ...
                 H_grid, V_grid, loess2d_span);
surface_dV = functional.loess_2d_fit(H_targets, V_targets, DV_residuals, ...
                 H_grid, V_grid, loess2d_span);

% Add to lookup tables (now genuinely 2D):
lookup_x = lookup_x + surface_dH * 32767/15;
lookup_y = lookup_y + surface_dV * 32767/15;
```

Controlled by `smooth_opts.loess2d_span` (default 0.10, set to 0 to skip).

**Other changes:**
- MEX call `functional_solve_projection_mex` → `functional.solve_projection`
- Added `arkdir` calibration type for `var_count = 3`
- Added `batchStartupOptionUsed` guard on interactive pause

### 2. `+functional/calibrate_joint.m`

Single line change (line 283):

```matlab
% Old:
[dacs_i, ~] = functional_solve_projection_mex(params_temp, xi_ags, 4, false);

% New:
[dacs_i, ~] = functional.solve_projection(params_temp, xi_ags, 4, false);
```

Switches from MEX to pure MATLAB fallback. Revert if MEX DLL is available.

### 3. `+functional/calc_rays.m`

Mirror-galvo axis coupling: tilts X mirror rest normal by the delta rotation between
the nominal galvo axis `[0,0,-1]` and the actual X galvo axis. Also improved the
cubic coefficient guard to handle all-zeros and NaN cases.

### 4. `lin_check.m`

Single line change (line 279):

```matlab
% Old:
num_cycles = 15;

% New:
num_cycles = 20;
```

Required for the 2-phase span schedule (phase 2 runs cycles 16-20).

---

## New Files (2)

### 1. `+functional/local_smooth_fit.m` (49 lines)

1D LOWESS/LOESS wrapper. Builds a smoothed model at data points using `smooth()`,
collapses duplicate x-values, interpolates to a fixed 100-point lookup table over
[-15, 15] via pchip, then interpolates to the requested evaluation grid.

```matlab
function fit_values = local_smooth_fit(x_data, y_data, x_eval, span, method)
%   method: 'linear' (LOWESS) or 'quadratic' (LOESS)
%   Returns: 1 x M row vector of fitted values
```

**Dependency:** Curve Fitting Toolbox (`smooth()`).

### 2. `+functional/loess_2d_fit.m` (23 lines)

2D LOESS surface fit wrapper. Fits a quadratic LOESS surface to scattered (x, y, z)
data using `fit()` and evaluates on a regular meshgrid.

```matlab
function Z_grid = loess_2d_fit(x_data, y_data, z_data, x_grid, y_grid, span)
%   Returns: P x M matrix of fitted values on the grid
```

**Dependency:** Curve Fitting Toolbox (`fit()` with `'loess'` fittype).

---

## Default Parameters

| Parameter | Value | Location |
|---|---|---|
| 1D phase 1 span | 0.30 | `iter_lin.m` (cycles 1-15) |
| 1D phase 2 span | 0.15 | `iter_lin.m` (cycles 16-20) |
| 1D method | quadratic (LOESS) | `iter_lin.m` |
| Phase 2 start cycle | 16 | `iter_lin.m` |
| Total cycles | 20 | `lin_check.m`, callers |
| Post-loop 2D span | 0.10 | `iter_lin.m` |

---

## Performance (Projector 16567, arkslope 7 params)

| Metric | Original (piecewise poly, 15 cycles) | 1D LOESS only (20 cycles) | 1D + post-2D 0.10 |
|---|---|---|---|
| Center RMS | 0.00366 | 0.00302 (−18%) | 0.00209 (**−43%**) |
| Center Max | 0.01080 | 0.00825 (−24%) | 0.00726 (**−33%**) |
| Left RMS | 0.01419 | 0.01008 (−29%) | 0.01002 (−29%) |
| Right RMS | 0.01355 | 0.01051 (−22%) | 0.01091 (−19%) |
| Avg L/R | 0.01387 | 0.01030 (−26%) | 0.01047 (**−25%**) |

All values in inches. Left/right are validation positions (not used during calibration).

---

## New Dependency

**Curve Fitting Toolbox** — required for `smooth()` (1D) and `fit()` (2D).
