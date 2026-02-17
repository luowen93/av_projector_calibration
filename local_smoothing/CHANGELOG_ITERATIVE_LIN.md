# Changelog - Iterative Linearization

## [2.1.0] - 2026-02-17

### Changed - local_smooth_fit lookup table approach

Refactored `+functional/local_smooth_fit.m` to use a two-stage evaluation:
1. `smooth()` builds LOWESS/LOESS model at data points
2. Duplicate x-values collapsed via `unique`/`accumarray`
3. Interpolated to a fixed 100-point grid over [-15, 15] via pchip
4. Final interpolation from lookup table to requested evaluation points

This two-stage approach is MEX-friendly since `smooth()` returns a numeric vector
and no fit object is needed at evaluation time.

### Changed - Mirror-galvo axis coupling in calc_rays

`+functional/calc_rays.m` now tilts the X mirror rest normal by the delta rotation
between the nominal galvo axis `[0,0,-1]` and the actual X galvo axis. Also improved
the cubic coefficient guard to handle all-zeros and NaN cases.

### Changed - iter_lin optional smooth_opts parameter

`iter_lin.m` now accepts an optional 10th argument `smooth_opts` struct to override
the default 2-phase span schedule. Added `arkdir` (var_count=3) calibration type.

### Changed - Sweep script per-config var_count

`run_16567_sweep.m` updated with per-config `var_count` field and 4 configs comparing
linear vs quadratic LOESS across `arkdir` (3 params) and `arkslope` (7 params).

### Performance - arkslope improves left/right generalization

| Config | Method | Cal Type | Ctr RMS | Left RMS | Right RMS |
|---|---|---|---|---|---|
| L7-arkdir | linear | 3 params | 0.00305 | 0.01361 | 0.01375 |
| **L7-arkslope** | **linear** | **7 params** | **0.00315** | **0.00968** | **0.01028** |
| Q7-arkdir | quadratic | 3 params | 0.00301 | 0.01366 | 0.01375 |
| **Q7-arkslope** | **quadratic** | **7 params** | **0.00302** | **0.01006** | **0.01048** |

`arkslope` (7 params) reduces left/right RMS by ~30% compared to `arkdir` (3 params).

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
