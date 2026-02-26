# Projector Solver Convergence Analysis
_10-Parameter Sweep at +/- 0.01 Rad (10 mrad)_

> **Note:** Window Parameters Were Excluded from this Analysis as they are not used in projector calculations

---

## Executive Summary

### Baseline (1 Iteration): Universal Failure
- **Result:** All 10 parameters diverged significantly.
- **Error Range:** `Norm(dx)` ranged from `18.0` to `1284.5`.

### 2 Iterations: Partial Success (60%)
- **Result:** 6 out of 10 parameters converged.
- **Details:** 4 parameters (Laser Phi, Y-Mirror Theta, X/Y-Mirror Phi) failed but with drastically reduced error, with `Norm(dx)` values between `1.1` and `4.3`.

### 3 Iterations: Success
- **Result:** 100% Convergence.
- **Details:** Every parameter resolved successfully.

---

## Sensitive Parameters (Failed at 2 Iterations)

These parameters required 3 iterations to converge and showed the highest instability.

### Laser Input Ray Phi
- **1 Iter:** 🔴 Failure (`dx: ~676`)
- **2 Iters:** 🟡 Near-Success (`dx: ~1.25`)
- **3 Iters:** 🟢 Converged

### Y Mirror Normal Theta
- **1 Iter:** 🔴 Failure (`dx: ~815-881`)
- **2 Iters:** 🟡 Near-Success (`dx: ~1.16`)
- **3 Iters:** 🟢 Converged

### X Mirror Normal Phi
- **1 Iter:** 🔴 Failure (`dx: ~1117`)
- **2 Iters:** 🔴 Failure (`dx: ~3.40`)
- **3 Iters:** 🟢 Converged

### Y Mirror Normal Phi
- **1 Iter:** 🔴 Failure (`dx: ~1250`)
- **2 Iters:** 🔴 Failure (`dx: ~4.26`)
- **3 Iters:** 🟢 Converged

---

## Stable Parameters (Solved at 2 Iterations)

These parameters failed at 1 iteration but recovered fully at 2 iterations.

| Parameter             | 1 Iter | 2 Iters | 3 Iters |
|-----------------------|:------:|:-------:|:-------:|
| Laser Input Ray Theta | 🔴     | 🟢      | 🟢      |
| X Galvo Axis Theta    | 🔴     | 🟢      | 🟢      |
| X Galvo Axis Phi      | 🔴     | 🟢      | 🟢      |
| Y Galvo Axis Theta    | 🔴     | 🟢      | 🟢      |
| Y Galvo Axis Phi      | 🔴     | 🟢      | 🟢      |
| X Mirror Normal Theta | 🔴     | 🟢      | 🟢      |

> _All stable parameters had a `Norm(dx) > 18.0` at 1 iteration._

---
<p align="center">Generated for Aligned Vision | Data source: Console Output (Test Indices 1-22)</p>
