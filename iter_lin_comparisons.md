# Plan: iter_lin with Selectable Fitting Methods

## Goal

Modify `iter_lin.m` so the colleague can switch between three fitting methods by
changing a single variable at the top of the file (or in the caller). All three
methods share the same outer loop structure (apply correction → calibrate → compute
residuals → fit → update lookup tables). Only the fitting step and cycle count differ.

---

## The Three Methods

### Method 1: `'piecewise'` — Original 3-Region Polynomial (Arkady)

The original approach from the master first commit.

- **Cycles:** 15
- **Fitting:** Piecewise polynomial with 3 regions per axis:
  - Center (buttpoint_lower to buttpoint_upper): order-9 polyfit
  - Lower edge (below low_fit_edge_lower): order-2 polyfit
  - Upper edge (above low_fit_edge_upper): order-2 polyfit
  - After cycle 4: switches to order-4 polyfit over the whole array
- **Lookup tables:** 1D (repmat'd rows/columns)
- **Post-loop:** None

### Method 2: `'loess1d'` — 1D LOESS with 2-Phase Span

The LOESS replacement, 1D only.

- **Cycles:** 20
- **Fitting:** `functional.local_smooth_fit()` — quadratic LOESS (via `smooth()`)
  - Phase 1 (cycles 1-15): span = 0.30 (coarse, captures bulk non-linearity)
  - Phase 2 (cycles 16-20): span = 0.15 (fine, refines settled residuals)
- **Lookup tables:** 1D (repmat'd rows/columns)
- **Post-loop:** None

### Method 3: `'loess1d2d'` — 1D LOESS + Post-Loop 2D Surface Fit

Same 1D loop as Method 2, plus a final 2D LOESS pass.

- **Cycles:** 20
- **Fitting:** Same as Method 2 inside the loop
- **Lookup tables:** Start as 1D, become genuinely 2D after post-loop step
- **Post-loop:** 2D LOESS surface fit (span = 0.10) captures cross-axis residuals

---

## Implementation Plan

### Step 1: Add `fit_method` selector at the top of iter_lin.m

Add a clearly commented configuration block near the top of `iter_lin.m`, right after
the function signature and before the cycle loop:

```matlab
%% ===== FITTING METHOD SELECTION =====
% Change this variable to switch between fitting methods:
%
%   'piecewise'  - Original 3-region polynomial (Arkady), 15 cycles
%   'loess1d'    - 1D LOESS, 2-phase span (0.30/0.15), 20 cycles
%   'loess1d2d'  - 1D LOESS + post-loop 2D LOESS surface fit, 20 cycles
%
fit_method = 'loess1d2d';
```

This can alternatively be passed through `smooth_opts.fit_method` for callers that
want programmatic control, with the hardcoded value as the default.

### Step 2: Set method-specific constants

Based on `fit_method`, set the cycle count and fitting parameters:

```matlab
switch fit_method
    case 'piecewise'
        num_cycles_actual = min(num_cycles, 15);
        % Piecewise polynomial constants (from original code):
        Polyfit_order = 9;
        buttpoint_lower = -11.0;
        buttpoint_upper = 11.0;
        low_fit_edge_lower = -9.0;
        low_fit_edge_upper = 9.0;
        low_order_ends = 2;
        cycle_threshold = 4;
        low_order_whole = 4;

    case 'loess1d'
        num_cycles_actual = num_cycles;  % 20
        smooth_span_coarse = 0.30;
        smooth_span_fine = 0.15;
        smooth_refine_cycle = 16;
        smooth_method = 'quadratic';

    case 'loess1d2d'
        num_cycles_actual = num_cycles;  % 20
        smooth_span_coarse = 0.30;
        smooth_span_fine = 0.15;
        smooth_refine_cycle = 16;
        smooth_method = 'quadratic';
        loess2d_span = 0.10;
end
```

### Step 3: Branch the fitting section inside the cycle loop

The section between "Computing discrepancies" and "Plotting" is where the three
methods diverge. Use a `switch` block:

```matlab
switch fit_method
    case 'piecewise'
        % ~120 lines of original polyfit code:
        % - Split data into lower/upper subarrays
        % - Compute p_whole_H, p_lower_H, p_upper_H (and V equivalents)
        % - Compose fit_dH and fit_dV from piecewise regions
        % - After cycle_threshold, use low_order_whole for entire array
        [fit_dH, fit_dV] = piecewise_fit(HdH_arr, VdV_arr, ...
            Hangle_mechdegrees, Vangle_mechdegrees, num_targets, cycle, ...
            Polyfit_order, buttpoint_lower, buttpoint_upper, ...
            low_fit_edge_lower, low_fit_edge_upper, ...
            low_order_ends, cycle_threshold, low_order_whole, ...
            Hnum_angles, Vnum_angles);

    case {'loess1d', 'loess1d2d'}
        if cycle < smooth_refine_cycle
            smooth_span = smooth_span_coarse;
        else
            smooth_span = smooth_span_fine;
        end
        fit_dH = functional.local_smooth_fit(HdH_arr(:,1), HdH_arr(:,2), ...
                                              Hangle_mechdegrees, smooth_span, smooth_method);
        fit_dV = functional.local_smooth_fit(VdV_arr(:,1), VdV_arr(:,2), ...
                                              Vangle_mechdegrees, smooth_span, smooth_method);
end
```

**Note:** The original piecewise code is long. To keep `iter_lin.m` readable, extract
it into a local function `piecewise_fit()` at the bottom of the file. This keeps the
main loop clean — the switch block is just 3 lines per method.

### Step 4: Post-loop 2D refinement (Method 3 only)

After the cycle loop, conditionally run the 2D step:

```matlab
if strcmp(fit_method, 'loess1d2d')
    % Recompute residuals → fit 2D LOESS surfaces → add to lookup tables
    % (existing post-loop block, unchanged)
end
```

### Step 5: Plotting (shared)

The plotting code is identical for all three methods — it plots `HdH_arr` scatter
points and overlays `fit_dH` / `fit_dV` curves. No changes needed since all methods
produce the same `fit_dH` and `fit_dV` output format (1 x Hnum_angles row vectors).

### Step 6: Lookup table update (shared)

The 1D lookup table update (repmat of fit vectors) is shared by all three methods
inside the loop. No changes needed.

---

## File Structure After Implementation

```
iter_lin.m
├── Function signature (9 or 10 args, unchanged)
├── fit_method selector (new, ~5 lines)
├── Method-specific constants via switch (new, ~25 lines)
├── Cycle loop (shared structure)
│   ├── Apply correction (shared)
│   ├── Calibrate (shared)
│   ├── Compute residuals (shared)
│   ├── Fitting: switch on fit_method (new branching)
│   ├── Plotting (shared)
│   └── Update lookup tables (shared)
├── Post-loop 2D refinement (Method 3 only, existing code)
├── Return struct (shared)
├── points2dacs_new() local function (existing)
└── piecewise_fit() local function (new, extracted from original code)
```

---

## How the Colleague Switches Methods

Open `iter_lin.m`, find this block near the top:

```matlab
%% ===== FITTING METHOD SELECTION =====
fit_method = 'loess1d2d';   % <-- CHANGE THIS LINE
```

Change to `'piecewise'`, `'loess1d'`, or `'loess1d2d'`. That's it.

For `'piecewise'`, pass `num_cycles = 15` from the caller (`lin_check.m`).
For `'loess1d'` or `'loess1d2d'`, pass `num_cycles = 20`.

---

## Dependencies

- Methods 2 and 3 require the **Curve Fitting Toolbox** (`smooth()`, `fit()`).
- Method 1 uses only base MATLAB (`polyfit`, `polyval`).
