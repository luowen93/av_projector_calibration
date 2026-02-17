# Changelog - Iterative Linearization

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
