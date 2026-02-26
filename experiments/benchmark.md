# Iterative Linearization Benchmark Results

Generated: 25-Feb-2026 15:02:20

## Configuration

| Parameter | Value |
|---|---|
| Calibration type | arkdirslope (5 variables) |
| Variables | LIR Theta, LIR Phi, XGalvo Phi, XGalvo K, YGalvo K |
| Linearization cycles | 20 |
| Fitting method | loess1d2d (quadratic) |
| Phase 1 span (cycles 1-15) | 0.25 |
| Phase 2 span (cycles 16-20) | 0.20 |
| 2D LOESS post-refinement span | 0.15 |
| Galvo separation (e) | 0.72 in |
| LASER nominals | long_throw_nominals.txt |
| VISION nominals | lv_nominals.txt |

## Results Summary (RMS in inches)

| Serial | Test | Side | Scan | Center RMS | Avg L/R RMS | Left RMS | Right RMS | 3D/EI RMS | Status |
|--------|------|------|------|------------|-------------|----------|-----------|-----------|--------|
| 13004 | AV | LASER | scan_1 | 0.00247 | 0.00833 | 0.00828 | 0.00838 | - | OK |
| 13009 | AV | LASER | scan_1 | 0.00242 | 0.00746 | 0.00738 | 0.00754 | 3D: 0.01234 | OK |
| 13010 | AV | LASER | scan_1 | 0.03570 | 0.13424 | 0.17946 | 0.08903 | - | OK |
| 13010 | AV | LASER | scan_2 | - | - | - | - | - | FAIL |
| 13010 | AV | LASER | scan_3 | - | - | - | - | - | FAIL |
| 130120 | AV | LASER | scan_1 | 4.64970 | 0.70893 | 0.70376 | 0.71410 | - | OK |
| 13016 | AV | LASER | scan_1 | 0.01861 | 0.04203 | 0.04917 | 0.03489 | 3D_TargetDacsLaser13016: 0.47709 | OK |
| 13016 | BOEING | LASER | scan_1 | 0.00316 | 0.00750 | 0.00742 | 0.00758 | - | OK |
| 13016 | BOEING | VISION | scan_1 | 0.00327 | 0.01059 | 0.01153 | 0.00966 | EI_Camera: 0.00844; EI_Laser: 0.12923 | OK |
| 13023 | AV | LASER | scan_1 | - | - | - | - | - | FAIL |
| 13023 | AV | VISION | scan_1 | - | - | - | - | - | FAIL |
| 13059 | AV | LASER | scan_1 | 0.02628 | 0.04248 | 0.02899 | 0.05597 | 3D: 0.12918 | OK |
| 13066 | AV | LASER | scan_1 | 0.02000 | 0.08183 | 0.07429 | 0.08936 | 3D_TargetDacsLaser13066: 0.25373 | OK |
| 13066 | BOEING | LASER | scan_1 | 0.00303 | 0.00722 | 0.00640 | 0.00803 | - | OK |
| 13066 | BOEING | VISION | scan_1 | 0.00388 | 0.01027 | 0.00980 | 0.01074 | EI_Camera: 0.00750; EI_Laser: 0.24875 | OK |
| 13076 | AV | LASER | scan_1 | 4.34338 | 3.08430 | 6.00226 | 0.16635 | - | OK |
| 13076 | AV | VISION | scan_1 | 0.04759 | 0.25853 | 0.43524 | 0.08182 | - | OK |

## Errors

- **13010/AV/LASER/scan_2**: iter_lin failed: Measured angles do not cover sufficient scan region (min. +- 12.5 degrees) to compute fits! See console window.
- **13010/AV/LASER/scan_3**: iter_lin failed: Measured angles do not cover sufficient scan region (min. +- 12.5 degrees) to compute fits! See console window.
- **13023/AV/LASER/scan_1**: iter_lin failed: Measured angles do not cover sufficient scan region (min. +- 12.5 degrees) to compute fits! See console window.
- **13023/AV/VISION/scan_1**: iter_lin failed: Measured angles do not cover sufficient scan region (min. +- 12.5 degrees) to compute fits! See console window.

## Notes

- All RMS values are total (sqrt of X^2 + Y^2) in inches
- L/R scans are validated by registering to center-solved params + lookup tables
- 3D/EI targets are validated the same way (register + lookup correction + discrepancy)
- 13041 skipped if no center/left/right split found (only has founddacs.txt)
