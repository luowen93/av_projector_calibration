function out_struct = rd_dlm_a(filename)

% rd_dlm - returns m x n array of delimited ASCII data sets 
%                         and the OKflag
% The file it reads - is a text file with colomns delimited by space/tab or comma and with no header.

% _a  - for AG

% Author:   A. Savikovsky,  Aug-27-2024
% Revised:

out_struct.OKflag = 1;

try 
    out_struct.arr = dlmread(filename); %#ok<DLMRD>
   
catch
    out_struct.OKflag = 0;
    out_struct.error_str = lasterr; %#ok<LERR>
    return
end