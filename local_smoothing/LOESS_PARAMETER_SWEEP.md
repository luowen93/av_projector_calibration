# LOESS Parameter Sweep Results

**Date:** Feb 17, 2026 | **Projector:** 16567 | **Targets:** 304 per scan

Replaced the piecewise 3-region polynomial curve fit in `iter_lin.m` with LOESS local
regression. A 2-phase span schedule (wide then tight) over 20 cycles improves center
calibration RMS by 14% versus the original. The best configuration uses quadratic LOESS
with span 0.30 for cycles 1-15, then span 0.15 for cycles 16-20.

---

## 2-Phase Approach

The original code already uses a 2-phase idea: high-order fits early, low-order fits
later. We adapt this for LOESS - smooth heavily while residuals are noisy, then tighten
once they settle:

```
Cycles 1-15 (Phase 1: Coarse)          Cycles 16-20 (Phase 2: Refine)
  |                                       |
  |  Residuals are large and noisy        |  Residuals are small and systematic
  |         |                             |         |
  |         v                             |         v
  |  Wide span (0.30) smooths             |  Tighter span (0.15) captures
  |  aggressively, captures only          |  remaining fine structure in
  |  the bulk galvo nonlinearity          |  the settled residuals
  |         |                             |         |
  |         v                             |         v
  |  Lookup tables absorb the             |  Lookup tables refined with
  |  dominant correction safely           |  detail that was previously noise
  |                                       |
  +---------------------------------------+
                    |
                    v
          Final lookup tables + solved parameters
```

---

## Results Summary

| Run | Method | Span schedule | Cycles | Center RMS | Left RMS | Right RMS | Notes |
|---|---|---|---|---|---|---|---|
| *Baseline* | *Piecewise poly* | *order-9/2/4* | *15* | *0.00366* | *0.01419* | *0.01355* | *Original* |
| 1 | Quadratic | 0.10 fixed | 15 | 0.00951 | 0.02473 | 0.02355 | Too smooth |
| 2a | Quadratic | 0.05 fixed | 4/15 | -- | -- | -- | Diverged |
| 2b | Quadratic | 0.07 fixed | 11/15 | -- | -- | -- | Diverged |
| 3 | Quadratic | 0.30 → 0.10 | 15 | 0.01028 | 0.01541 | 0.01324 | Phase 2 too tight |
| 4 | Linear | 0.25 fixed | 15 | 0.00441 | 0.01434 | 0.01431 | Close, 20% worse |
| Q5 | Quadratic | 0.25 → 0.15 | 20 | **0.00315** | 0.01384 | 0.01345 | **Beats baseline** |
| Q6 | Quadratic | 0.25 → 0.10 | 20 | 0.00398 | 0.01454 | 0.01429 | Phase 2 too tight |
| **Q7** | **Quadratic** | **0.30 → 0.15** | **20** | **0.00317** | **0.01396** | **0.01369** | **Selected** |
| Q8 | Quadratic | 0.30 → 0.10 | 20 | 0.00388 | 0.01465 | 0.01443 | Phase 2 too tight |

All RMS values in inches.

**Key takeaway:** Phase 2 span of 0.15 is the sweet spot. 0.10 consistently overshoots
(Q6, Q8 both worse than baseline). Phase 1 span (0.25 vs 0.30) makes little difference.

---

## Selected Configuration

```
Method:           quadratic (LOESS)
Phase 1 span:     0.30 (cycles 1-15)
Phase 2 span:     0.15 (cycles 16-20)
Total cycles:     20

Center RMS:       0.00317 in  (-14% vs original)
Center Max:       0.00901 in  (-17% vs original)
Left/Right RMS:   comparable to original
```
