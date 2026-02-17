function Out_struct = rd_targs(targets_name)
%  rd_targ.m - reads a file with the nominal tagets coordinates and parses it into an array

%   Input:    targets_name - a flie name of a targets coordinate data.
%              Its format  (n x 5). Example:
%              $*SENSOR 5  9.5068  7.5124  0.0033

%   Output:   Out_struct - a structure containing OKflag and an output array
%                         targets_arr (n x 3)  X, Y, Z.
%                         X, Y, Z - nominal targets coordinates in the tool
%                         frame (inches).
%       

%***********************************************************************

% Author:   A. Savikovsky,  Nov-13-2025
% Revised:

%************************************************************************

% Open the targets file:

fid = fopen(targets_name,'rt');

if ~(fid < 0)
    
   elements_cellarray = textscan(fid, '%*s %*s %s %s %s');

   % Note: %*s - means skipping this element
   
   % It creates 1 x 3 cell array. Each cell contains n x 1 column 
   % of elements, each one is a particular string field of the initial file.
   % % Access to a k-field in the i-line(target number i): 
   % elements_cellarray{k}(i) if it is a number
   % and elements_cellarray{k}{i} if it is a string
                                                                        
   % close file
   fclose(fid);
else
   Out_struct.OKflag = 0; % error
   Out_struct.error_str = ['Failed to open the file: ' targets_name ];
   fprintf('\n');
   fprintf('FILE ERROR: %s\n\n', Out_struct.error_str);
   msgbox(Out_struct.error_str, 'File Error', 'error', 'modal');
   return 
end % if file open was successful

% Extracting variables:

numtargets = size(elements_cellarray{1},1);

% pre-allocation:

targets_arr = zeros(numtargets, 3);

for i = 1 :  numtargets

    targets_arr(i, 1) = str2double(elements_cellarray{1}{i}); % X
    targets_arr(i, 2) = str2double(elements_cellarray{2}{i}); % Y
    targets_arr(i, 3) = str2double(elements_cellarray{3}{i}); % Z
end

Out_struct.OKflag = 1;

Out_struct.targets_arr =  targets_arr;

Out_struct.numtargets = numtargets;

end