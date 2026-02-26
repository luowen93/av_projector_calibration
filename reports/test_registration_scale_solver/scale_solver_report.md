# Scale Recovery Report: `register_lsq_scale`

**Date:** 2026-02-23
**Branch:** `mirror_coupling`
**Unit config:** LG2 nominal (`data/default_params/lg2_nominal.txt`)

---

## 1. Purpose

This report characterizes the joint R/T + galvo-scale solver (`register_lsq_scale`) under realistic, non-identity registration conditions. The solver augments the standard 7-DOF Levenberg-Marquardt registration (3 translation + 4 quaternion) with 1 or 2 additional unknowns for `XGalvoRadiansPerCount` (k_x) and/or `YGalvoRadiansPerCount` (k_y).

The key questions addressed:

1. Can the solver recover k when R and T are far from identity?
2. How does recovery degrade as the scale perturbation grows?
3. What happens when only one scale axis is freed while the other is wrong?
4. What is the minimum point count needed for reliable recovery?

## 2. Test Configuration

All experiments use synthetic data: world points are projected through the forward model with known (perturbed) parameters to generate ground-truth DAC values. The solver then attempts to recover those parameters from the DACs and world points alone.

| Parameter | Value |
|-----------|-------|
| Nominal k_x, k_y | -8.0e-6 rad/count |
| World points | NxN grid at Z=0, spanning +/-40 in |
| Default grid | 10x10 (100 points) |
| Default dk | 0.050e-6 rad/count (0.62% of nominal) |
| Default R | Rz(+5 deg) * Ry(-3 deg) * Rx(+4 deg) |
| Default T | [6, -4, -120] in |
| Solver | `lsqcurvefit` (LM), central FD, per-variable step sizes |

The per-variable finite-difference step size is critical: k variables (scaled by 1e6 internally) use a step of 1e-2, while T and q variables use 1e-4. This equalizes Jacobian column norms so the optimizer adjusts k rather than absorbing the scale error into R/T.

## 3. Results

### 3.1 Baseline Recovery (Section 1)

With the perturbed R/T, all three solve modes recover their target parameters to machine precision:

| Mode | k_x error | k_y error | R error (Frob) | T error (in) | DAC error |
|------|-----------|-----------|-----------------|--------------|-----------|
| `'x'` (k_x only) | 1.7e-21 | — (held) | 5.1e-16 | 2.8e-15 | 0.000000 |
| `'y'` (k_y only) | — (held) | 0.0 | 1.2e-15 | 6.0e-15 | 0.000000 |
| `'xy'` (both) | 6.8e-21 | 8.5e-21 | 5.3e-17 | 1.3e-13 | 0.000000 |

All errors are at or below IEEE 754 double-precision noise floor. The non-identity R/T does not impair recovery.

### 3.2 dk Magnitude Sweep (Section 2)

The scale perturbation dk was swept from 0.001e-6 to 1.0e-6 rad/count (0.01% to 12.5% of nominal) with `mode='xy'` and the default perturbed R/T.

| dk (rad/count) | dk (% nominal) | k_x error | k_y error | R error (Frob) | T error (in) |
|----------------|----------------|-----------|-----------|----------------|--------------|
| 1.0e-9  | 0.01% | 1.5e-20 | 1.7e-20 | 1.4e-15 | 2.7e-13 |
| 5.0e-9  | 0.06% | 1.5e-20 | 1.4e-20 | 3.7e-16 | 2.6e-13 |
| 1.0e-8  | 0.13% | 6.8e-21 | 1.0e-20 | 1.8e-16 | 1.3e-13 |
| 2.5e-8  | 0.31% | 5.1e-21 | 8.5e-21 | 6.0e-16 | 1.3e-13 |
| 5.0e-8  | 0.63% | 6.8e-21 | 6.8e-21 | 1.2e-15 | 1.1e-13 |
| 1.0e-7  | 1.25% | 3.6e-20 | 3.9e-20 | 1.2e-15 | 6.0e-13 |
| 2.0e-7  | 2.50% | 2.2e-20 | 2.2e-20 | 1.5e-15 | 3.1e-13 |
| 5.0e-7  | 6.25% | 6.8e-21 | 6.8e-21 | 1.1e-15 | 1.1e-13 |
| 1.0e-6  | 12.50% | 1.7e-20 | 1.3e-20 | 8.7e-16 | 2.3e-13 |

Recovery is uniformly at machine precision across the entire range. There is no degradation with increasing dk.

![dk sweep](images/dk_sweep.png)

### 3.3 R/T Perturbation Sweep (Section 3)

The rotation magnitude was swept from 0 to 20 deg (applied as Rz(1.25x), Ry(-0.75x), Rx(x)) with proportional lateral translation offsets from 0 to 40 in. dk was fixed at 0.050e-6, `mode='xy'`.

| Rotation (deg) | T_xy offset (in) | k_x error | k_y error | R error (Frob) | T error (in) |
|-----------------|-------------------|-----------|-----------|----------------|--------------|
| 0  | 0  | 1.5e-20 | 1.4e-20 | 5.5e-16 | 2.0e-13 |
| 1  | 2  | 5.1e-21 | 5.1e-21 | 5.1e-16 | 7.1e-14 |
| 2  | 4  | 1.0e-20 | 1.0e-20 | 8.6e-16 | 1.6e-13 |
| 5  | 10 | 2.7e-20 | 2.7e-20 | 1.6e-15 | 4.3e-13 |
| 10 | 20 | 3.4e-21 | 3.4e-21 | 5.6e-16 | 5.7e-14 |
| 15 | 30 | 1.9e-20 | 1.7e-20 | 2.1e-15 | 2.6e-13 |
| 20 | 40 | 6.8e-21 | 5.1e-21 | 7.6e-16 | 7.2e-14 |

