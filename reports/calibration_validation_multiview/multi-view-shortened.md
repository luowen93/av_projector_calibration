# Calibration Validation Summary - Best Results

**Unit:** 16567 | **Date:** 2026-02-16

Top 4 calibration strategies from the multi-view study (18 experiments), validated with `registration_check` from ProjectionSimulation.

| Calibration | Training Data | Params Solved |
|---|---|---|
| **MV-CLR-arkdirslope** | Center+Left+Right | LIR theta, LIR phi, XGalvo phi, XGalvo k, YGalvo k |
| MV-CLR-arkdir | Center+Left+Right | LIR theta, LIR phi, XGalvo phi |
| SV-center-arkdirslope | Center only | LIR theta, LIR phi, XGalvo phi, XGalvo k, YGalvo k |
| SV-center-arkdir | Center only | LIR theta, LIR phi, XGalvo phi |

All use iterative linearization (10 cycles) from nominal params with zero lookup tables. `calibrate_joint` simultaneously solves model params + R/T.

## DAC-Space Validation

| Calibration | Center | Left | Right | All-Mean |
|---|---:|---:|---:|---:|
| **MV-CLR-arkdirslope** | 2.16 | 1.93 | 2.16 | **2.08** |
| MV-CLR-arkdir | 3.04 | 2.40 | 2.39 | 2.61 |
| SV-center-arkdirslope | 1.70 | 2.89 | 3.11 | 2.57 |
| SV-center-arkdir | 2.88 | 2.52 | 2.70 | 2.70 |

Max DAC error:

| Calibration | Center | Left | Right |
|---|---:|---:|---:|
| **MV-CLR-arkdirslope** | 5.77 | 6.89 | 6.85 |
| MV-CLR-arkdir | 11.37 | 8.51 | 7.76 |
| SV-center-arkdirslope | 5.37 | 7.80 | 8.50 |
| SV-center-arkdir | 8.44 | 9.49 | 10.71 |

![Error heatmap](images/mv_error_heatmap.png)

## Registration Check (inches)

Linear discrepancy on target surface via geometric ray-trace in ProjectionSimulation.

| Calibration | Scan | RMS Total | Max Total | RMS X | RMS Y |
|---|---|---:|---:|---:|---:|
| **MV-CLR-arkdirslope** | **left** | **0.00562** | 0.01719 | 0.00437 | 0.00353 |
| **MV-CLR-arkdirslope** | **right** | **0.00616** | 0.02043 | 0.00445 | 0.00427 |
| MV-CLR-arkdir | left | 0.00684 | 0.02262 | 0.00612 | 0.00306 |
| MV-CLR-arkdir | right | 0.00680 | 0.02324 | 0.00609 | 0.00302 |
| SV-center-arkdir | center | 0.00658 | 0.01625 | 0.00600 | 0.00271 |
| SV-center-arkdir | left | 0.00726 | 0.02320 | 0.00644 | 0.00335 |
| SV-center-arkdir | right | 0.00779 | 0.02409 | 0.00698 | 0.00346 |
| SV-center-arkdirslope | left | 0.00829 | 0.02173 | 0.00499 | 0.00662 |
| SV-center-arkdirslope | right | 0.00896 | 0.02359 | 0.00498 | 0.00745 |

## Solved Parameters

| Parameter | Nominal | MV-CLR-arkdirslope | MV-CLR-arkdir | SV-center-arkdirslope | SV-center-arkdir |
|---|---:|---:|---:|---:|---:|
| LIR theta | 0 | -4.471e-04 | -4.696e-04 | -3.662e-04 | -3.580e-04 |
| LIR phi | 1.5708 | 1.56992 | 1.56993 | 1.57002 | 1.57002 |
| XGalvo phi | 3.1416 | 3.14471 | 3.14471 | 3.14476 | 3.14476 |
| XGalvo k | -8.000e-06 | -8.000e-06 | fixed | -8.001e-06 | fixed |
| YGalvo k | -8.000e-06 | **-8.021e-06** | fixed | **-8.026e-06** | fixed |

YGalvo k deviates 0.26-0.33% from nominal. Multi-view constrains k better than single-view.

![Lookup table comparison](images/mv_lookup_comparison.png)

## Key Findings

1. **MV-CLR-arkdirslope is the best overall** at 2.08 DAC mean / 0.006" RMS registration check.
2. **Solving galvo k matters** — 20% improvement in DAC space, 10-18% in inches.
3. **Multi-view is critical for solving k** — SV-center-arkdirslope overfits k, producing worse cross-position results than SV-center-arkdir.
4. **MV-CLR-arkdir is a strong fallback** at 0.0068" with only 3 free parameters.

## Output Files

```
outputs/MV-CLR-arkdirslope_16567/   (best overall)
outputs/MV-CLR_16567/               (best fixed-k)
outputs/SV-CLR-arkdirslope_16567/
outputs/SV-CLR_16567/
```

Each contains: `modelparameters_solved.txt`, `lookup_x.txt`, `lookup_y.txt`, `meshgrid_x.txt`, `meshgrid_y.txt`
