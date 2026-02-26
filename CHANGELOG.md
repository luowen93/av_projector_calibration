# CHANGELOG

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

### Unreleased

### Removed

- `+av/` - Object-oriented projector class package (AvProjector, est_optical_angles, pnp_solve, project_close_points, refine_transform). Superseded by `+functional/` package.
- `legacy/` - Historical standalone MATLAB/Python reference implementations (projector.m, quaternion helpers, transform solvers). All functionality ported to `+functional/` and `+quat/` packages.
- `compare_implementations.m`, `compare_prediction.m` - OOP vs functional comparison scripts, no longer needed
- `example.m`, `example_calibrate_previous.m` - OOP-dependent example scripts
- 6 OOP-dependent tests: `test_ark_solver.m`, `test_transform_consistency.m`, `test_roundtrip_error.m`, `test_perturbation_sensitivity.m`, `test_initial_guess_comparison.m`, `test_newton_convergence.m`

### Added

- `data/16567/` - Short throw projector scan data (center, left, right) with new solver outputs
- `data/13016LVC/` - Long throw (LVC) projector scan data (center, left, right)
- `data/reorganized/` - Multi-projector benchmark dataset (13004, 13009, 13010, 130120, 13016, 13023, 13041, 13059, 13066, 13076) with LASER/VISION/BOEING scan variants and nominal parameter files
- `data/default_params/shortthrow_nominals.txt` - Short throw nominal parameters
- `experiments/` - All benchmark, sweep, and registration check scripts moved from root
- `experiments/run_benchmark.m` - Multi-projector benchmark across all reorganized data (arkdirslope, loess1d2d)
- `experiments/run_16567_benchmark.m` - 16567 benchmark with standard vs scale-adjusted registration comparison
- `experiments/run_13016LVC.m` - 13016LVC long throw calibration
- `experiments/run_loess_span_sweep.m` - LOESS span parameter sweep
- `experiments/test_ygalvo_fix.m` - YGalvo PtY data entry error A/B test
- `mex.md` - Documentation on MEX binary consistency with calc_rays mirror-galvo coupling

### Changed

