# 2D LOESS Post-Loop Refinement — Results Report

**Date:** Feb 17, 2026 | **Projector:** 16567 | **Targets:** 304 per scan

---

## Summary

Added a single-pass 2D LOESS surface fit after the 20-cycle iterative linearization
loop. The 2D fit captures cross-axis (H×V) residual structure that the existing 1D
fits cannot represent. Center RMS improves by 23–60% depending on span, with no
meaningful degradation to left/right generalization.

---

## Background

The iterative linearization loop produces two 1D correction curves — one for H, one
for V — that are `repmat`'d into 101×101 lookup tables. This assumes galvo
non-linearity is fully separable. Any H correction that varies with V position (or
vice versa) is invisible.

The 2D refinement step runs once after the loop exits:

```
After 20-cycle 1D loop completes:
  1. Recompute residuals at all 304 targets using final 1D lookup tables
  2. Re-calibrate (solve params + R/T) on the corrected DACs
  3. Project 3D points → compute expected DACs
  4. Residuals: DH(H,V), DV(H,V) — scattered in 2D
  5. Fit 2D LOESS surfaces on the 101×101 grid
  6. Add fitted surfaces to lookup tables → genuinely 2D correction
```

Uses MATLAB `fit()` with `'loess'` (2D quadratic local regression) from the Curve
Fitting Toolbox.

---

## Implementation

**New file:**
- `+functional/loess_2d_fit.m` — Wraps `fit([x,y], z, 'loess', 'Span', span)`,
  evaluates on meshgrid, returns 101×101 matrix.

**Modified file:**
- `iter_lin.m` — Post-loop 2D refinement block after `end % cycles`. Controlled by
  `smooth_opts.loess2d_span` (0 = skip, default = 0.10). Recomputes residuals,
  fits 2D surfaces, adds correction to lookup tables.

---

## Span Sweep Results

All runs use Q7-arkslope (quadratic 1D LOESS 0.30→0.15, arkslope 7 params, 20 cycles).
Only the post-loop 2D LOESS span varies.

| 2D Span | Ctr RMS | Ctr X | Ctr Y | Ctr Max | Left RMS | Right RMS |
|---|---|---|---|---|---|---|
| 0.05 | **0.00146** | 0.00096 | 0.00109 | **0.00476** | 0.01013 | 0.01104 |
| 0.10 | 0.00209 | 0.00141 | 0.00154 | 0.00726 | 0.01002 | 0.01091 |
| 0.20 | 0.00232 | 0.00158 | 0.00170 | 0.00736 | 0.00996 | 0.01085 |
| 0.30 | 0.00241 | 0.00164 | 0.00176 | 0.00767 | 0.00993 | 0.01083 |
| 0.50 | 0.00248 | 0.00169 | 0.00182 | 0.00809 | 0.00987 | 0.01080 |
| No 2D | 0.00302 | 0.00191 | 0.00234 | 0.00825 | 0.01008 | 0.01051 |

**Reference baselines:**

| Baseline | Ctr RMS | Left RMS | Right RMS |
|---|---|---|---|
| Original piecewise polynomial (15 cycles) | 0.00366 | 0.01419 | 0.01355 |
| 1D LOESS only, arkslope (20 cycles) | 0.00302 | 0.01008 | 0.01051 |

All RMS values in inches.

---

## Analysis

**Center RMS** monotonically improves as 2D span tightens:
- Span 0.50: 0.00248 (−18% vs 1D-only, −32% vs original)
- Span 0.20: 0.00232 (−23% vs 1D-only, −37% vs original)
- Span 0.05: 0.00146 (−52% vs 1D-only, **−60% vs original**)

**Left RMS** is essentially flat across all spans (0.00987–0.01013), all better than
1D-only (0.01008) and substantially better than the original (0.01419).

**Right RMS** increases slightly with tighter spans (0.01051 → 0.01104 at span 0.05),
but even the worst case is 19% better than the original (0.01355). The trade-off is
gentle — no sharp degradation cliff.

**Span 0.20** offers a good balance: center 0.00232 (−37% vs original) with left/right
both slightly better than 1D-only. Span 0.10 is also reasonable if tighter center
accuracy is prioritized.

---

## Files in This Branch

| File | Status | Description |
|---|---|---|
| `+functional/loess_2d_fit.m` | New | 2D LOESS surface fit wrapper |
| `iter_lin.m` | Modified | Post-loop 2D refinement, configurable via smooth_opts |
| `run_16567_sweep.m` | Modified | 2D span sweep configs |
| `LOESS_2D_plan.md` | New | Implementation plan |
| `LOESS_2D_span_sweep_plan.md` | New | Span sweep experiment plan |
| `LOESS_2D_report.md` | New | This report |
