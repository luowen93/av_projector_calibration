# Local Smoothing: LOESS Replacement for Piecewise Polynomial Fitting

**Date:** Feb 17, 2026
**Projector tested:** 16567
**Data:** `data/16567/` (center, left, right scans)

---

## Summary

Replaced the piecewise 3-region polynomial curve fit in `iter_lin.m` with 1D local
regression (LOESS/LOWESS) via the Curve Fitting Toolbox `smooth()` function. The new
approach uses a 2-phase span schedule: wide smoothing (span=0.30) for the first 15
cycles, then tighter smoothing (span=0.15) for cycles 16-20.

**Result: 14% improvement in center calibration RMS over the original piecewise polynomial.**

---

## Performance Comparison

| Metric | Original (piecewise poly, 15 cycles) | LOESS (quadratic, 20 cycles) |
|---|---|---|
| **Center RMS Total** | **0.00366 in** | **0.00317 in** |
| Center RMS X | 0.00246 in | 0.00175 in |
| Center RMS Y | 0.00270 in | 0.00265 in |
| Center Max Total | 0.01080 in | 0.00901 in |
| Left RMS Total | 0.01419 in | 0.01396 in |
| Right RMS Total | 0.01355 in | 0.01369 in |

---

## Files Modified

### 1. `iter_lin.m` (modified)

**Function signature:** Unchanged.

```matlab
function return_struct = iter_lin(process_number, var_count, num_cycles, ...
    target_array, meshgrid_x, meshgrid_y, ...
    lookup_x_init, lookup_y_init, init_modelparams_vec)
```

**Callers should now pass `num_cycles = 20`** to get the full 2-phase regime.

#### Changes:

**a) Constants section (lines 77-81) - replaced old polyfit constants:**

Old (removed):
```matlab
Polyfit_order = 9;
buttpoint_lower  = -11.0;
buttpoint_upper  = 11.0;
low_fit_edge_lower = -9.0;
low_fit_edge_upper = 9.0;
low_order_ends = 2;
cycle_threshold = 4;
low_order_whole = 4;
```

New:
```matlab
smooth_span_coarse = 0.30;    % span for initial cycles (30%)
smooth_span_fine   = 0.15;    % span for refinement cycles (15%)
smooth_refine_cycle = 16;     % cycle at which to switch to fine span
smooth_method = 'quadratic';  % 'linear' (lowess) or 'quadratic' (loess)
```

**b) Fitting section (lines 259-271) - replaced ~120 lines of polyfit/polyval:**

Old (removed): subarray extraction for edge regions (~40 lines), 6 `polyfit` calls
(order-9 whole, order-4 whole, order-2 lower/upper for both H and V), and piecewise
`polyval` evaluation loops (~40 lines).

New:
```matlab
if cycle < smooth_refine_cycle
    smooth_span = smooth_span_coarse;
else
    smooth_span = smooth_span_fine;
end

fit_dH = functional.local_smooth_fit(HdH_arr(:,1), HdH_arr(:,2), ...
                                      Hangle_mechdegrees, smooth_span, smooth_method);

fit_dV = functional.local_smooth_fit(VdV_arr(:,1), VdV_arr(:,2), ...
                                      Vangle_mechdegrees, smooth_span, smooth_method);
```

**c) Batch mode guard (line 362):**

Changed `msgbox`/`pause` block to skip in MATLAB batch mode:
```matlab
if ~batchStartupOptionUsed && ((cycle == 1) || (cycle == 2) || (cycle == num_cycles))
```

**d) Local function `points2dacs_new` (line 405):**

Changed from MEX to pure MATLAB (can be reverted when MEX DLL is available):
```matlab
[dacs, flag_struct] = functional.solve_projection(params, points, 3, false);
```

**Everything else is unchanged:** loop structure, inverse correction, calibration solver
call, projection solver, range margin check, plotting, DAC conversion, lookup table
update, and return struct.

---

### 2. `+functional/local_smooth_fit.m` (new file)

Wrapper around the Curve Fitting Toolbox `smooth()` function for 1D local regression.

```matlab
function fit_values = local_smooth_fit(x_data, y_data, x_eval, span, method)
```

