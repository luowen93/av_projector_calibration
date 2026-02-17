function t = plot_cells(heading, cell_pitch, axis_1, axis_2, field_limit_arr, arrowsize, units_string)
% plot_discrep_sells - function to plot scaled grid of green cells in preparation
%                      to plot positional discrepancies at targets
%                      over the given field with this grid of green cells.

%                      It uses a fig number that was set at a time of function call
%                  


% ********** Field limits are set by the field_limit_arr:

%                   [x_min, x_max;
%                    y_min, y_max]

%                   cell_pitch - in the same units as the field_limit_arr

%                   two axis name variables axis_1 and axis_2 are passed...
%  
%                   Units - inches or mm according to units_string


% Author:   A. Savikovsky,  Oct-31-2025
% Revised:  

% UNITS:  cell_pitch - inches or mm, field_edge  - inches or mm

%
% Define meshgrids covering square field:

xrange = field_limit_arr(1,1) : cell_pitch : field_limit_arr(1,2);
yrange = field_limit_arr(2,1) : cell_pitch : field_limit_arr(2,2);

[nXX,nYY]=meshgrid(xrange, yrange); 
%

%@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@


clf;

hold on

% draw cells:

plot(nXX, nYY, 'g--');
plot(nXX',nYY','g--');
t = title(sprintf('%s, %3.3f %s per cell', heading, arrowsize, units_string), 'Interpreter', 'none');
xlabel([axis_1 ' target location, ' units_string]);
ylabel([axis_2 ' target location, ' units_string]);
xlim([field_limit_arr(1,1)-20  field_limit_arr(1,2)+20]);
ylim([field_limit_arr(2,1)-20  field_limit_arr(2,2)+20])
axis square;

end

