# LOESS 1D Curve Fit Replacement Plan

## Goal

Replace the piecewise 3-region polynomial curve fit in `iter_lin.m` with a single
1D local regression fit via the wrapper `local_smooth_fit.m`, using a span of 0.1
(10%). Everything else (plots, lookup table updates, outputs) stays identical.

---

## New File: `local_smooth_fit.m`

A thin wrapper around the Curve Fitting Toolbox `fit()` function:

```matlab
fit_values = local_smooth_fit(x_data, y_data, x_eval, span, method)
```

- `method = 'linear'`    — uses `'lowess'` (locally weighted linear regression)
- `method = 'quadratic'` — uses `'loess'`  (locally weighted quadratic regression)
- Handles sorting internally, returns a 1 x M row vector at the evaluation points.

---

## What Currently Exists

Inside the `for cycle = 1 : num_cycles` loop in `iter_lin.m`, the fitting pipeline is:

1. **Inputs to the fit** (lines 267-272):
   - `HdH_arr` = `[Hsteer_mech, DH]` — scatter data, N x 2 (angle vs residual)
   - `VdV_arr` = `[Vsteer_mech, DV]` — same for V axis

2. **Subarray extraction** (lines 292-329):
   - Splits data into lower/upper edge regions for low-order fits

3. **Six polyfit calls** (lines 340-369):
   - `p_whole_H` — order 9, full H range
   - `second_p_whole_H` — order 4, full H range (used after cycle 4)
   - `p_lower_H`, `p_upper_H` — order 2, edge regions
   - Same 3 for V axis

4. **Piecewise evaluation** (lines 377-413):
   - For cycles 1-4: evaluates a 3-piece composed fit at `Hangle_mechdegrees` / `Vangle_mechdegrees`
     - Below buttpoint_lower (-11 deg): low-order edge fit
     - Between buttpoints: high-order fit
     - Above buttpoint_upper (+11 deg): low-order edge fit
   - For cycles 5+: evaluates `second_p_whole_H/V` (order 4) everywhere

5. **Outputs** (consumed downstream unchanged):
   - `fit_dH` — 1 x Hnum_angles row vector (mech degrees)
   - `fit_dV` — 1 x Vnum_angles row vector (mech degrees)

---

## What Changes in `iter_lin.m`

### Constants to remove (lines 77-121)

Delete or comment out all of these — they become unused:

```
Polyfit_order, buttpoint_lower, buttpoint_upper, low_fit_edge_lower,
low_fit_edge_upper, low_order_ends, cycle_threshold, low_order_whole
```

### New constants to add

```matlab
smooth_span  = 0.1;          % smoothing span (fraction of data, 10%)
smooth_method = 'quadratic';  % 'linear' or 'quadratic' local regression
```

### Code blocks to remove (inside the loop)

| Lines     | What it does                          | Why it's removed                          |
|-----------|---------------------------------------|-------------------------------------------|
| 292-329   | Build lower/upper subarrays           | Local regression doesn't need regions     |
| 340-369   | Six `polyfit` calls                   | Replaced by 2 `local_smooth_fit()` calls  |
| 377-413   | Piecewise `polyval` evaluation loops  | Replaced by same 2 calls                  |

### New code to insert (replacing lines 292-413)

```matlab
fit_dH = local_smooth_fit(HdH_arr(:,1), HdH_arr(:,2), ...
                           Hangle_mechdegrees, smooth_span, smooth_method);

fit_dV = local_smooth_fit(VdV_arr(:,1), VdV_arr(:,2), ...
                           Vangle_mechdegrees, smooth_span, smooth_method);
```

That's it. `fit_dH` and `fit_dV` are the same row vectors as before, and everything
downstream (DAC conversion, lookup table update, plots) works unchanged.

---

## What Does NOT Change

- The `for cycle` loop structure
- The inverse non-linearity correction (lines 162-165)
- The calibration solver call (line 183)
- The projection solver / residual computation (lines 220-269)
- The range margin check (lines 276-288)
- The plotting section (lines 419-457) — still plots `HdH_arr` scatter + `fit_dH` overlay
- The DAC conversion and lookup table update (lines 463-493)
- The return struct (lines 522-539)
- `lin_check.m`, `registration_check.m`, `calibration_check.m` — untouched
- All `+functional`, `+utils`, `+quat`, `+av` packages — untouched

---

## Summary of Changes

```
Files changed:  iter_lin.m (modified), local_smooth_fit.m (new)
Lines removed:  ~120 lines (constants + subarray extraction + 6 polyfits + piecewise eval)
Lines added:    ~4 lines in iter_lin.m (2 constants + 2 wrapper calls)
Dependency:     Curve Fitting Toolbox (for fit() with 'loess'/'lowess' fittype)
```
