# 2D LOESS Fitting — Experimental Report

**Date:** Feb 17, 2026 | **Projector:** 16567 | **Targets:** 304 per scan (center, left, right)

---

## 1. Objective

Replace the 1D separable correction in iterative linearization with full 2D LOESS
surface fitting, capturing cross-axis (H x V) galvo non-linearity. The goal is to
improve generalization to off-center scan positions (left/right) while maintaining or
improving center calibration accuracy.

---

## 2. Background: Why 2D?

The iterative linearization loop corrects galvo non-linearity by fitting residuals
(measured DACs minus computed DACs) and accumulating corrections into lookup tables.

The original approach treats H and V as independent:

```
DH residuals → fit as f(H only) → 1D curve (101 pts)
DV residuals → fit as f(V only) → 1D curve (101 pts)

Lookup tables: repmat 1D curves → 101x101 grids
               (all rows identical, all columns identical)
```

This assumes the galvo non-linearity is fully separable — that H correction depends
only on H angle and V correction depends only on V angle. Any cross-coupling
(H correction varying with V position, or vice versa) is invisible.

The 2D approach fits both residuals as surfaces over (H, V):

```
DH residuals → fit as f(H, V) → 101x101 surface
DV residuals → fit as f(H, V) → 101x101 surface

Lookup tables: directly use the fitted surfaces
               (each cell is unique)
```

---

## 3. Experimental Progression

### Phase 1: Post-loop 2D refinement (1D loop + 2D polish)

First tested as a single 2D LOESS pass after the existing 1D iterative loop
completes. The 1D loop runs 20 cycles as before, then one final 2D surface fit
captures whatever cross-axis structure remains in the residuals.

**Span sweep results (all Q7-arkslope, 1D loop 0.30→0.15, 20 cycles):**

| 2D Post-loop Span | Ctr RMS | Left RMS | Right RMS |
|---|---|---|---|
| 0.05 | 0.00146 | 0.01013 | 0.01104 |
| 0.10 | 0.00209 | 0.01002 | 0.01091 |
| 0.20 | 0.00232 | 0.00996 | 0.01085 |
| 0.30 | 0.00241 | 0.00993 | 0.01083 |
| 0.50 | 0.00248 | 0.00987 | 0.01080 |
| No 2D (1D only) | 0.00302 | 0.01008 | 0.01051 |

**Findings:** Center RMS improves monotonically with tighter spans (down to 0.00146
at span 0.05). Left/right are essentially flat — the post-loop 2D step helps center
but doesn't improve generalization. Right side slightly worsens with tighter spans
due to overfitting center-specific structure.

### Phase 2: Full 2D in the loop

Replaced the 1D fits inside the iterative loop itself with 2D LOESS. Every cycle
now fits DH and DV as surfaces over (H, V), and the lookup tables are genuinely 2D
from cycle 1 onward.

**Initial test (0.30→0.15 in loop + post-loop 0.10):**

| Config | Ctr RMS | Left RMS | Right RMS |
|---|---|---|---|
| Full 2D loop + post 0.10 | 0.00269 | 0.00907 | 0.00974 |
| 1D loop + post 2D 0.10 | 0.00209 | 0.01002 | 0.01091 |

Left/right improved substantially (0.0100→0.0091, 0.0109→0.0097). Center was
slightly worse than the 1D+post approach because the 2D fit distributes capacity
across cross-coupling rather than concentrating on the dominant 1D structure. The
trade-off clearly favours the full 2D approach for overall calibration quality.

### Phase 3: Span optimization for full 2D loop

Tested phase 1 span of 0.25 with varying phase 2 spans, no post-loop step:

| Run | Phase 1 (1-15) | Phase 2 (16-20) | Ctr RMS | Ctr Max | Left RMS | Right RMS |
|---|---|---|---|---|---|---|
| A | 0.25 | 0.10 | 0.00259 | 0.00940 | 0.00914 | 0.00981 |
| **B** | **0.25** | **0.05** | **0.00169** | **0.00426** | **0.00913** | **0.00989** |
| C | 0.25 | 0.15 | 0.00337 | 0.01160 | 0.00928 | 0.00988 |

**Key finding:** Left/right generalization is remarkably stable across all phase 2
spans (~0.0091/0.0099). The phase 2 span only affects center accuracy — tighter
spans improve center without hurting generalization.

---

## 4. Selected Configuration

```
Method:         2D LOESS (quadratic local regression) in every cycle
Cal type:       arkslope (7 parameters)
Phase 1 span:   0.25 (cycles 1-15)
Phase 2 span:   0.05 (cycles 16-20)
Post-loop:      none
Total cycles:   20
```

---

## 5. Final Results vs Original

| Metric | Original (1D piecewise poly) | Full 2D LOESS | Improvement |
|---|---|---|---|
| Center RMS | 0.00366 | 0.00169 | **-54%** |
| Center Max | 0.01080 | 0.00426 | **-61%** |
| Left RMS | 0.01419 | 0.00913 | **-36%** |
| Right RMS | 0.01355 | 0.00989 | **-27%** |

All values in inches.

---

## 6. Implementation

**New file:**
- `+functional/loess_2d_fit.m` — Wraps `fit([H, V], z, 'loess', 'Span', span)`.
  Evaluates the fitted surface on a meshgrid and returns a matrix.

**Modified file:**
- `iter_lin.m` — Replaced 1D `functional.local_smooth_fit()` calls with 2D
  `functional.loess_2d_fit()` calls inside the cycle loop. Both DH and DV residuals
  are now fitted as functions of (H, V). Lookup table update changed from
  repmat of 1D vectors to direct 2D surface addition.

**Dependency:** Curve Fitting Toolbox (`fit()` with `'loess'` for 2D surface fitting).

---

## 7. Summary

Moving from 1D separable fits to full 2D LOESS surface fitting in the iterative
linearization loop captures cross-axis galvo non-linearity that the 1D approach
cannot represent. The result is substantially better generalization to off-center
positions (left -36%, right -27%) alongside a large center accuracy improvement
(-54%). The phase 2 span of 0.05 provides tight center fitting without degrading
left/right performance, confirming that with 2D fitting the cross-coupling structure
is captured during the coarse phase and the fine phase safely refines local detail.
