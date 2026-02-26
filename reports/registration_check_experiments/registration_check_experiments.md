# Cross-Position Calibration & Iterative Linearization Experiments

**Unit:** 16567 | **Date:** 2026-02-16

## Objective

Determine whether calibrating on an off-axis scan position (left or right) produces accurate results when validated on other positions, compared to the standard center-calibrated baseline.

The reference pipeline (from `ProjectionSimulation`) calibrates and linearizes on the **center** scan, then validates on left/right. Here we flip this: calibrate on **left** or **right**, then validate on the remaining positions.

## Method

### Iterative Linearization Pipeline

Each calibration experiment follows the reference `iter_lin.m` pipeline, adapted to use `functional.solve_projection` (pure MATLAB) instead of the MEX-compiled version:

1. **Inverse non-linearity correction**: Subtract current lookup tables from raw measured DACs
2. **Joint calibration**: `calibrate_joint` (LM optimizer) solves model params + R/T simultaneously
3. **Forward projection**: Project world points through solved model to get predicted DACs
4. **Polynomial fitting**: Fit residuals (measured - predicted) with composed polynomial:
   - Cycles 1-4: High-order (9) center + low-order (2) edges
   - Cycles 5+: Low-order (4) over entire range
5. **Update lookup tables**: Accumulate fitted corrections into lookup tables
6. Repeat for 10 cycles

### Validation Pipeline

For each validation scan, using the calibration-derived parameters and lookup tables:

1. Apply inverse fit (subtract lookup tables) to the validation scan's raw DACs
2. Register using solved model params to find a new R/T for that scan position
3. Forward project through the model using solved params + new R/T
4. Compute residuals in corrected DAC space and optical radians

### Experiments

| Label | Calibration Scan | Validation Scans | Linearization |
|-------|-----------------|------------------|---------------|
| **Left-calibrated** | LEFT | Center, Right | 10 cycles from nominal params + zero lookup |
| **Right-calibrated** | RIGHT | Center, Left | 10 cycles from nominal params + zero lookup |
| **Center-baseline** | CENTER (pre-solved) | Left, Right | Previously solved (Solved_Fitting) |

All experiments use `arkslope` calibration (7 parameters: LIR theta/phi/y/z, XGalvo phi, XGalvo k, YGalvo k).

## Angular Coverage

A critical constraint for iterative linearization is that the scan must cover sufficient angular range (at least +/-12.5 mechanical degrees) for the polynomial fitting to be reliable.

| Scan | H Range (mech deg) | V Range (mech deg) | Full Coverage? |
|------|-------------------:|-------------------:|:--------------:|
| Center | [-14.2, 14.2] | [-14.4, 14.5] | Yes |
| Left | [-12.4, 9.0] | [-13.7, 13.9] | **No** (H max = 9.0) |
| Right | [-9.0, 12.4] | [-13.9, 14.1] | **No** (H min = -9.0) |

Both off-axis scans fail the +/-12.5 degree H coverage check. The linearization falls back to **low-order polynomial fit only** (order 4) for all cycles, rather than using the composed high-order/low-order strategy. This limits the non-linearity correction quality at the angular edges.

## Results

### Calibration Convergence

| Experiment | Cycle 1 Error | Final Error (Cycle 10) | Time |
|------------|-------------:|----------------------:|-----:|
| Left-calibrated | 5.71 DAC | 1.68 DAC | 61 sec |
| Right-calibrated | 6.93 DAC | 1.57 DAC | 65 sec |

Both converge well despite limited angular coverage. Most improvement occurs in cycles 1-3.

### Mean DAC Error (corrected space)

| Experiment | Center | Left | Right |
|------------|-------:|-----:|------:|
| Left-calibrated | 5.58 | **1.68** | 5.10 |
| Right-calibrated | 9.00 | 6.59 | **1.57** |
| Center-baseline | **1.68** | 5.35 | 5.04 |

![Mean error bar chart](images/mean_error_bar.png)

### Max DAC Error (corrected space)

| Experiment | Center | Left | Right |
|------------|-------:|-----:|------:|
| Left-calibrated | 19.45 | **5.87** | 21.42 |
| Right-calibrated | 20.42 | 24.58 | **4.79** |
| Center-baseline | **5.18** | 22.83 | 24.86 |

![Max error bar chart](images/max_error_bar.png)

### Mean Raw DAC Error

| Experiment | Center | Left | Right |
|------------|-------:|-----:|------:|
| Left-calibrated | 5.46 | **1.68** | 5.07 |
| Right-calibrated | 9.06 | 6.61 | **1.56** |
| Center-baseline | **1.69** | 5.36 | 5.04 |

### Cross-Validation Heatmap

![Error heatmap](images/error_heatmap.png)

The diagonal pattern is clear: each calibration performs best on its own scan position (~1.6 DAC), with degraded performance on other positions (~5-9 DAC).

### RMS Optical Radian Residuals

| Experiment | Center DH/DV | Left DH/DV | Right DH/DV |
|------------|:------------:|:----------:|:-----------:|
| Left-cal | 9.4e-05 / 5.2e-05 | **2.3e-05 / 2.0e-05** | 7.3e-05 / 6.7e-05 |
| Right-cal | 1.1e-04 / 1.1e-04 | 9.9e-05 / 8.0e-05 | **2.4e-05 / 1.6e-05** |
| Center-base | **2.1e-05 / 2.2e-05** | 6.5e-05 / 8.0e-05 | 6.0e-05 / 7.8e-05 |