The solver is completely insensitive to R/T magnitude within this range. Recovery stays at machine precision even at 20 deg rotation with 40 in lateral offset.

![R/T sweep](images/rt_sweep.png)

### 3.4 Cross-Coupling: Holding One Scale Wrong (Section 4)

This is the critical failure mode. When both k_x and k_y are perturbed but only k_x is freed (`mode='x'`), the solver cannot fully compensate. The wrong k_y creates a systematic V-axis error that leaks into the k_x estimate and inflates residuals.

| dk (rad/count) | dk (% nom) | k_x recovery error | DAC error (`'x'`) | DAC error (`'xy'`) |
|----------------|------------|--------------------|--------------------|---------------------|
| 1.0e-8  | 0.13% | 9.6e-9  | 0.63  | 0.000000 |
| 2.5e-8  | 0.31% | 2.4e-8  | 1.57  | 0.000000 |
| 5.0e-8  | 0.63% | 4.8e-8  | 3.15  | 0.000000 |
| 1.0e-7  | 1.25% | 9.8e-8  | 6.35  | 0.000000 |
| 2.0e-7  | 2.50% | 2.0e-7  | 12.89 | 0.000000 |
| 5.0e-7  | 6.25% | 5.4e-7  | 33.79 | 0.000000 |

Key observations:

- **DAC error scales linearly with dk** when one axis is held wrong (~63 DAC per 1e-6 rad/count of held-wrong error).
- **k_x recovery error is ~96% of the true dk**, meaning essentially all of the held-wrong k_y error leaks into the k_x estimate.
- **Solving `'xy'` eliminates the problem entirely** — zero residual at every dk level.

This is the most likely explanation for discrepancies a colleague may observe: if `scale_mode` is set to `'x'` or `'y'` when both scales have drifted, the solver will produce biased results with large residuals.

![Cross-coupling](images/cross_coupling.png)

### 3.5 Grid Density Effect (Section 5)

Grid size was swept from 4x4 (16 points) to 20x20 (400 points) with `mode='xy'`, default perturbed R/T, and dk=0.050e-6.

| Grid | Points | k_x error | k_y error | R error (Frob) | T error (in) |
|------|--------|-----------|-----------|----------------|--------------|
| 4x4  | 16  | 4.9e-20 | 5.3e-20 | 9.9e-16 | 8.0e-13 |
| 6x6  | 36  | 2.7e-20 | 2.7e-20 | 6.9e-16 | 4.1e-13 |
| 8x8  | 64  | 2.0e-20 | 2.2e-20 | 1.9e-15 | 3.4e-13 |
| 10x10 | 100 | 6.8e-21 | 8.5e-21 | 1.8e-16 | 1.4e-13 |
| 15x15 | 225 | 3.4e-21 | 3.4e-21 | 9.8e-17 | 4.3e-14 |
| 20x20 | 400 | 8.5e-21 | 8.5e-21 | 7.4e-16 | 1.4e-13 |

Even 16 points achieve machine-precision recovery. In the noise-free synthetic case, the problem is well-conditioned at any reasonable grid density. In practice with measurement noise, denser grids will help by averaging out per-point errors.

![Grid density](images/grid_density.png)

## 4. Discussion

### Why does the solver work so well?

The forward model is smooth and the Jacobian columns for k are well-separated from R/T by design. The per-variable finite-difference step sizes (1e-2 for k_scaled, 1e-4 for T/q) are critical — without them, the k column norms are ~30x smaller than the q columns, and the optimizer adjusts R/T instead of k. This was the fix in commit `2f614c7`.

### What can go wrong in practice?

1. **Wrong `scale_mode`**: As Section 4 shows, solving for one axis while the other is wrong produces large, systematic residuals. Always use `'xy'` unless there is strong evidence that only one axis has drifted.

2. **Measurement noise**: These tests use noise-free synthetic data. Real scan data will have target localization error, which sets a noise floor on recovery. The solver's conditioning is good, but noisy data will limit achievable k precision.

3. **Initial R/T estimate**: The solver initializes from `register()` (standard R/T-only solve). If the k error is large enough to corrupt the initial R/T, the LM refinement may converge to a local minimum. This was not observed in testing up to dk = 1.0e-6 (12.5% of nominal), but could occur at extreme perturbations.

4. **Linearization coupling**: In the full pipeline, lookup tables interact with the model parameters. A wrong k during iterative linearization will produce biased lookup tables, which then bias subsequent registrations. The scale solver should ideally be run before or within the linearization loop.

## 5. Recommendations

1. **Default to `scale_mode='xy'`** for registration unless the application specifically requires freezing one axis.
2. If large DAC residuals (~1+ DAC) are observed after `register_lsq_scale`, check whether the `scale_mode` matches the actual drift — Section 4 shows this is the primary failure mode.
3. The solver is robust to R/T perturbation and dk magnitude within the tested ranges. No special initialization or conditioning is needed beyond the existing per-variable FD step sizes.

## 6. Reproduction

```matlab
run('reports/test_registration_scale_solver/run_report.m')
```

Results are saved to `reports/test_registration_scale_solver/report_results.mat`.
