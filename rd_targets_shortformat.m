function Out_struct = rd_targets_shortformat(targets_name)
%  rd_targets_shortformat.m - reads a short format targets file and parses it into an array

%   Input: targets_name - a flie name of the targets data.

%           data format - Label, X, Y, Z, angleH, angleV.
%                         angleH and angleV are the doubles that could
%                         be dacs or optical radians

%   Output:  Out_struct - a structure containing OKflag, an output array
%                         (n x 5) tar_arr, and a cell array (n x 1) 
%                         label_string containing targets labels strings.
%                         tar_arr format:
%                         X, Y, Z, angleH, angleV).
%                         X, Y, Z - nominal targets coordinates in the tool
%                         frame (inches).
%                         angleH, angleV - Emulated beam steering angles in dacs or 
%                         optical radians.

%       

%***********************************************************************

% Author:   A. Savikovsky,  Dec-12-2025
% Revised:

%************************************************************************

% Open the targets file:

fid = fopen(targets_name,'rt');

if ~(fid < 0)
    
   elements_cellarray = textscan(fid, '%s %s %s %s %s %s');

     
   % It creates 1 x 6 cell array. Each cell contains n x 1 column 
   % of elements, each one is a particular string field of the initial file.
   % % Access to a k-field in the i-line(target number i): 
   % elements_cellarray{k}(i) if it is a number
   % and elements_cellarray{k}{i} if it is a string
                                                                        
   % close file
   fclose(fid);
else
   Out_struct.OKflag = 0; % error
   Out_struct.error_str = ['Failed to open the file: ' targets_name ];
   % fprintf('\n');
   % fprintf('FILE ERROR: %s\n\n', Out_struct.error_str);
   Out_struct.erhandle = msgbox(Out_struct.error_str, 'File Error', 'error', 'modal');
   return 
end % if file open was successful

% Extracting variables:

numtargets = size(elements_cellarray{1},1);

% pre-allocation:

tar_arr = zeros(numtargets, 5);

for i = 1 :  numtargets

    tar_arr(i, 1) = str2double(elements_cellarray{2}{i}); % X
    tar_arr(i, 2) = str2double(elements_cellarray{3}{i}); % Y
    tar_arr(i, 3) = str2double(elements_cellarray{4}{i}); % Z
    tar_arr(i, 4) = str2double(elements_cellarray{5}{i}); % angle H
    tar_arr(i, 5) = str2double(elements_cellarray{6}{i}); % angle V

    label_string{i} = elements_cellarray{1}{i}; %#ok<AGROW>
   
end

Out_struct.OKflag = 1;

Out_struct.tar_arr =  tar_arr; % (n x 5)

Out_struct.numtargets = numtargets;

Out_struct.label_string = label_string'; % (n x 1) cell array

end % function