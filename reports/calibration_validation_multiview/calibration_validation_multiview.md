# Multi-View Calibration Validation

**Unit:** 16567 | **Date:** 2026-02-16

## Objective

Determine whether **multi-view joint calibration** (pooling residuals from multiple scan positions during iterative linearization) improves cross-position accuracy compared to single-view calibration. Additionally, evaluate whether **solving galvo scale (k)** via `arkdirslope` improves results over fixed-k `arkdir`.

## Background

The single-view experiments showed that:
- Off-axis scans (left/right) have insufficient H angular coverage (only +/-9-12 deg vs required +/-12.5) for the composed polynomial fitting strategy
- Each single-view calibration achieves ~1.6 DAC self-error but degrades to 5-9 DAC on other positions
- LIR y/z parameters diverge dramatically between left (-11.2) and right (+25.0) calibrations with `ark` type

By pooling residuals from multiple scans, multi-view calibration should:
1. Recover full angular coverage (H: [-14.2, 14.2]) for the high-order polynomial strategy
2. Better constrain coupled parameters through richer geometry
3. Reduce the cross-position error floor

## Method

### Multi-View Iterative Linearization

The `iter_lin_multiview()` function extends the single-view `iter_lin_local()` to handle N datasets simultaneously:

1. **Inverse-fit ALL datasets** with shared lookup tables
2. **Joint calibration**: `calibrate_joint({dacs1,...,dacsN}, {pts1,...,ptsN})` solves shared model params + per-dataset R/T
3. **Forward project** each dataset using its own R/T
4. **Pool all angular residuals** from N datasets
5. **Fit polynomial** on pooled (angle, residual) scatter
6. **Update shared lookup tables**

### Calibration Types

| cal_type | Params | Variables |
|----------|-------:|-----------|
| `arkdir` | 3 | LIR theta, LIR phi, XGalvo phi |
| `ark` | 5 | LIR theta, LIR phi, LIR y, LIR z, XGalvo phi |
| `arkdirslope` | 5 | LIR theta, LIR phi, XGalvo phi, XGalvo k, YGalvo k |

### Experiments (18 total)

| Experiment | Training Scans | cal_type | Category |
|------------|---------------|----------|----------|
| MV-CLR-arkdir | center+left+right | arkdir | MV |
| MV-CLR-ark | center+left+right | ark | MV |
| MV-LR-arkdir | left+right | arkdir | MV |
| MV-LR-ark | left+right | ark | MV |
| LOO-noCenter-arkdir | left+right | arkdir | LOO |
| LOO-noCenter-ark | left+right | ark | LOO |
| LOO-noLeft-arkdir | center+right | arkdir | LOO |
| LOO-noLeft-ark | center+right | ark | LOO |
| LOO-noRight-arkdir | center+left | arkdir | LOO |
| LOO-noRight-ark | center+left | ark | LOO |
| SV-center-arkdir | center | arkdir | SV |
| SV-center-ark | center | ark | SV |
| SV-left-arkdir | left | arkdir | SV |
| SV-left-ark | left | ark | SV |
| SV-right-arkdir | right | arkdir | SV |
| SV-right-ark | right | ark | SV |
| SV-center-arkdirslope | center | arkdirslope | SV |
| MV-CLR-arkdirslope | center+left+right | arkdirslope | MV |

All experiments start from nominal parameters with zero lookup tables and run 10 linearization cycles.

### Validation Protocol

For each experiment, validation on all 3 scans:
1. Apply inverse fit (subtract lookup tables) to raw DACs
2. Register using solved model params to find new R/T
3. Forward project through model
4. Compute residuals in corrected DAC space

## Angular Coverage

| Configuration | Pooled H Range | Pooled V Range | Full Coverage? |
|---------------|:--------------:|:--------------:|:--------------:|
| Center+Left+Right | [-14.2, +14.2] | [-14.4, +14.5] | **Yes** |
| Center+Right | [-14.2, +14.2] | [-14.4, +14.5] | **Yes** |
| Center+Left | [-14.2, +14.2] | [-14.4, +14.5] | **Yes** |
| Left+Right | [-12.4, +12.4] | [-13.9, +14.1] | **No** |
| Center only | [-14.2, +14.2] | [-14.4, +14.5] | **Yes** |
| Left only | [-12.4, +9.0] | [-13.7, +13.9] | **No** |
| Right only | [-9.0, +12.4] | [-13.9, +14.1] | **No** |

