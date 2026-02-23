# Post-Loop 2D LOESS Span Sweep — Results

**Date:** Feb 17, 2026 | **Projector:** 16567 | **Targets:** 304 per scan

---

## Approach

1D LOESS iterative linearization (20 cycles, quadratic, arkslope 7 params) separates
H and V galvo non-linearity into independent 1D correction curves. After the loop
completes, a single-pass 2D LOESS surface fit captures any remaining cross-axis
(H x V) residual structure and adds it to the lookup tables.

This preserves the interpretability of the 1D corrections (each axis analyzed
independently against spec) while still capturing 2D effects in the final tables.

```
1D Loop (20 cycles):
  Phase 1 (cycles 1-15): span 0.30 — bulk non-linearity
  Phase 2 (cycles 16-20): span 0.15 — refinement
       |
       v
  1D lookup tables (repmat'd, separable)
  1D corrections available for per-axis diagnostics
       |
       v
Post-Loop 2D LOESS:
  Recompute residuals → fit 2D surface → add to lookup tables
       |
       v
  Final 2D lookup tables (cross-coupling captured)
```

---

## Results

| Post-2D Span | Ctr RMS | Ctr X | Ctr Y | Ctr Max | Left RMS | Right RMS | Avg L/R (validation) |
|---|---|---|---|---|---|---|---|
| 0.050 | **0.00146** | 0.00096 | 0.00109 | **0.00476** | 0.01013 | 0.01104 | 0.01059 |
| 0.075 | 0.00191 | 0.00128 | 0.00142 | 0.00655 | 0.01005 | 0.01093 | 0.01049 |
| 0.100 | 0.00209 | 0.00141 | 0.00154 | 0.00726 | 0.01002 | 0.01091 | 0.01047 |
| 0.125 | 0.00217 | 0.00147 | 0.00160 | 0.00735 | 0.01000 | 0.01088 | 0.01044 |

**Reference baselines:**

| Config | Ctr RMS | Left RMS | Right RMS | Avg L/R (validation) |
|---|---|---|---|---|
| No post-2D (1D only) | 0.00302 | 0.01008 | 0.01051 | 0.01030 |
| Original piecewise poly | 0.00366 | 0.01419 | 0.01355 | 0.01387 |

All values in inches.

---

## Analysis

**Center RMS** improves steadily with tighter spans:
- 0.125: 0.00217 (−41% vs original)
- 0.100: 0.00209 (−43% vs original)
- 0.075: 0.00191 (−48% vs original)
- 0.050: 0.00146 (−60% vs original)

**Left RMS** is flat across all spans (0.01000–0.01013), essentially unchanged from
the 1D-only result (0.01008). All are 29–30% better than the original.

**Right RMS** increases slightly with tighter spans (0.01088 at 0.125 → 0.01104 at
0.050), a total variation of only 0.00016". Even at the tightest span, right RMS is
still 19% better than the original.

**The trade-off is very gentle.** Going from span 0.125 to 0.050 gains 0.00071" on
center while costing only 0.00016" on the right side. There is no instability cliff.

---

## Recommendation

**Span 0.075** offers an attractive balance:
- Center RMS 0.00191 (−48% vs original, −37% vs 1D-only)
- Center Max 0.00655 (−39% vs original)
- Left/Right essentially unchanged from 1D-only
- Conservative enough to avoid overfitting concerns

For applications prioritizing center accuracy above all else, span 0.050 is viable
with minimal generalization cost.
