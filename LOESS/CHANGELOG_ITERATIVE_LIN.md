# Changelog - Iterative Linearization

## [3.0.0] - 2026-02-23

### Changed - Selectable Fitting Methods

`iter_lin.m` now supports three fitting methods switchable via a single variable
(`fit_method`) at the top of the file. All three share the same outer loop
(apply correction, calibrate, compute residuals, fit, update lookup tables) and
differ only in the fitting step and cycle count.

**Methods:**
- `'piecewise'` — Original 3-region polynomial (Arkady), 15 cycles
- `'loess1d'` — 1D LOESS with 2-phase span schedule, 20 cycles
- `'loess1d2d'` — 1D LOESS + post-loop 2D LOESS surface fit, 20 cycles (default)

**Modified files:**
- `iter_lin.m`
  - Added `fit_method` selector block with commented descriptions of all methods
  - Added `switch` block for method-specific constants (cycle count, polyfit
    orders / LOESS span parameters)
  - Added `switch` block inside the cycle loop to branch between `piecewise_fit()`
    and `functional.local_smooth_fit()`
  - Post-loop 2D LOESS refinement now conditional on `fit_method == 'loess1d2d'`
  - Extracted original ~120-line piecewise polynomial code into local function
    `piecewise_fit()` at bottom of file
  - `fit_method` can be overridden programmatically via `smooth_opts.fit_method`
- `run_16567_sweep.m` — Updated to compare all three methods side-by-side with
  per-config `fit_method`, `num_cycles`, and `var_count`

### Performance Comparison (projector 16567, arkslope 7 params)

| Method | Ctr RMS | Ctr Max | Lft RMS | Rgt RMS | Avg L/R |
|---|---|---|---|---|---|
| piecewise (15 cyc) | 0.00348 | 0.00993 | 0.01011 | 0.01059 | 0.01035 |
| loess1d (20 cyc) | 0.00302 (-13%) | 0.00825 (-17%) | 0.01008 | 0.01051 | 0.01030 |
| loess1d2d (20 cyc, 2D=0.10) | **0.00209 (-40%)** | **0.00726 (-27%)** | 0.01002 | 0.01091 | 0.01046 |

All values in inches. Left/right are validation positions (not used during calibration).

---

## [2.0.0] - 2026-02-17

### Changed - LOESS Local Regression Replacement

Replaced the piecewise 3-region polynomial curve fit in `iter_lin.m` with 1D local
regression (LOESS) via the Curve Fitting Toolbox `smooth()` function. Uses a 2-phase
span schedule for stability and accuracy.

**Modified files:**
- `iter_lin.m` - Removed ~120 lines of piecewise polyfit code (order-9 center,
  order-2 edges, order-4 after cycle 4). Replaced with 2 calls to
  `functional.local_smooth_fit()` using adaptive span:
  - Cycles 1-15: quadratic LOESS, span = 0.30 (coarse)
  - Cycles 16-20: quadratic LOESS, span = 0.15 (fine refinement)
- `+functional/calibrate_joint.m` - Switched `functional_solve_projection_mex` to
  `functional.solve_projection` (pure MATLAB fallback; revert if MEX is available)
- `lin_check.m` - Updated `num_cycles` from 15 to 20

**New files:**
- `+functional/local_smooth_fit.m` - Wrapper around `smooth()` for 1D LOWESS/LOESS
  with support for arbitrary evaluation grids and duplicate x-value handling

**All callers of `iter_lin` should now pass `num_cycles = 20`** (was 15) to get the
full 2-phase benefit.

**New dependency:** Curve Fitting Toolbox (for `smooth()`)

### Performance (projector 16567)

| Metric | Old (piecewise poly, 15 cycles) | New (LOESS, 20 cycles) |
|---|---|---|
| Center RMS Total | 0.00366 in | 0.00317 in (**-14%**) |
| Center RMS X | 0.00246 in | 0.00175 in |
| Center RMS Y | 0.00270 in | 0.00265 in |
| Center Max Total | 0.01080 in | 0.00901 in |
| Left RMS Total | 0.01419 in | 0.01396 in |
| Right RMS Total | 0.01355 in | 0.01369 in |

### Added - Test and validation scripts

- `run_16567.m` - Runs iterative linearization + registration checks on 16567 data
- `run_16567_sweep.m` - Parameter sweep across LOESS configurations
- `local_smoothing.md` - Integration report documenting all changes
- `local_smoothing/` - Packaged folder with all modified/new files and zip archive
