% Script to compare OOP and Functional implementations of calc_dacs

fprintf('Comparing OOP vs Functional implementations...\n');

% 1. Setup
points = readmatrix('data/default_params/points.txt');
params = readmatrix('data/default_params/lg2_nominal.txt');
params = params(:,2)';

iterations_to_test = [2,3,4];

for iters = iterations_to_test
    fprintf('Testing with %d iteration(s)...\n', iters);
    
    % 2. OOP Calculation
    dacs_oop = points2dacs_oop(params, points, iters);
    
    % 3. Functional Calculation
    dacs_functional = points2dacs_functional(params, points, iters);
    
    % 4. Comparison
    assert(isequal(dacs_oop, dacs_functional), ...
        sprintf('Mismatch found for %d iteration(s)!', iters));
    
    fprintf('Results for %d iteration(s) are identical.\n', iters);
end

fprintf('\nAll tests passed! The implementations are equivalent.\n');


% Helper function for OOP calculation
function dacs = points2dacs_oop(params, points, max_iters)
proj = av.AvProjector.from_vector(params);
[dacs, flag] = proj.calc_dacs(points, max_iters);
if flag.value ~= 0
    error('OOP calculation failed: %s', flag.desc);
end
dacs = round(dacs);
end

% Helper function for Functional calculation
function dacs = points2dacs_functional(params, points, max_iters)
[dacs, flag] = functional.calc_dacs(params, points, max_iters);
if flag.value ~= 0
    error('Functional calculation failed: %s', flag.desc);
end
dacs = round(dacs);
end