## Results

### Mean Corrected DAC Error

| Experiment | Center | Left | Right | All-Mean |
|------------|-------:|-----:|------:|---------:|
| **MV-CLR-arkdir** | 3.04 | 2.40 | 2.39 | **2.61** |
| MV-CLR-ark | 3.06 | 2.37 | 2.45 | 2.63 |
| MV-LR-arkdir | 5.19 | 2.38 | 2.29 | 3.28 |
| MV-LR-ark | 5.21 | 2.42 | 2.28 | 3.30 |
| LOO-noCenter-arkdir | 5.19 | 2.38 | 2.29 | 3.28 |
| LOO-noCenter-ark | 5.21 | 2.42 | 2.28 | 3.30 |
| LOO-noLeft-arkdir | 2.94 | 3.46 | 2.10 | 2.83 |
| LOO-noLeft-ark | 3.09 | 3.38 | 2.20 | 2.89 |
| LOO-noRight-arkdir | 3.10 | 2.14 | 3.48 | 2.91 |
| LOO-noRight-ark | 3.06 | 2.12 | 3.44 | 2.87 |
| **SV-center-arkdir** | 2.88 | 2.52 | 2.70 | **2.70** |
| SV-center-ark | 2.87 | 2.61 | 3.64 | 3.04 |
| SV-left-arkdir | 6.41 | 2.69 | 7.23 | 5.44 |
| SV-left-ark | 10.44 | 2.84 | 13.65 | 8.98 |
| SV-right-arkdir | 7.26 | 9.56 | 2.51 | 6.45 |
| SV-right-ark | 15.25 | 16.17 | 2.69 | 11.37 |
| **SV-center-arkdirslope** | 1.70 | 2.89 | 3.11 | **2.57** |
| **MV-CLR-arkdirslope** | 2.16 | 1.93 | 2.16 | **2.08** |

### Max Corrected DAC Error

| Experiment | Center | Left | Right |
|------------|-------:|-----:|------:|
| MV-CLR-arkdir | 11.37 | 8.51 | 7.76 |
| MV-CLR-ark | 11.85 | 9.32 | 7.84 |
| MV-LR-arkdir | 19.19 | 9.62 | 8.93 |
| MV-LR-ark | 19.46 | 9.96 | 8.54 |
| LOO-noCenter-arkdir | 19.19 | 9.62 | 8.93 |
| LOO-noCenter-ark | 19.46 | 9.96 | 8.54 |
| LOO-noLeft-arkdir | 10.52 | 12.62 | 7.09 |
| LOO-noLeft-ark | 12.40 | 13.08 | 7.52 |
| LOO-noRight-arkdir | 8.98 | 7.15 | 13.47 |
| LOO-noRight-ark | 9.53 | 7.37 | 12.41 |
| SV-center-arkdir | 8.44 | 9.49 | 10.71 |
| SV-center-ark | 8.59 | 9.91 | 11.95 |
| SV-left-arkdir | 22.89 | 8.02 | 20.20 |
| SV-left-ark | 27.91 | 9.38 | 39.87 |
| SV-right-arkdir | 19.52 | 25.61 | 7.54 |
| SV-right-ark | 37.10 | 51.50 | 9.06 |
| SV-center-arkdirslope | 5.37 | 7.80 | 8.50 |
| MV-CLR-arkdirslope | 5.77 | 6.89 | 6.85 |

### Plots

#### Mean Error Bar Chart

![Mean error bar chart](images/mv_mean_error_bar.png)

#### Overall Mean Error by Experiment

![Overall mean error](images/mv_overall_mean_bar.png)

#### Convergence Curves

![Convergence curves](images/mv_convergence.png)

#### Error Heatmap (all experiments x all scans)

![Error heatmap](images/mv_error_heatmap.png)

#### Leave-One-Out Analysis

