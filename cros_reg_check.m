function return_struct = cros_reg_check(case_name, noise_flag, extrinsic_type)
% cros_reg_check - Projection Simulation Cross Check, projector is in the exchanged frame

% cros_reg_check.m  -      1) It runs proj_emulator 
%                          2) It runs registration_check


% Author:   A. Savikovsky,  Dec-18-2025
% Revised:

close all

% Run Projector  Emulator: 

sim_struct = proj_emulator(case_name, noise_flag, extrinsic_type);

if sim_struct.OKflag == 0
     return_struct.OKflag = 0;  % fatal error
     return_struct.error = 'proj_emulator failed. ';
     fprintf('\n');
     fprintf('PROGRAM ERROR: %s\n\n', return_struct.error);
     errorstr = 'proj_emulator failed.    Program will exit now.';
     return_struct.erhandle = msgbox(errorstr, 'Error', 'error', 'modal');
     return 
end

% Run  registration_check:

reg_check_struct = registration_check(case_name);

if reg_check_struct.OKflag == 0
     return_struct.OKflag = 0;  % fatal error
     return_struct.error = 'registration_check failed. ';
     fprintf('\n');
     fprintf('PROGRAM ERROR: %s\n\n', return_struct.error);
     errorstr = 'registration_check.    Program will exit now.';
     return_struct.erhandle = msgbox(errorstr, 'Error', 'error', 'modal');
     return 
end

return_struct.OKflag = 1; % return with no errors
