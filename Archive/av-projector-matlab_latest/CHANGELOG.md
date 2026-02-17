# CHANGELOG

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

### Unreleased

### Added

- Combined solver modes `arkslope` and `arkdirslope` for simultaneous optimization of geometric parameters and galvo slope parameters
  - `arkslope`: optimizes LIR theta/phi/y/z, XGalvo phi, XGalvo k, YGalvo k (7 params)
  - `arkdirslope`: optimizes LIR theta/phi, XGalvo phi, XGalvo k, YGalvo k (5 params)
- `tests/test_combined_modes.m` - synthetic parameter recovery test for combined modes
- K-parameter scaling (1e6) in all slope modes to ensure correct finite-difference Jacobian computation

### Changed

- `run_all_diagnostics.m` now uses only functional interface tests, removed OOP `AvProjector` dependency

### Fixed

- `slopegalvo` mode crash in `calibrate_joint` and `calibrate` caused by unscaled k parameters (~1e-6) receiving finite-difference perturbations 12,500x their magnitude

### [0.1.6] - 2025-12-09

### Added

- `run_calibration_comparison.m` - script to compare joint calibration results across different scan views
- `+functional/calibrate_joint.m` - joint optimization of parameters and R/T transforms simultaneously, solving the compensation artifact problem where R/T absorbs parameter errors in alternating approaches
- `tests/test_calibrate_joint.m` - comparison test between alternating and joint calibration methods
- `+functional/calibrate.m` - functional implementation of projector calibration (ark, arkdir, slopegalvo)
- `+functional/est_optical_angles.m` - optical angle estimation for self-contained functional package
- `est_optical_angles` integrated into `AvProjector` class as static method
- `example_calibrate.m` - calibration workflow example
- Test suite: `test_ark_solver.m`, `test_ark_solver_functional.m`, `test_convergence.m`, `test_perturbation_sensitivity.m`, `test_newton_convergence.m`, `test_roundtrip_error.m`, `test_initial_guess_comparison.m`
- `tests/convergence.html` - convergence analysis report
- `run_all_diagnostics.m` - runs full test suite
- `legacy/` folder with reference Python (`av_projector.py`) and MATLAB code
- `data/13004/` projector scan data
- Documentation: `instructions.md`, `instructions_functional_calibrate.md`, `instructions_solver_test.md`

### Changed

- `+functional/solve_projection.m` now uses `functional.est_optical_angles` (package is self-contained)
- `+av/AvProjector.calc_dacs` uses integrated static method `av.AvProjector.est_optical_angles`
- `tests/test_ark_solver_functional.m` - updated to use joint optimization with 'ark' calibration type, now tests all 5 ark parameters (LIR theta, phi, Y, Z; XGalvo phi) with non-identity coordinate transforms

### Fixed

- #7: Joint R/T and parameter optimization implemented via `calibrate_joint()`. Solves the compensation artifact where alternating optimization allows R/T transforms to absorb parameter errors, trapping the solver in local minima. Joint optimization recovers parameters to machine precision (~1e-12) even with non-identity coordinate transforms.
- #6: Convergence testing verified 3 iterations sufficient for 1 DAC threshold at +/-0.010 rad parameter deviation
- #8, #9: Parameter recovery tests passing for ark calibration method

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