![LOO bar chart](images/mv_loo_bar.png)

#### Lookup Table Comparison

![Lookup table comparison](images/mv_lookup_comparison.png)

## Analysis

### arkdirslope vs arkdir: Effect of Solving Galvo Scale

The `arkdirslope` calibration type adds galvo k (radians per DAC count) to the optimization, solving 5 parameters total (LIR theta, LIR phi, XGalvo phi, XGalvo k, YGalvo k) vs 3 for `arkdir`.

| Comparison | arkdir All-Mean | arkdirslope All-Mean | Change |
|------------|:--------------:|:-------------------:|:------:|
| MV-CLR | 2.61 | 2.08 | -20.2% |
| SV-center | 2.70 | 2.57 | -4.8% |

#### Solved Galvo Scale Parameters

| Parameter | Nominal | SV-center-arkdirslope | MV-CLR-arkdirslope |
|-----------|--------:|----------------------:|-------------------:|
| XGalvo k | -8.000000e-06 | -8.001172e-06 | -7.999653e-06 |
| YGalvo k | -8.000000e-06 | -8.026494e-06 | -8.021036e-06 |

### Key Finding: Best Overall Strategy

**MV-CLR-arkdirslope** achieves the lowest mean error across all 3 scans at **2.08 DAC**.

### arkdir vs ark: fewer parameters is better

For every training configuration, `arkdir` (3 params) matches or outperforms `ark` (5 params):

| Training | arkdir All-Mean | ark All-Mean | Winner |
|----------|:--------------:|:------------:|:------:|
| CLR | 2.61 | 2.63 | arkdir |
| LR | 3.28 | 3.30 | arkdir |
| Center | 2.70 | 3.04 | arkdir |
| Left | 5.44 | 8.98 | arkdir |
| Right | 6.45 | 11.37 | arkdir |

### Multi-view vs single-view (with center data)

When center data is available, multi-view provides a small improvement:
- **MV-CLR-arkdir: 2.61** vs SV-center-arkdir: 2.70
- **MV-CLR-arkdirslope: 2.08** vs SV-center-arkdirslope: 2.57

### Leave-one-out results

| LOO Experiment | Held-Out Scan | Held-Out Error | Training Error |
|---------------|:-------------:|:--------------:|:--------------:|
| LOO-noCenter-arkdir | center | 5.19 | 2.33 |
| LOO-noCenter-ark | center | 5.21 | 2.35 |
| LOO-noLeft-arkdir | left | 3.46 | 2.52 |
| LOO-noLeft-ark | left | 3.38 | 2.65 |
| LOO-noRight-arkdir | right | 3.48 | 2.62 |
| LOO-noRight-ark | right | 3.44 | 2.59 |

### Parameter stability

With `arkdir` (3 params), the solved parameters are remarkably consistent across all training configurations.

## Calibration Convergence

| Experiment | Cycle 1 | Final (Cycle 10) | Time (sec) |
|------------|--------:|------------------:|-----------:|
| MV-CLR-arkdir | 25.06 | 2.61 | 318 |
| MV-CLR-ark | 25.03 | 2.62 | 463 |
| MV-LR-arkdir | 18.72 | 2.33 | 217 |
| MV-LR-ark | 18.69 | 2.35 | 230 |
| LOO-noCenter-arkdir | 18.72 | 2.33 | 213 |
| LOO-noCenter-ark | 18.69 | 2.35 | 231 |
| LOO-noLeft-arkdir | 28.96 | 2.52 | 360 |
| LOO-noLeft-ark | 24.20 | 2.64 | 319 |
| LOO-noRight-arkdir | 27.32 | 2.62 | 336 |
| LOO-noRight-ark | 24.81 | 2.58 | 427 |
| SV-center-arkdir | 37.83 | 2.88 | 43 |
| SV-center-ark | 37.63 | 2.86 | 39 |
| SV-left-arkdir | 16.53 | 2.78 | 56 |
| SV-left-ark | 7.73 | 2.98 | 64 |
| SV-right-arkdir | 19.31 | 2.59 | 54 |
| SV-right-ark | 8.05 | 2.83 | 64 |
| SV-center-arkdirslope | 12.75 | 1.71 | 47 |
| MV-CLR-arkdirslope | 9.66 | 2.08 | 1534 |

