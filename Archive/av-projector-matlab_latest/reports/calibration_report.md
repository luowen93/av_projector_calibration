# ARK Calibration Solver Test Report

This report summarizes the results of the `test_ark_solver.m` script, which verifies the 'ark' calibration method of the `av.AvProjector` class.

## Test Environment

*   **Date:** 2026-01-20
*   **Script:** `tests/test_ark_solver.m`

## Test Summary

The script generates a 20x20 grid of 400 synthetic points at Z = -120 inches. It then perturbs known model parameters, generates synthetic DAC data, and runs the 'ark' calibration solver to see how well it recovers the original perturbations.

## Results

The following table shows the error between the solved parameters and the known (perturbed) target values. The error is the `solved_value - target_value`.

```
--- Starting ARK Calibration Solver Test ---

Generated a 20 x 20 grid of 400 synthetic points at Z = -120 inches.

--- Running Parameter Recovery Tests ---
-------------------------------------------------------------------------------------------------------------------------------------
Perturbed Parameter (Case)                Err: LIR Theta    Err: LIR Phi    Err: LIR YMM    Err: LIR ZMM   Err: YG Theta
-------------------------------------------------------------------------------------------------------------------------------------
LaserInputRayThetaRadians (+5.0e-03)           1.648e-17      -2.220e-16      -6.565e-14      -4.438e-13      -1.233e-17
LaserInputRayThetaRadians (-5.0e-03)           1.726e-16      -2.220e-16      -5.772e-13      -6.191e-13      -1.788e-17
LaserInputRayPhiRadians (+5.0e-03)            -1.458e-16       2.220e-16       4.789e-13       7.881e-13       8.049e-18
LaserInputRayPhiRadians (-5.0e-03)            -1.908e-17       0.000e+00      -7.413e-14      -8.934e-14      -6.341e-17
LaserInputRayYMM (+1.0e+00)                    6.964e-16       0.000e+00      -2.269e-12      -6.132e-14       7.418e-17
LaserInputRayYMM (-1.0e+00)                    5.760e-17       4.441e-16      -1.679e-13       1.594e-12      -4.063e-17
LaserInputRayZMM (+1.0e+00)                    9.519e-17       2.220e-16      -4.149e-13       6.877e-13       5.167e-17
LaserInputRayZMM (-1.0e+00)                    4.091e-17       0.000e+00      -2.030e-13       1.098e-13       8.787e-17
YGalvoAxisThetaRadians (+5.0e-03)              4.880e-16       2.220e-16      -1.603e-12       6.721e-13       7.026e-17
YGalvoAxisThetaRadians (-5.0e-03)              3.252e-16       0.000e+00      -1.023e-12       2.088e-13      -1.735e-17
-------------------------------------------------------------------------------------------------------------------------------------

--- All tests complete. ---
```

## Notes

The MATLAB `lsqcurvefit` function often reported a "Local minimum possible" warning. This is expected in this type of optimization and does not necessarily indicate a failure of the solver, but rather that the solution converged to a point where further steps did not significantly improve the result.