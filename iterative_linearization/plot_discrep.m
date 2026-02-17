function plot_discrep(cell_pitch, tar_posdisc_array, guardband, arrowsize, style, linespec)
% plot_discrep9 -   function to plot positional discrepancies at points (targets)
%                   over the given field.
%                   Plot form - distorted grid or quiver.
%                   It is to be used as a continuation of the initial
%                   plotting function plot_cells that plots a green
%                   grid of cells over the given field.

%                   This function uses a fig number that was set at a time
%                   of calling the previous function plot_cells.

%                   tar_posdisc_array  - num_points x 4  array containing X
%                   and Y target locations and their
%                   positional discrepancies (errors) DeltaX and DeltaY
%                   format: (X, Y, DeltaX, DeltaY)


%                   Units - inches or mm according to units_string

%                   It draws a quiver plot or distorted grid plot dependent
%                   on the 'style' flag. 

%     NEW:          This function is capable of plotting grid and
%                   grid-quiver style plots with shifted and broken rows
%                   and columns. It aggregates rows and columns based on
%                   their proximity in the orthogonal direction within the
%                   specified guardband.  Then it plots every row and
%                   column within the plotting cycle as an individual line (not a matrix
%                   plot!).  So, the lines could be broken or could be
%                   shifted as in the case of a new modified (high density)
%                   calibration wall. 

%                   Example for the 80 x 80 inches field:   cell_pich = 6
%                                                           guardband = 1.5


%                   Style = 0:  Grid Plot
%                   Style = 1:  Quiver Plot
%                   Style = 2:  Grid+Quiver, Colors pre-defined 


% Author:   A. Savikovsky,  Oct-20-2021
% Revised:  

% UNITS:  cell_pitch - inches or mm,  arrowsize - inches or mm,
%         guardband - inches or mm.

%#########################################################################

% 1) Set scale of arrow to cell
% plot scale: arrowsize in inches fills 1 cell on plot

arrow_size = arrowsize;

qscale=arrow_size/cell_pitch;

%########################################################################

% Copy the input array for further processing:

workArray = tar_posdisc_array;

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% 2) Construct a cell array of X-rows for plotting

workArrayX = workArray;  % an initial residual array to extract rows

%#########################################################################

lastRowXarrayFlag = 0;
rowCount = 0;

while lastRowXarrayFlag == 0 % extracting new rows as top rows from residual arrays 

  topRowArray = [];
  % Find an input element with max Y in the residual array workArrayY:
  
  LX = size(workArrayX,1);
  yMax = max(workArrayX(:, 2));
  
  k = 0;
  % sorting for a top row:
  for i = 1  : LX
      if abs(yMax - workArrayX(i,2)) <= 2*guardband
          k = k +1;
          topRowArray(k, 1:4) = workArrayX(i,1:4); %#ok<AGROW> % top row array with all y-coordinates close to yMax
      end
  end
  rowCount = rowCount + 1;
  new_workArrayX = setdiff(workArrayX, topRowArray, 'rows'); % eliminating the top row just found
  if isempty(new_workArrayX)
      lastRowXarrayFlag = 1;
  end
  
  % sort the topRowArray by X ascending:
  rowArray = sortrows(topRowArray,1);  
  
  % put in a cell array:
  
  rowCell(rowCount) = {rowArray}; %#ok<AGROW>
  
  % renew workArrayX as residual array:
  workArrayX = new_workArrayX;
  
end

%$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

% 3) Construct a cell array of Y-columns for plotting

workArrayY = workArray;  % an initial residual array to extract columns

%#########################################################################

lastColumnYarrayFlag = 0;
columnCount = 0;

while lastColumnYarrayFlag == 0 % extracting new columns as left columns from residual arrays 

  leftColumnArray = [];
  % Find an input element with max Y in the residual array workArrayY:
  
  LY = size(workArrayY,1);
  xMin = min(workArrayY(:, 1));
  
  k = 0;
  % sorting for a top row:
  for i = 1  : LY
      if abs(xMin - workArrayY(i,1)) <= 2*guardband
          k = k +1;
          leftColumnArray(k, 1:4) = workArrayY(i,1:4); %#ok<AGROW> % left column array with all x-coordinates close to xMin
      end
  end
  columnCount = columnCount + 1;
  new_workArrayY = setdiff(workArrayY, leftColumnArray, 'rows'); % eliminating the top row just found
  if isempty(new_workArrayY)
      lastColumnYarrayFlag = 1;
  end
  
  % sort the leftColumnArray by Y ascending:
  columnArray = sortrows(leftColumnArray,2);  
  
  % put in a cell array:
  
  columnCell(columnCount) = {columnArray}; %#ok<AGROW>
  
  % renew workArrayY as residual array:
  workArrayY = new_workArrayY;
  
end


%@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

% Continuing to plot discrepancies/errors

% ** Draw the arrow plot **

switch style
    
case 0 % just grid
    
    for ii = 1 : rowCount
        plot(rowCell{ii}(:,1) + rowCell{ii}(:,3)/qscale,  rowCell{ii}(:,2) + rowCell{ii}(:,4)/qscale,linespec);
    end
    
    for jj = 1 : columnCount
        plot(columnCell{jj}(:,1) + columnCell{jj}(:,3)/qscale,  columnCell{jj}(:,2) + columnCell{jj}(:,4)/qscale,linespec);
    end
    

case 1
    
    quiver(tar_posdisc_array(:,1), tar_posdisc_array(:,2), tar_posdisc_array(:,3)/qscale, tar_posdisc_array(:,4)/qscale,0,linespec);


case 2
    
    for ii = 1 : rowCount
        plot(rowCell{ii}(:,1) + rowCell{ii}(:,3)/qscale,  rowCell{ii}(:,2) + rowCell{ii}(:,4)/qscale,linespec);
    end
    
    for jj = 1 : columnCount
        plot(columnCell{jj}(:,1) + columnCell{jj}(:,3)/qscale,  columnCell{jj}(:,2) + columnCell{jj}(:,4)/qscale,linespec);
    end
    
    quiver(tar_posdisc_array(:,1), tar_posdisc_array(:,2), tar_posdisc_array(:,3)/qscale, tar_posdisc_array(:,4)/qscale,0,'b', 'LineWidth', 1);

    
otherwise
    error('Unknown plot style')
end
end

