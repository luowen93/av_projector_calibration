# MEX Recompilation Required

## Action

1. Keep the current `calc_rays.m` (with mirror-galvo coupling)
2. Recompile `functional_solve_projection_mex` from the current MATLAB source
3. Replace the old `.mexw64` binary

## Why

The MEX binary has a copy of `calc_rays` baked in at compile time. The current `calc_rays.m` adds mirror-galvo axis coupling — it tilts the X mirror rest normal to match the actual galvo axis orientation, which is physically correct. The old MEX was compiled without this.

If the MEX is not recompiled, `solve_projection` returns different DACs depending on whether you call the MATLAB version or the MEX. Any pipeline that mixes both (e.g., `calibrate_joint` uses MATLAB, `registration_check` uses MEX) will get inconsistent results because the forward model doesn't match between calibration and validation.

## Quick Check

```matlab
[dacs_matlab, ~] = functional.solve_projection(params_vec, points, 3, false);
[dacs_mex, ~]    = functional_solve_projection_mex(params_vec, points, 3, false);
fprintf('Max DAC difference: %.6f\n', max(abs(dacs_matlab - dacs_mex), [], 'all'));
% Should be 0. If not, the MEX needs recompiling.
```