- `iter_lin.m` - Added final calibration step after 2D LOESS refinement: re-applies lookup tables and runs calibrate_joint one last time so returned params/R/T are consistent with fully-updated lookups (matches colleague's implementation)
- Experiment scripts now use portable `fileparts(fileparts(mfilename('fullpath')))` instead of hardcoded paths

### Removed

- `LOESS/` - Archived snapshot folder, all code integrated into root
- `local_smoothing/` - Historical intermediate snapshot, superseded
- `iterative_linearization/` - Original monolithic snapshot, superseded
- `LOESS_2D/` - Research documentation, findings implemented in iter_lin.m

### Previously added (carried from Unreleased)

- `run_calibration_comparison.m` - script to compare joint calibration results across different scan views
- `+functional/calibrate_joint.m` - joint optimization of parameters and R/T transforms simultaneously, solving the compensation artifact problem where R/T absorbs parameter errors in alternating approaches
- `tests/test_calibrate_joint.m` - comparison test between alternating and joint calibration methods
- `+functional/calibrate.m` - functional implementation of projector calibration (ark, arkdir, slopegalvo)
- `+functional/est_optical_angles.m` - optical angle estimation for self-contained functional package
- `+functional/load_fit_data.m` - utility to load fitting lookup-table text files into a struct for `register_lsq`
- `+functional/register_lsq_scale.m` - least-squares registration with optional joint solve of galvo scale parameters (XGalvoRadiansPerCount, YGalvoRadiansPerCount)
- `example_calibrate.m` - calibration workflow example
- Test suite: `test_ark_solver_functional.m`, `test_convergence.m`
- `tests/convergence.html` - convergence analysis report
- `run_all_diagnostics.m` - runs full test suite
- `data/13004/` projector scan data
- Documentation: `instructions.md`, `instructions_functional_calibrate.md`, `instructions_solver_test.md`

### Changed

- `+functional/calibrate.m` - added `flag` output (struct with `.value`/`.desc`), input validation with early-return, `lsqcurvefit` exitflag check, register flag propagation, new cal_types `'arkslope'`/`'arkdirslope'`, cleaner preallocation
- `+functional/calibrate_joint.m` - added `flag` output, cal_type validation, `lsqcurvefit` exitflag check, register flag propagation, re-enabled diagnostic logging, cleaner preallocation
- `+functional/register.m` - added `flag` output, 500-iteration convergence guard, proper docstring
- `+functional/register_lsq.m` - fitting correction moved from input-side (pre-correcting measured DACs) to output-side (correcting model-predicted DACs inside cost function), register flag propagation, removed `'Options'` varargin
- `+functional/solve_projection.m` - `av.est_optical_angles` replaced with `functional.est_optical_angles` (package self-contained), improved convergence error message includes `norm(dx)` value
- `tests/test_ark_solver_functional.m` - updated to use joint optimization with 'ark' calibration type, now tests all 5 ark parameters (LIR theta, phi, Y, Z; XGalvo phi) with non-identity coordinate transforms

### Fixed

- #7: Joint R/T and parameter optimization implemented via `calibrate_joint()`. Solves the compensation artifact where alternating optimization allows R/T transforms to absorb parameter errors, trapping the solver in local minima. Joint optimization recovers parameters to machine precision (~1e-12) even with non-identity coordinate transforms.
- #6: Convergence testing verified 3 iterations sufficient for 1 DAC threshold at +/-0.010 rad parameter deviation
- #8, #9: Parameter recovery tests passing for ark calibration method

### [0.2.0] - 2026-02-23

### Added

- `+functional/local_smooth_fit.m` - 1D LOWESS/LOESS wrapper using `smooth()` for local regression fitting with duplicate x-value handling and pchip interpolation to evaluation grids
- `+functional/loess_2d_fit.m` - 2D LOESS surface fit wrapper using `fit()` with `'loess'` fittype for cross-axis residual capture
- `+functional/register_lsq.m` - Least-squares registration solver using `lsqcurvefit` (Levenberg-Marquardt) with optional fitting lookup table correction
- `run_16567.m` - Single-run calibration + registration check script for projector 16567
- `run_16567_sweep.m` - Side-by-side comparison sweep of all three fitting methods
- `run_register_test.m` - Registration method comparison (register vs register_lsq with various finite difference settings)
- `LOESS/` - Drop-in replacement folder with all modified/new files for easy deployment
- `LOESS_2D/` - Reports documenting 2D LOESS experiments and fitting method comparison results

### Changed

- `iter_lin.m` - Selectable fitting methods via `fit_method` variable at top of file:
  - `'piecewise'` — Original 3-region polynomial (15 cycles, base MATLAB only)
  - `'loess1d'` — 1D LOESS with 2-phase span schedule (20 cycles)
  - `'loess1d2d'` — 1D LOESS + post-loop 2D LOESS surface fit (20 cycles, default)
  - Original piecewise code extracted into `piecewise_fit()` local function
  - Post-loop 2D refinement captures cross-axis (H x V) residual structure
  - Optional 10th argument `smooth_opts` struct for programmatic control
- `lin_check.m` - `num_cycles` changed from 15 to 20 for 2-phase LOESS span schedule
- `+functional/calibrate_joint.m` - `functional_solve_projection_mex` changed to `functional.solve_projection` (pure MATLAB fallback; revert if MEX DLL available)
- `+functional/calc_rays.m` - Mirror-galvo axis coupling: tilts X mirror rest normal by delta rotation between nominal and actual X galvo axis; improved cubic coefficient guard for all-zeros and NaN cases

### Performance (Projector 16567, arkslope 7 params)

| Method | Center RMS | Center Max | Left RMS | Right RMS | Avg L/R |
|---|---|---|---|---|---|
| piecewise (15 cyc) | 0.00348 | 0.00993 | 0.01011 | 0.01059 | 0.01035 |
| loess1d (20 cyc) | 0.00302 (-13%) | 0.00825 (-17%) | 0.01008 | 0.01051 | 0.01030 |
| loess1d2d (20 cyc) | **0.00209 (-40%)** | **0.00726 (-27%)** | 0.01002 | 0.01091 | 0.01046 |

All values in inches. Left/right are validation positions not used during calibration.

**New dependency:** Curve Fitting Toolbox (for `smooth()` and `fit()`). Only required for `'loess1d'` and `'loess1d2d'` methods; `'piecewise'` uses base MATLAB only.

### [0.1.5] - 2025-12-09

### Added

- Added "example_functional.m" to show solve_projection functionality to return dacs and angles
- Added "example_transform.m" to demonstrate transform solve
- Added "check_transform.m" to show repeatability of transform solver

### Changed

- Changed name of functional "calc_dacs.m" to solve_projection.m

### [0.1.4] - 2025-10-12

- Added functional "register.m" to calculate transforms
- Added "example_transform.m" using register and inverse fitting for Arkady
- Added 16429 projector data (long throw) scans

### [0.1.3] - 2025-09-11

### Added

- Added initializations for calc_dacs and ray_explicit_hom functions to be compatible with MEX compilation

### [0.1.2] - 2025-09-11

### Added

- Functional interface for `AvProjector` class, allowing for a more decoupled usage of projection calculations.
- Comparison script to ensure functional and OOP implementations are equivalent.

### [0.1.1] - 2025-07-14

### Changed

- Resolved [#2](https://github.com/metrized-inc/av_projector_matlab/issues/2) proj.calc_dacs() now returns [dacs, flag], where flag is a structure

## [0.1.0] - 2025-03-12

### Added

- This changelog and a basic repo
- Added H,V angle estimation based on simplified galvo model from Arkady
- Added error handling for projector.calc_dacs input checking and convergence checking (resolves [#1](https://github.com/metrized-inc/av_projector_matlab/issues/1))

[Unreleased]: https://github.com/metrized-inc/av_projector_matlab/compare/v0.1.3...HEAD
[0.1.3]: https://github.com/metrized-inc/av_projector_matlab/compare/v0.1.2...v0.1.3
[0.1.2]: https://github.com/metrized-inc/av_projector_matlab/releases/tag/v0.1.2
[0.1.1]: https://github.com/metrized-inc/av_projector_matlab/releases/tag/v0.1.1
[0.1.0]: https://github.com/metrized-inc/av_projector_matlab/releases/tag/v0.1.0
