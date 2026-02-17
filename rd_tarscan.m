function Out_struct = rd_tarscan(tarscan_name)
%  rd_tarscan.m - reads a target scan file and parses it into an array

%   Input:    trascan_name - a flie name of a targets' scan result by a 
%                             CalibrationUtility or similar.
%              Its format - the same as the founddacs format (n x 12). Example:
%              RAW_X: 27724  RAW_Y: 31904.5  X: 66.5212  Y: 59.9967  Z: -0.0179 TARGET: TGT_256

%   Output:   Out_struct - a structure containing OKflag,  a raw output array
%                         (n x 6) tar_dacs_arr, and a cell array CC cotaining 
%                         a variant of tar_dacs_arr with targets labels strings.
%                         tar_dacs_arr format:
%                         Target_label_no, X, Y, Z, dacH, dacV).
%                         X, Y, Z - nominal targets coordinates in the tool
%                         frame (inches).
%                         dacH, dacV - Measurement beam steering mech.
%                         angles in dacs (raw).

%       

%***********************************************************************

% Author:   A. Savikovsky,  Nov-6-2025
% Revised:

%************************************************************************

% Open the tarscan file:

fid = fopen(tarscan_name,'rt');

if ~(fid < 0)
    
   elements_cellarray = textscan(fid, '%*s %s %*s %s %*s %s %*s %s %*s %s %*s %s');

   % Note: %*s - means skipping this element
   
   % It creates 1 x 6 cell array. Each cell contains n x 1 column 
   % of elements, each one is a particular string field of the initial file.
   % % Access to a k-field in the i-line(target number i): 
   % elements_cellarray{k}(i) if it is a number
   % and elements_cellarray{k}{i} if it is a string
                                                                        
   % close file
   fclose(fid);
else
   Out_struct.OKflag = 0; % error
   Out_struct.error_str = ['Failed to open the file: ' tarscan_name ];
   % fprintf('\n');
   % fprintf('FILE ERROR: %s\n\n', Out_struct.error_str);
   Out_struct.erhandle = msgbox(Out_struct.error_str, 'File Error', 'error', 'modal');
   return 
end % if file open was successful

% Extracting variables:

numtargets = size(elements_cellarray{1},1);

% pre-allocation:

tar_dacs_arr = zeros(numtargets, 6);

for i = 1 :  numtargets

    tar_dacs_arr(i, 2) = str2double(elements_cellarray{3}{i}); % X
    tar_dacs_arr(i, 3) = str2double(elements_cellarray{4}{i}); % Y
    tar_dacs_arr(i, 4) = str2double(elements_cellarray{5}{i}); % Z
    tar_dacs_arr(i, 5) = str2double(elements_cellarray{1}{i}); % Raw dac H
    tar_dacs_arr(i, 6) = str2double(elements_cellarray{2}{i}); % Raw dac V

    label_string{i} = elements_cellarray{6}{i}; %#ok<AGROW>
    label = erase(label_string{i}, 'TGT_');

    [tar_dacs_arr(i, 1), tf] = str2num(label);
    if tf == 0
        Out_struct.OKflag = 0;  % error
        Out_struct.error_str = 'A target Label is not numerical - not supported by this program. Change the tarsets data set or quit' ;
        Out_struct.erhandle = msgbox(Out_struct.error_str, 'Data', 'error', 'modal');
        return
    end
end

Out_struct.CC{1} = label_string';
Out_struct.CC{2} = elements_cellarray{3}; % X
Out_struct.CC{3} = elements_cellarray{4}; % Y
Out_struct.CC{4} = elements_cellarray{5}; % Z
Out_struct.CC{5} = elements_cellarray{1}; % Raw dac H
Out_struct.CC{6} = elements_cellarray{2}; % Raw dac V

Out_struct.OKflag = 1;

Out_struct.tar_dacs_arr =  tar_dacs_arr;

Out_struct.numtargets = numtargets;

end % function