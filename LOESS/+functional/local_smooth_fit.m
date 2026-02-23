function fit_values = local_smooth_fit(x_data, y_data, x_eval, span, method)
% LOCAL_SMOOTH_FIT - 1D local regression fit evaluated at arbitrary points
%
%   Uses smooth() to build a LOWESS/LOESS model at the data points,
%   collapses duplicate x-values, then interpolates to a fixed 100-point
%   grid over [-15, 15] via pchip, and finally interpolates to x_eval.
%   This two-stage approach is MEX-friendly since smooth() returns a
%   numeric vector (no fit object needed at evaluation time).
%
%   Inputs:
%     x_data  - N x 1 vector of independent variable (e.g. galvo angles)
%     y_data  - N x 1 vector of dependent variable (e.g. residuals)
%     x_eval  - M x 1 vector of evaluation points
%     span    - smoothing span as fraction of data (e.g. 0.1 for 10%)
%     method  - 'linear' (locally weighted linear regression) or
%               'quadratic' (locally weighted quadratic regression)
%
%   Output:
%     fit_values - 1 x M row vector of fitted values at x_eval points

switch lower(method)
    case 'linear'
        smooth_method = 'lowess';
    case 'quadratic'
        smooth_method = 'loess';
    otherwise
        error('local_smooth_fit: method must be ''linear'' or ''quadratic'', got ''%s''', method);
end

% Sort data
[x_sorted, idx] = sort(x_data(:));
y_sorted = y_data(idx);

% Smooth at data points
y_smooth = smooth(x_sorted, y_sorted, span, smooth_method);

% Collapse duplicate x-values (average smoothed values)
[x_unique, ~, ic] = unique(x_sorted);
y_unique = accumarray(ic, y_smooth, [], @mean);

% Build fixed lookup table: 100 points over [-15, 15]
n_table = 100;
x_table = linspace(-15, 15, n_table)';
y_table = interp1(x_unique, y_unique, x_table, 'pchip');

% Interpolate from lookup table to requested evaluation points
fit_values = interp1(x_table, y_table, x_eval(:), 'pchip')';

end