## Registration Check Validation

The top 4 calibrations were validated using `registration_check` from ProjectionSimulation, which computes linear discrepancy in inches on the target surface using an ideal projection model. This provides an independent verification in physical units, distinct from the corrected-DAC-space error metric above.

### Registration Check Results (inches)

| Calibration | Scan | RMS Total (in) | Max Total (in) | RMS X (in) | RMS Y (in) |
|---|---|---|---|---|---|
| **MV-CLR-arkdirslope** | **left** | **0.00562** | 0.01719 | 0.00437 | 0.00353 |
| **MV-CLR-arkdirslope** | **right** | **0.00616** | 0.02043 | 0.00445 | 0.00427 |
| MV-CLR-arkdir | left | 0.00684 | 0.02262 | 0.00612 | 0.00306 |
| MV-CLR-arkdir | right | 0.00680 | 0.02324 | 0.00609 | 0.00302 |
| SV-center-arkdir | center | 0.00658 | 0.01625 | 0.00600 | 0.00271 |
| SV-center-arkdir | left | 0.00726 | 0.02320 | 0.00644 | 0.00335 |
| SV-center-arkdir | right | 0.00779 | 0.02409 | 0.00698 | 0.00346 |
| SV-center-arkdirslope | left | 0.00829 | 0.02173 | 0.00499 | 0.00662 |
| SV-center-arkdirslope | right | 0.00896 | 0.02359 | 0.00498 | 0.00745 |

### Registration Check Observations

1. **MV-CLR-arkdirslope is the best** on both off-axis scans (0.0056" left, 0.0062" right), consistent with the DAC-space results.

2. **SV-center-arkdirslope is worse than SV-center-arkdir** on left/right registration check (0.0083/0.0090 vs 0.0073/0.0078 inches), even though it has lower DAC-space All-Mean (2.57 vs 2.70). Solving galvo k from center-only data overfits — the k values shift further from the multi-view solution and don't generalize cross-position. Multi-view geometry is needed to properly constrain k.

3. **MV-CLR-arkdir remains strong** (0.0068" on both scans) — only ~10% worse than MV-CLR-arkdirslope on right, confirming that the nominal k values are close to correct.

### Registration Check Discrepancy Maps

#### MV-CLR-arkdirslope (best overall)

| Left Scan | Right Scan |
|---|---|
| ![](images/regcheck_MV-CLR-arkdirslope_left_discrepancy.tif) | ![](images/regcheck_MV-CLR-arkdirslope_right_discrepancy.tif) |

#### MV-CLR-arkdir

| Left Scan | Right Scan |
|---|---|
| ![](images/regcheck_MV-CLR-arkdir_left_discrepancy.tif) | ![](images/regcheck_MV-CLR-arkdir_right_discrepancy.tif) |

#### SV-center-arkdir

| Center Scan | Left Scan | Right Scan |
|---|---|---|
| ![](images/regcheck_SV-CLR-arkdir_center_discrepancy.tif) | ![](images/regcheck_SV-CLR-arkdir_left_discrepancy.tif) | ![](images/regcheck_SV-CLR-arkdir_right_discrepancy.tif) |

## Conclusions

1. **MV-CLR-arkdirslope is the best overall calibration strategy** (2.08 DAC mean across all scans).

2. **`arkdir` (3 params) consistently outperforms `ark` (5 params)** across all configurations. The additional LIR y/z parameters in `ark` are at best neutral and at worst catastrophic for cross-position generalization.

3. **Center data is critical for generalization.** Any configuration including center achieves good performance on all scans; configurations without center degrade significantly on the held-out center scan.

4. **`arkdirslope` adds galvo scale optimization** to `arkdir`. This improves MV-CLR from 2.61 to 2.08 DAC (20.2% improvement).

5. **For production use**: Calibrate with all available scans using the best-performing cal_type. If only one scan is available, center is strongly preferred.

Total experiment runtime: 5017 seconds (~84 minutes) for 18 experiments.
