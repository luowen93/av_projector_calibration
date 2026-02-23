function Z_grid = loess_2d_fit(x_data, y_data, z_data, x_grid, y_grid, span)
% LOESS_2D_FIT - 2D local quadratic regression on scattered data
%
%   Fits a LOESS (locally weighted quadratic regression) surface to scattered
%   (x, y, z) data and evaluates on a regular grid.
%
%   Inputs:
%     x_data, y_data - N x 1 scatter point coordinates (mech. degrees)
%     z_data         - N x 1 values to fit (mech. degrees)
%     x_grid         - 1 x M row vector (grid x-coordinates)
%     y_grid         - P x 1 column vector (grid y-coordinates)
%     span           - fraction of data points in each neighborhood
%
%   Output:
%     Z_grid         - P x M matrix of fitted values on the grid

ft = fit([x_data(:), y_data(:)], z_data(:), 'loess', 'Span', span);

[Xq, Yq] = meshgrid(x_grid(:), y_grid(:));
Z_grid = ft(Xq(:), Yq(:));
Z_grid = reshape(Z_grid, size(Xq));

end
