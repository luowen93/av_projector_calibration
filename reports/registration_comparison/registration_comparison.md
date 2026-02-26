# Registration Strategy Comparison

**Unit:** 16567 | **Date:** 2026-02-16

## Objective

Determine whether optimizing R/T with galvo fitting correction **inside** the LM optimization loop produces better pointing accuracy than simpler sequential pipelines where registration and fitting are independent steps.

All errors are computed in the **same raw DAC space** for a fair comparison:

```
error = ||measured_raw - apply_fit(model(R, T))||
```

Every method ultimately produces an R/T transform. The final evaluation pipeline is identical for all: forward-project through the model, apply fitting correction, compare to raw measured DACs.

## Methods

| Label | Strategy | How R/T is found |
|-------|----------|-----------------|
| **A** | LSQ baseline | `register_lsq` on raw DACs, no fitting awareness |
| **B** | Inv-fit + LSQ | `inverse_fit` measured DACs first, then `register_lsq` on corrected DACs |
| **C** | Register + fit | Standard `register()` on raw DACs (iterative, not LM) |
| **D** | Joint LSQ | `register_lsq` with `FitData` — `apply_fit` inside the LM loop |

**A** and **C** are fitting-unaware: they find R/T by matching raw model DACs to raw measurements. **B** pre-corrects the measurements. **D** corrects the model predictions inside the optimizer.

## Results

### Mean DAC Error (raw space)

| Method | Center | Left | Right |
|--------|-------:|-----:|------:|
| A: LSQ baseline | 4.77 | 12.14 | 10.85 |
| B: Inv-fit + LSQ | **1.69** | **5.45** | **5.17** |
| C: Register + fit | 4.96 | 11.87 | 10.43 |
| D: Joint LSQ | **1.69** | **5.45** | **5.17** |

![Mean error bar chart](images/mean_error_bar.png)

### Max DAC Error (raw space)

| Method | Center | Left | Right |
|--------|-------:|-----:|------:|
| A: LSQ baseline | 13.50 | 28.08 | 31.06 |
| B: Inv-fit + LSQ | **5.15** | **21.52** | **23.27** |
| C: Register + fit | 14.09 | 28.10 | 32.97 |
| D: Joint LSQ | **5.17** | **21.53** | **23.27** |

![Max error bar chart](images/max_error_bar.png)

### Median DAC Error (raw space)

| Method | Center | Left | Right |
|--------|-------:|-----:|------:|
| A: LSQ baseline | 4.38 | 10.52 | 10.08 |
| B: Inv-fit + LSQ | **1.55** | **4.69** | **4.41** |
| C: Register + fit | 4.46 | 9.97 | 9.61 |
| D: Joint LSQ | **1.56** | **4.69** | **4.41** |

### Improvement Factor vs Baseline

![Improvement ratio](images/improvement_ratio.png)

## R/T Comparison (center scan)

B and D converge to nearly identical R/T transforms, while A and C (fitting-unaware) converge to a different solution:

```
Pairwise ||T_i - T_j||:
  A vs B: 9.32e-03       (different — fitting shifts the optimum)
  A vs C: 2.19e-03       (similar — both fitting-unaware)
  B vs D: 1.28e-04       (nearly identical)

Pairwise ||R_i - R_j||_F:
  A vs B: 9.28e-04
  A vs C: 7.35e-05
  B vs D: 7.18e-06
```

Fitting-aware methods (B, D) find an R/T that is ~0.009 inches and ~0.001 rad different from fitting-unaware methods (A, C). This shift accounts for the ~3 DAC improvement on center.

## Error Distributions

### Center
![Center histogram](images/histogram_center.png)

### Left
![Left histogram](images/histogram_left.png)

### Right
![Right histogram](images/histogram_right.png)

## Spatial Residual Maps

Quiver plots show (H, V) residuals at each target location. All plots use the same evaluation: `measured_raw - apply_fit(model(R,T))`.

### Center
![Center quiver](images/quiver_center.png)

A and C show large systematic residuals with coherent spatial structure (the fitting correction the model is missing). B and D collapse these to small, roughly random residuals.

### Left
![Left quiver](images/quiver_left.png)

### Right
![Right quiver](images/quiver_right.png)

Left and right scans show residual spatial structure even for B/D, indicating the center-derived fitting tables don't fully transfer to off-axis positions.

## Analysis

### Why B and D produce the same result

B minimizes `||inverse_fit(measured) - model(R,T)||` while D minimizes `||measured - apply_fit(model(R,T))||`. Expanding:

- B: `||measured - lookup(measured) - model||` — correction evaluated at **measured** points
- D: `||measured - model - lookup(model)||` — correction evaluated at **model** points

The only difference is `lookup(measured)` vs `lookup(model)`. Since the lookup tables are smooth and the residuals (measured - model) are small relative to the lookup grid spacing, `lookup(measured) ≈ lookup(model)`, making the two objective functions nearly identical. Both converge to the same R/T.

### Why fitting-aware registration matters

Methods A and C find R/T by minimizing raw model-to-measurement error. The ~14 DAC systematic error from galvo nonlinearity gets partially absorbed into R/T, biasing the transform. When fitting is then applied post-hoc, the R/T is already wrong — it was optimized in the wrong space.

Methods B and D account for fitting during R/T optimization, so the transform is found in the corrected space. This reduces center error from 4.8 to 1.7 DACs (65% reduction).

### Left/right gap

The remaining ~5 DAC error on left/right scans is present in all fitting-aware methods and shows structured spatial patterns. This is a limitation of using center-derived fitting tables at off-axis positions — the galvo nonlinearity is position-dependent.

## Conclusion

1. **Fitting-aware registration (B or D) reduces center error by 65%** compared to fitting-unaware (A or C), from 4.8 to 1.7 DACs mean.

2. **B and D are equivalent.** The simpler `inverse_fit` → `register_lsq` pipeline (B) produces the same R/T as the joint optimization (D) to within numerical noise. For production use, **B is recommended** — it requires no changes to the optimizer and is simpler to implement.

3. **Left/right error (~5 DAC) is not addressable by registration strategy.** It is limited by the transferability of center-derived fitting tables to off-axis positions.

## Errata

An earlier version of this report computed B's error in corrected DAC space (`||inverse_fit(measured) - model||`) and D's in raw space (`||measured - apply_fit(model)||`), making them appear identical by coincidence. This version computes all errors in raw DAC space using the same `apply_fit(model)` pipeline for a fair comparison. The conclusion holds: B and D are genuinely equivalent.