## Error Distributions

### Left-calibrated
![Left-calibrated histograms](images/histogram_left_calibrated.png)

### Right-calibrated
![Right-calibrated histograms](images/histogram_right_calibrated.png)

### Center-baseline
![Center-baseline histograms](images/histogram_center_baseline.png)

## Spatial Residual Maps

### Left-calibrated
![Left-calibrated quiver](images/quiver_left_calibrated.png)

### Right-calibrated
![Right-calibrated quiver](images/quiver_right_calibrated.png)

### Center-baseline
![Center-baseline quiver](images/quiver_center_baseline.png)

## Linearization Lookup Tables

![Lookup table comparison](images/lookup_comparison.png)

The top panels show the absolute correction curves; the bottom panels show the difference from the center-calibrated baseline. Left and right calibrations produce similar correction magnitudes but with offsets and shape differences, particularly in the H (horizontal) direction where angular coverage is limited.

## Solved Parameter Comparison

| Parameter | Nominal | Left-cal | Right-cal | Center-cal |
|-----------|--------:|---------:|----------:|-----------:|
| LIR theta (1) | 0.000e+00 | -6.62e-04 | -5.49e-04 | -4.47e-04 |
| LIR phi (2) | 1.571e+00 | 1.570e+00 | 1.569e+00 | 1.570e+00 |
| LIR y (4) | 0.000e+00 | -11.23 | +24.97 | 0.00 |
| LIR z (5) | 0.000e+00 | +2.26 | +2.63 | 0.00 |
| XGalvo phi (7) | 3.142e+00 | 3.145e+00 | 3.144e+00 | 3.145e+00 |
| XGalvo k (26) | -8.000e-06 | -8.010e-06 | -8.010e-06 | -8.007e-06 |
| YGalvo k (27) | -8.000e-06 | -8.025e-06 | -8.024e-06 | -8.028e-06 |

Notable: LIR y (4) diverges dramatically between left (-11.2) and right (+25.0) calibrations, while center leaves it at nominal (0.0). LIR y and z are spatial offsets of the laser input ray that trade off with the extrinsic translation, making them weakly determined from a single off-axis scan. The k-parameters (galvo slopes) are more consistent across all three calibrations.

## Analysis

### Self-performance is excellent

Each calibration achieves ~1.6 DAC mean error on its training scan, regardless of whether the scan covers the full angular range. The iterative linearization converges within 3-4 cycles even with limited coverage.

### Cross-position transfer is asymmetric

The center-calibrated baseline transfers better to off-axis positions than off-axis calibrations transfer to center:

- **Center -> Left/Right**: 5.35 / 5.04 DAC (symmetric, ~5 DAC gap)
- **Left -> Center/Right**: 5.58 / 5.10 DAC (center degraded by 3.3x vs self)
- **Right -> Center/Left**: 9.00 / 6.59 DAC (center degraded by 5.7x vs self)

The right-calibrated model transfers worst to center (9.0 DAC), likely because its angular coverage is most asymmetric (H range: -9.0 to +12.4 degrees), leaving the negative H region poorly constrained.

### Why off-axis calibration degrades

Two factors contribute to the transfer gap:

1. **Incomplete angular coverage**: Off-axis scans cover only ~21 degrees of H range (vs. ~28 for center). The polynomial fit for galvo non-linearity is reliable only within the observed range. When validating on a different position that uses angles outside this range, the extrapolated correction is inaccurate.

2. **Parameter coupling with limited geometry**: With points concentrated on one side of the field, the LIR spatial parameters (y, z) become strongly coupled with the extrinsic translation. The solver finds a locally optimal combination that works for the training position but doesn't generalize. The large LIR y excursions (-11 for left-cal, +25 for right-cal) confirm this.

### Center calibration remains optimal

The center scan's symmetric angular coverage (H: [-14.2, +14.2]) provides:
- Full-range non-linearity characterization
- Better parameter decoupling (targets span both sides of the field)
- Balanced lookup tables that extrapolate more gracefully to off-axis positions

## Conclusion

1. **Iterative linearization works on off-axis scans**, converging to ~1.6 DAC self-error in 10 cycles despite limited angular coverage. The low-order polynomial fallback provides adequate non-linearity correction within the observed range.

2. **Off-axis calibration does not transfer well to other positions.** Left-calibrated and right-calibrated models degrade to 5-9 DAC mean error when applied to other scan positions, compared to ~5 DAC for the center-calibrated baseline.

3. **Center calibration is the optimal single-scan strategy.** Its symmetric angular coverage provides the best non-linearity characterization and most balanced parameter estimation. Both off-axis validations (left: 5.35, right: 5.04 DAC) are comparable and symmetric.

4. **The ~5 DAC cross-position floor is a fundamental limitation** of single-scan calibration with center-derived fitting tables. Reducing it would require either multi-scan joint calibration or position-dependent non-linearity models.

5. **Right-calibrated model transfers worst** (9.0 DAC to center), consistent with its most asymmetric angular coverage and largest LIR y deviation (+25 from nominal).
