% run_all_diagnostics.m
%
% This script runs all four diagnostic tests for the asymmetric DAC
% inversion hypothesis. It is designed to be a single entry point for
% evaluating the issue.
%
% Tests Executed:
%   1. test_roundtrip_error.m: Checks for systematic bias at nominal params.
%   2. test_perturbation_sensitivity.m: Checks how error scales with param changes.
%   3. test_newton_convergence.m: Checks if the solver converges in 4 iterations.
%   4. test_initial_guess_comparison.m: Checks sensitivity to initial guess.
%
% Note: Tests 3 and 4 require temporary modifications to the AvProjector class
% as described within the test files themselves. If these modifications are
% not made, those tests will print a warning and use placeholder data.

clear;
close all;
clc;

fprintf('====================================================\n');
fprintf('Starting Asymmetric DAC Inversion Diagnostic Suite\n');
fprintf('====================================================\n\n');

try
    % Run Test 1
    fprintf('--- Running Test 1: Round-Trip Error ---\n');
    test_roundtrip_error;
    fprintf('--- Test 1 Complete ---\n\n');
    
    % Run Test 2
    fprintf('--- Running Test 2: Perturbation Sensitivity ---\n');
    test_perturbation_sensitivity;
    fprintf('--- Test 2 Complete ---\n\n');

    % Run Test 3
    fprintf('--- Running Test 3: Newton Convergence ---\n');
    test_newton_convergence;
    fprintf('--- Test 3 Complete ---\n\n');
    
    % Run Test 4
    fprintf('--- Running Test 4: Initial Guess Comparison ---\n');
    test_initial_guess_comparison;
    fprintf('--- Test 4 Complete ---\n\n');

    fprintf('====================================================\n');
    fprintf('All diagnostics finished.\n');
    fprintf('Review console output and generated figures for results.\n');
    fprintf('====================================================\n');
    
catch ME
    fprintf('\n\n!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!\n');
    fprintf('AN ERROR OCCURRED during the test suite:\n');
    fprintf('Error in function: %s\n', ME.stack(1).name);
    fprintf('Error on line: %d\n', ME.stack(1).line);
    fprintf('Message: %s\n', ME.message);
    fprintf('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!\n\n');
    rethrow(ME);
end
