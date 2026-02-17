# LOESS Parameter Sweep - Experimental Results

**Date:** Feb 17, 2026
**Projector:** 16567
**Data:** `data/16567/` (center calibration, left/right registration checks, 304 targets each)

---

## Objective

Find the LOESS/LOWESS configuration that matches or beats the existing piecewise
3-region polynomial curve fit (order-9 center, order-2 edges, switching to order-4
after cycle 4) used in `iter_lin.m`.

**Baseline to beat:** Original piecewise polynomial, 15 cycles = **0.00366" center RMS total**

---

## Experiment 1: Single Span, Quadratic LOESS (15 cycles)

First attempt used a fixed span of 0.10 (10%) with quadratic LOESS for all 15 cycles.

| Config | Center RMS | Center Max | Left RMS | Right RMS | Status |
|---|---|---|---|---|---|
| Quadratic, span=0.10 | 0.00951 | 0.04958 | 0.02473 | 0.02355 | 2.6x worse |

**Finding:** Span 0.10 is too smooth - it misses fine structure in the galvo
nonlinearity, producing center RMS nearly 3x worse than the original.

---

## Experiment 2: Reduced Span (15 cycles)

Tried tighter spans to capture more detail.

| Config | Cycles completed | Status |
|---|---|---|
| Quadratic, span=0.05 | 4 of 15 | **Diverged** - solver failed |
| Quadratic, span=0.07 | 11 of 15 | **Diverged** - solver failed |

**Finding:** Spans below ~0.08 are unstable. The early cycles have large, noisy
residuals. A tight LOESS span tracks this noise, producing overcorrections in the
lookup tables that accumulate until the projection solver fails.

---

## Experiment 3: Adaptive Span (0.30 early, 0.10 late, 15 cycles)

Inspired by the original code's strategy of switching from order-9 to order-4 after
cycle 4, we tried a 2-phase approach: heavy smoothing early (when residuals are noisy),
then tighter smoothing later (when residuals have settled).

| Config | Center RMS | Center Max | Left RMS | Right RMS |
|---|---|---|---|---|
| Quadratic, 0.30→0.10 at cycle 6 | 0.01028 | 0.06247 | 0.01541 | 0.01324 |

**Finding:** Better left/right than single span, but center still poor. The 0.10 fine
span still overshoots on center. The switchover at cycle 6 was too early.

---

## Experiment 4: LOWESS Linear, Single Span (15 cycles)

Switched from quadratic (LOESS) to linear (LOWESS) local regression at span=0.25.

| Config | Center RMS | Center Max | Left RMS | Right RMS |
|---|---|---|---|---|
| Linear, span=0.25 | 0.00441 | 0.01123 | 0.01434 | 0.01431 |
| *Original (poly)* | *0.00366* | *0.01080* | *0.01419* | *0.01355* |

**Finding:** Very close to the original (~20% worse on center RMS). Stable through
all 15 cycles. Linear LOWESS with a wide span is a viable simple replacement, but
can't capture the curvature that quadratic can.

---

## Experiment 5: Quadratic LOESS, 2-Phase with 20 Cycles

The key insight: extend to 20 total cycles with a 2-phase schedule.
- **Phase 1 (cycles 1-15):** Wide span for stable bulk correction
- **Phase 2 (cycles 16-20):** Tighter span to refine residuals once they've settled

Four configurations tested:

| Run | Phase 1 span | Phase 2 span | Center RMS | Center Max | Left RMS | Right RMS |
|---|---|---|---|---|---|---|
| Q5 | 0.25 | 0.15 | **0.00315** | 0.00904 | 0.01384 | 0.01345 |
| Q6 | 0.25 | 0.10 | 0.00398 | 0.01739 | 0.01454 | 0.01429 |
| Q7 | 0.30 | 0.15 | **0.00317** | 0.00901 | 0.01396 | 0.01369 |
| Q8 | 0.30 | 0.10 | 0.00388 | 0.01632 | 0.01465 | 0.01443 |
| *Original* | *N/A* | *N/A* | *0.00366* | *0.01080* | *0.01419* | *0.01355* |

### Key observations:

1. **Phase 2 span of 0.15 beats the original.** Both Q5 and Q7 achieve ~0.00316" center
   RMS, a 14% improvement over the piecewise polynomial.

2. **Phase 2 span of 0.10 overshoots.** Q6 and Q8 are worse than the original on center
   RMS, confirming that 0.10 is too tight even after 15 cycles of settling.

3. **Phase 1 span (0.25 vs 0.30) makes little difference.** Both produce nearly identical
   final results, meaning the bulk correction is robust to the exact coarse span.

4. **Left/right registration is comparable across all configs.** The lookup tables
   produced by all 4 configs give similar cross-position accuracy.

---

## Selected Configuration

Based on the sweep results, we selected **Q7** as the final configuration:

| Parameter | Value | Rationale |
|---|---|---|
| Method | `quadratic` (LOESS) | Captures curvature better than linear |
| Phase 1 span | 0.30 | Conservative smoothing for noisy early residuals |
| Phase 2 span | 0.15 | Tight enough to capture detail, stable enough to not overshoot |
| Phase 1 cycles | 15 | Sufficient for bulk correction to converge |
| Phase 2 cycles | 5 (16-20) | Enough refinement passes for fine structure |
| Total cycles | 20 | 5 more than original (15) |

Q5 (0.25→0.15) was marginally better on center RMS (0.00315 vs 0.00317) but Q7's wider
phase 1 span provides more margin against noisy datasets.

### Final performance vs original:

```
                    Original (poly)    LOESS (selected)    Change
Center RMS Total:   0.00366 in         0.00317 in          -14%
Center RMS X:       0.00246 in         0.00175 in          -29%
Center RMS Y:       0.00270 in         0.00265 in           -2%
Center Max Total:   0.01080 in         0.00901 in          -17%
Left RMS Total:     0.01419 in         0.01396 in           -2%
Right RMS Total:    0.01355 in         0.01369 in           +1%
```

---

## Why 2-Phase Works

The iterative linearization process accumulates corrections into lookup tables over
multiple cycles. In early cycles, the residuals (measured angle minus predicted angle)
contain both:
1. **Systematic galvo nonlinearity** - the signal we want to fit
2. **Noise from imprecise calibration** - the signal we want to reject

A wide span in phase 1 heavily smooths the fit, capturing only the broad nonlinearity
shape while averaging out noise. After 15 cycles the lookup tables have absorbed most
of the systematic error and the calibration solver has converged, leaving residuals that
are small and predominantly systematic.

A tighter span in phase 2 can then safely capture the remaining fine structure without
risk of fitting noise or destabilizing the iteration.

This mirrors the original code's strategy of using order-9 polynomials (high flexibility)
for cycles 1-4 then switching to order-4 (lower flexibility) for cycles 5+. The LOESS
approach achieves the same stability principle but with a single, continuous fitting
method rather than a piecewise composite.
