function fit_values = local_smooth_fit(x_data, y_data, x_eval, span, method)
% LOCAL_SMOOTH_FIT - 1D local regression fit evaluated at arbitrary points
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
%
%   Requires: Curve Fitting Toolbox (for smooth())

switch lower(method)
    case 'linear'
        smooth_method = 'lowess';
    case 'quadratic'
        smooth_method = 'loess';
    otherwise
        error('local_smooth_fit: method must be ''linear'' or ''quadratic'', got ''%s''', method);
end

% smooth() requires sorted data
[x_sorted, idx] = sort(x_data(:));
y_sorted = y_data(idx);

% Smooth at data points using 1D LOWESS/LOESS
y_smooth = smooth(x_sorted, y_sorted, span, smooth_method);

% Average smoothed values at duplicate x locations (e.g. targets sharing
% the same galvo angle), then interpolate to the evaluation grid.
[x_unique, ~, ic] = unique(x_sorted);
y_unique = accumarray(ic, y_smooth, [], @mean);
fit_values = interp1(x_unique, y_unique, x_eval(:), 'pchip')';

end
