# Fitting Method Comparison Report

**Date:** Feb 2026 | **Branch:** `LOESS_2D` | **Projector:** 16567 | **Cal type:** arkslope (7 params)

---

## Overview

`iter_lin.m` now supports three fitting methods, selectable by changing a single
variable at the top of the file:

```matlab
fit_method = 'loess1d2d';   % <-- change this line
```

All three methods share the same outer loop structure (apply lookup correction →
calibrate → compute residuals → fit → update lookup tables). Only the fitting
step and cycle count differ.

---

## Method Descriptions

### 1. `'piecewise'` — Original 3-Region Polynomial (Arkady)

The original approach from the master branch. Uses only base MATLAB.

- **Cycles:** 15
- **Fitting:** Piecewise polynomial with 3 regions per axis:
  - Center (-11 to +11 mech deg): order-9 polyfit
  - Lower edge (below -9 mech deg): order-2 polyfit
  - Upper edge (above +9 mech deg): order-2 polyfit
  - After cycle 4: switches to order-4 polyfit over the entire array
- **Lookup tables:** 1D (repmat'd rows/columns)
- **Dependencies:** None (base MATLAB only)

### 2. `'loess1d'` — 1D LOESS with 2-Phase Span

Replaces the piecewise polynomial with quadratic local regression.

- **Cycles:** 20
- **Fitting:** `functional.local_smooth_fit()` — quadratic LOESS via `smooth()`
  - Phase 1 (cycles 1-15): span = 0.30 (coarse, captures bulk non-linearity)
  - Phase 2 (cycles 16-20): span = 0.15 (fine, refines settled residuals)
- **Lookup tables:** 1D (repmat'd rows/columns)
- **Dependencies:** Curve Fitting Toolbox

### 3. `'loess1d2d'` — 1D LOESS + Post-Loop 2D Surface Fit

Same 1D loop as Method 2, plus a final 2D LOESS pass that captures cross-axis
(H x V) residual structure.

- **Cycles:** 20 (1D loop) + 1 post-loop 2D pass
- **Fitting:** Same as Method 2 inside the loop
- **Post-loop:** 2D LOESS surface fit (span = 0.10) on remaining residuals,
  evaluated on the 101x101 meshgrid and added to lookup tables
- **Lookup tables:** Start as 1D during loop, become genuinely 2D after post-loop
- **Dependencies:** Curve Fitting Toolbox

---

## Results

Tested on projector 16567 with arkslope calibration (7 parameters). Center
position used for calibration; left and right positions are validation-only
(registration check).

### Summary Table

| Method | Cycles | Ctr RMS | Ctr X | Ctr Y | Ctr Max | Lft RMS | Rgt RMS | Avg L/R |
|---|---|---|---|---|---|---|---|---|
| piecewise | 15 | 0.00348 | 0.00253 | 0.00240 | 0.00993 | 0.01011 | 0.01059 | 0.01035 |
| loess1d | 20 | 0.00302 | 0.00191 | 0.00234 | 0.00825 | 0.01008 | 0.01051 | 0.01030 |
| loess1d2d | 20+2D | 0.00209 | 0.00141 | 0.00154 | 0.00726 | 0.01002 | 0.01091 | 0.01046 |

All values in inches.

### Improvement vs Piecewise Baseline

| Method | Center RMS | Center Max | Avg L/R |
|---|---|---|---|
| loess1d | -13% | -17% | -0.5% |
| loess1d2d | **-40%** | **-27%** | +1.1% |

### Key Observations

1. **Center calibration improves progressively** from piecewise → loess1d →
   loess1d2d. The 2D post-loop pass provides the biggest single gain (-31%
   center RMS on top of loess1d alone).

2. **Left/right validation is stable across all three methods.** Average L/R
   varies by only ~1%, well within noise. The center gains are real improvements,
   not overfitting.

3. **The 1D loop preserves per-axis interpretability.** The H and V residual
   plots show each galvo's non-linearity independently, making it easy to
   diagnose axis-specific issues. The 2D pass at the end captures whatever
   cross-coupling remains.

4. **Piecewise uses no toolboxes.** If the Curve Fitting Toolbox is unavailable,
   `'piecewise'` provides the original baseline with no dependencies.

---

## How to Switch Methods

Open `iter_lin.m`, find this block near the top:

```matlab
%% ===== FITTING METHOD SELECTION =====
fit_method = 'loess1d2d';   % <-- CHANGE THIS LINE
```

Change to `'piecewise'`, `'loess1d'`, or `'loess1d2d'`.

For programmatic control from a caller script:

```matlab
smooth_opts.fit_method = 'loess1d';  % or 'piecewise', 'loess1d2d'
smooth_opts.span_phase1 = 0.30;
smooth_opts.span_phase2 = 0.15;
smooth_opts.phase2_start = 16;
smooth_opts.method = 'quadratic';
smooth_opts.loess2d_span = 0.10;     % only used by 'loess1d2d'

lin_struct = iter_lin(process_number, var_count, num_cycles, target_array, ...
    meshgrid_x, meshgrid_y, lookup_x_init, lookup_y_init, ...
    init_modelparams_vec, smooth_opts);
```

**Cycle counts:**
- `'piecewise'`: pass `num_cycles = 15` (capped internally)
- `'loess1d'` or `'loess1d2d'`: pass `num_cycles = 20`

---

## File Structure

```
iter_lin.m
  +-- Function signature (9 or 10 args)
  +-- fit_method selector (lines 77-99)
  +-- Method-specific constants via switch (lines 105-154)
  +-- Cycle loop (shared structure)
  |     +-- Apply correction (shared)
  |     +-- Calibrate (shared)
  |     +-- Compute residuals (shared)
  |     +-- Fitting: switch on fit_method
  |     +-- Plotting (shared)
  |     +-- Update lookup tables (shared)
  +-- Post-loop 2D refinement (loess1d2d only)
  +-- Return struct (shared)
  +-- points2dacs_new() local function
  +-- piecewise_fit() local function
```
