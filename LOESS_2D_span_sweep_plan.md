# Plan: 2D LOESS Span Sweep

## Context

The 2D LOESS refinement at span=0.10 improved center RMS dramatically (0.00302 → 0.00209,
-31%) but right-side generalization degraded slightly (0.01048 → 0.01091 for Q7-arkslope).
This suggests span=0.10 may be fitting some center-specific structure that hurts
generalization. A wider span would smooth more aggressively, potentially trading some
center accuracy for better left/right stability.

## Experiment

Sweep the 2D LOESS span parameter using the best config (Q7-arkslope: quadratic 1D LOESS,
0.30→0.15, arkslope 7 params). The 1D iterative loop is identical in all runs — only the
post-loop 2D span changes.

| Run | 2D LOESS span | Expected behavior |
|---|---|---|
| A | 0.05 | Very tight — maximum center fit, highest overfitting risk |
| B | 0.10 | Current setting — strong center, slight right degradation |
| C | 0.20 | Moderate — less center improvement, better generalization? |
| D | 0.30 | Wide — mild 2D correction, safest for generalization |
| E | 0.50 | Very wide — almost flat, minimal 2D effect (control) |
| F | none | No 2D refinement (1D only baseline for direct comparison) |

## Implementation

Modify `iter_lin.m` to accept a `loess2d_span` field in the `smooth_opts` struct.
If the field is absent or zero, skip the 2D refinement step (run F). Otherwise use
the provided span.

Update `run_16567_sweep.m` with 6 configs all using Q7-arkslope 1D settings, varying
only the 2D span.

## Success Criteria

Find the span that:
1. Keeps center RMS well below the 0.00366 baseline (ideally < 0.0025)
2. Does not degrade left/right RMS compared to the 1D-only result (0.01006 / 0.01048)
3. Ideally improves left/right over 1D-only
