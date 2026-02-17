% run_all_diagnostics.m
%
% This script runs all diagnostic tests using the functional interface.
% It is designed to be a single entry point for evaluating solver correctness.
%
% Tests Executed:
%   1. test_calibrate_joint.m: Joint vs alternating optimization comparison.
%   2. test_combined_modes.m: Verifies slopegalvo/arkslope/arkdirslope parameter recovery.

clear;
close all;
clc;

fprintf('====================================================\n');
fprintf('Starting Diagnostic Suite\n');
fprintf('====================================================\n\n');

try
    % Run Test 1
    fprintf('--- Running Test 1: Joint vs Alternating Calibration ---\n');
    test_calibrate_joint;
    fprintf('--- Test 1 Complete ---\n\n');

    % Run Test 2
    fprintf('--- Running Test 2: Slope Modes (slopegalvo, arkslope, arkdirslope) ---\n');
    test_combined_modes;
    fprintf('--- Test 2 Complete ---\n\n');

    fprintf('====================================================\n');
    fprintf('All diagnostics finished.\n');
    fprintf('Review console output for results.\n');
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