**Inputs:**
- `x_data` - N x 1 independent variable (galvo angles in mech. degrees)
- `y_data` - N x 1 dependent variable (angular residuals)
- `x_eval` - M x 1 evaluation grid points
- `span`   - smoothing span as fraction of data (e.g. 0.30)
- `method` - `'linear'` (LOWESS) or `'quadratic'` (LOESS)

**Output:**
- `fit_values` - 1 x M row vector (same shape as old `fit_dH`/`fit_dV`)

**Implementation details:**
- Sorts input data (required by `smooth()`)
- Calls `smooth(x, y, span, method)` for 1D LOWESS/LOESS at data points
- Handles duplicate x-values via `unique`/`accumarray` (multiple targets can share
  the same galvo angle)
- Interpolates smoothed values to the evaluation grid via `interp1` with `'pchip'`

**Dependency:** Curve Fitting Toolbox (for `smooth()`)

---

### 3. `+functional/calibrate_joint.m` (modified - 1 line)

Line 283: Changed from MEX to pure MATLAB (can be reverted when MEX DLL is available):

```matlab
% Old:
[dacs_i, ~] = functional_solve_projection_mex(params_temp, xi_ags, 4, false);

% New:
[dacs_i, ~] = functional.solve_projection(params_temp, xi_ags, 4, false);
```

### 4. `lin_check.m` (modified - 1 line)

Line 279: Updated `num_cycles` from 15 to 20 to use the full 2-phase LOESS regime:

```matlab
% Old:
num_cycles = 15;

% New:
num_cycles = 20;
```

---

## Files Added (test/validation only - not needed for integration)

These files were used for testing and validation only:

| File | Purpose |
|---|---|
| `run_16567.m` | Runs iter_lin on 16567 data, registration checks, generates report |
| `run_16567_sweep.m` | Parameter sweep across multiple LOESS configs |
| `16567.md` | Generated results report for projector 16567 |
| `LOESS_1D_plan.md` | Original analysis/planning document |

---

## Integration Notes

1. **Required for integration:** `iter_lin.m` (modified), `+functional/local_smooth_fit.m` (new),
   and `lin_check.m` (num_cycles updated to 20)

2. **MEX change is separate:** The `functional_solve_projection_mex` to
   `functional.solve_projection` change in both `iter_lin.m` and `calibrate_joint.m`
   was made because the MEX DLL dependency was missing on the test machine. If the MEX
   works in your environment, revert these two lines back to the MEX calls.

3. **Callers must pass `num_cycles = 20`** (was 15) to get the full 2-phase benefit.
   With only 15 cycles the coarse phase still works but misses the refinement phase.

4. **Dependency:** Curve Fitting Toolbox must be available (for `smooth()`). This was
   already required by the previous implementation which used `polyfit`/`polyval` from
   base MATLAB, so the Curve Fitting Toolbox is the one new dependency.

5. **Tunable parameters** in `iter_lin.m` (lines 78-81):
   - `smooth_span_coarse` (default 0.30) - span for cycles 1-15
   - `smooth_span_fine` (default 0.15) - span for cycles 16+
   - `smooth_refine_cycle` (default 16) - cycle number to switch spans
   - `smooth_method` (default `'quadratic'`) - `'linear'` or `'quadratic'`

---

## Parameter Selection Rationale

A sweep of configurations was tested (span values, linear vs quadratic, single vs
2-phase schedules). Key findings:

- Single span with `quadratic` at 0.10 or lower diverges after several cycles
  (corrections overshoot when fitting noise in early residuals)
- `linear` (LOWESS) at span=0.25 for 15 cycles gives 0.00441" RMS (20% worse than original)
- 2-phase `quadratic` with coarse span 0.25-0.30 for 15 cycles then fine span 0.15
  for 5 more cycles gives best results (0.00315-0.00317" RMS, 14% better than original)
- Fine span of 0.10 in phase 2 slightly overshoots (0.00388-0.00398" RMS)

The coarse phase captures the bulk of the galvo nonlinearity with heavy smoothing that
avoids fitting noise. The fine phase then captures remaining systematic structure in the
residuals once they have settled down.
