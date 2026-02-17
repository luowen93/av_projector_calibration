function out_struct = rd_transform(filename)
% rd_transform - returns 4 x 3 array of transform terms fron an AG transform 
%                file (style ".tansform2") and the OKflag.
% The file it reads - is a text file with colomns delimited by comma and with no header.


% Author:   A. Savikovsky,  Oct-29-2024
% Revised:  


fid=fopen(filename,'rt');
if ~(fid<0)
    
   out_struct.array = fscanf(fid,'%f  %f    %f',[3, 4]);
   out_struct.array = out_struct.array';
    % close file
   fclose(fid);
   out_struct.OKflag = 1;
   
else
   out_struct.error_str = ['Failed to find file: ' filename ];
   out_struct.OKflag = 0;

end % if file open was successful
