# LOESS Fitting for Iterative Linearization

Drop-in replacement files for the iterative linearization pipeline. Copy the
contents of this folder into the root of your existing repo to upgrade from the
original piecewise polynomial fitting to LOESS local regression with optional
2D surface refinement.

---

## Installation

Copy everything **inside** this `LOESS/` folder into your project root,
preserving the directory structure:

```
your_repo/
  +functional/calc_rays.m          (modified)
  +functional/calibrate_joint.m    (modified)
  +functional/local_smooth_fit.m   (new)
  +functional/loess_2d_fit.m       (new)
  +functional/register_lsq.m       (new)
  iter_lin.m                        (modified)
  lin_check.m                       (modified)
  run_16567.m                       (new - test script)
  run_16567_sweep.m                 (new - comparison sweep)
  run_register_test.m               (new - registration comparison)
```

This will overwrite 4 existing files and add 6 new ones.

---

## Files

### Modified (4) - overwrite existing files

| File | Change |
|---|---|
| `iter_lin.m` | 3-method fitting selector (`piecewise`, `loess1d`, `loess1d2d`), extracted piecewise code into local function, added post-loop 2D LOESS refinement |
| `lin_check.m` | `num_cycles` changed from 15 to 20 |
| `+functional/calibrate_joint.m` | `functional_solve_projection_mex` changed to `functional.solve_projection` (revert if MEX DLL available) |
| `+functional/calc_rays.m` | Mirror-galvo axis coupling, improved cubic coefficient guard |

### New (3) - add to existing `+functional/` package

| File | Purpose |
|---|---|
| `+functional/local_smooth_fit.m` | 1D LOWESS/LOESS wrapper using `smooth()` |
| `+functional/loess_2d_fit.m` | 2D LOESS surface fit using `fit()` with `'loess'` fittype |
| `+functional/register_lsq.m` | Least-squares registration solver using `lsqcurvefit` |

### Test Scripts (3) - new, optional

| File | Purpose |
|---|---|
| `run_16567.m` | Single-run calibration + registration check on 16567 data |
| `run_16567_sweep.m` | Side-by-side comparison of all three fitting methods |
| `run_register_test.m` | Registration method comparison (register vs register_lsq) |

### Documentation

| File | Contents |
|---|---|
| `CHANGELOG_ITERATIVE_LIN.md` | Full changelog (v2.0.0 and v3.0.0) |
| `iter_lin_comparisons.md` | Design plan for the 3-method architecture |
| `LOESS_2D/FITTING_METHOD_COMPARISON.md` | Results comparing all three methods |
| `LOESS_2D/LOESS_1D_2D Modification.md` | Detailed modification report |
| `LOESS_2D/POST_2D_SPAN_SWEEP.md` | Post-loop 2D span sweep results |
| `LOESS_2D/2D_LOESS_FITTING.md` | Full 2D LOESS experimental report |

---

## Quick Start

After copying files, open `iter_lin.m` and find this block near the top:

```matlab
%% ===== FITTING METHOD SELECTION =====
fit_method = 'loess1d2d';   % <-- CHANGE THIS LINE
```

- `'piecewise'` — Original behavior (15 cycles, no toolbox needed)
- `'loess1d'` — 1D LOESS only (20 cycles)
- `'loess1d2d'` — 1D LOESS + post-loop 2D surface fit (20 cycles, default)

For `'loess1d'` or `'loess1d2d'`, pass `num_cycles = 20` from the caller.

---

## Dependency

Methods `'loess1d'` and `'loess1d2d'` require the **Curve Fitting Toolbox**
(`smooth()` and `fit()`). Method `'piecewise'` uses only base MATLAB.

---

## Performance (Projector 16567)

| Method | Center RMS | Center Max | Left RMS | Right RMS | Avg L/R |
|---|---|---|---|---|---|
| piecewise (15 cyc) | 0.00348 | 0.00993 | 0.01011 | 0.01059 | 0.01035 |
| loess1d (20 cyc) | 0.00302 (-13%) | 0.00825 (-17%) | 0.01008 | 0.01051 | 0.01030 |
| loess1d2d (20 cyc) | **0.00209 (-40%)** | **0.00726 (-27%)** | 0.01002 | 0.01091 | 0.01046 |

All values in inches. Left/right are validation positions not used during calibration.
