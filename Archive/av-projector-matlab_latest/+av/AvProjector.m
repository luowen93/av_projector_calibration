% Projector class

classdef AvProjector
    
    properties
        
        % Intrinsic properties
        % Input laser ray
        inputRay; %[theta,phi,x,y,z]
        
        % Galvonometer linearized curves [k1,b1,theta,phi,x,y,z]
        xGalvo;
        yGalvo;
        %
        % Initial planar positions [theta,phi,x,y,z]
        xMirror;
        yMirror;
        
        t;
        nref;
        
        % Extrinsic properties
        R; % 3 variable expression of unit quaternion(psi,theta,phi) by n data rows
        T;
        
        k_offset;
        
        % Calibration data
        worldPts;
        foundDacs;
        nSets;
        
        % Accuracy
        meanError; % The average dac error as a euclidian distance
        reProjDacs;
        reProjErrors;
        
        f_dac; % Curve fittting objects for xDAC = f_dac(xFound,yFound)
        g_dac; % Curve fitting objects for yDAC = g_dac(xFound,yFound
        
        x_cubic;
        y_cubic;
        
    end
    
    methods(Static)
        function proj = from_vector(params_vec)
            proj = av.AvProjector(); % Create a new instance with defaults
            
            % Retrieve values for each set of keys
            proj.inputRay = params_vec(1:5);
            proj.xGalvo = params_vec([26,6:10]);
            proj.yGalvo = params_vec([27,11:15]);
            proj.xMirror = params_vec(16:20);
            proj.yMirror = params_vec(21:25);
            proj.x_cubic = params_vec(36:38);
            proj.y_cubic = params_vec(39:41);
        end
        
        function paramDict = parse_params(params_fp)
            % Parse parameters from a file in MATLAB equivalent to the provided Python function
            
            if ~isempty(params_fp)
                % Define the list of parameter names
                params = [
                    "LaserInputRayThetaRadians", ...
                    "LaserInputRayPhiRadians", ...
                    "LaserInputRayXMM", ...
                    "LaserInputRayYMM", ...
                    "LaserInputRayZMM", ...
                    "XGalvoAxisThetaRadians", ...
                    "XGalvoAxisPhiRadians", ...
                    "XGalvoAxisPointX", ...
                    "XGalvoAxisPointY", ...
                    "XGalvoAxisPointZ", ...
                    "YGalvoAxisThetaRadians", ...
                    "YGalvoAxisPhiRadians", ...
                    "YGalvoAxisPointX", ...
                    "YGalvoAxisPointY", ...
                    "YGalvoAxisPointZ", ...
                    "XMirrorNormalThetaRadians", ...
                    "XMirrorNormalPhiRadians", ...
                    "XMirrorNormalPointX", ...
                    "XMirrorNormalPointY", ...
                    "XMirrorNormalPointZ", ...
                    "YMirrorNormalThetaRadians", ...
                    "YMirrorNormalPhiRadians", ...
                    "YMirrorNormalPointX", ...
                    "YMirrorNormalPointY", ...
                    "YMirrorNormalPointZ", ...
                    "XGalvoRadiansPerCount", ...
                    "YGalvoRadiansPerCount", ...
                    "WindowIndexOfRefraction", ...
                    "WindowThicknessInches", ...
                    "WindowFace1NormalPointZInches", ...
                    "WindowNormalThetaRadians", ...
                    "WindowNormalPhiRadians", ...
                    "WindowNormalPointX", ...
                    "WindowNormalPointY", ...
                    "WindowNormalPointZ", ...
                    "XCubicFitP1", ...
                    "XCubicFitP2", ...
                    "XCubicFitP3", ...
                    "YCubicFitP1", ...
                    "YCubicFitP2", ...
                    "YCubicFitP3"
                    ];
                
                % Read the file content
                fileContent = fileread(params_fp);
                
                % Regular expression pattern to match the parameter and its value
                floatPattern = '\s(\S+)';
                
                % Initialize the output dictionary (containers.Map in MATLAB)
                paramDict = containers.Map();
                
                % Iterate over all parameters
                for i = 1:length(params)
                    param = params{i};
                    pattern = strcat(param, floatPattern); % Construct the full regex
                    match = regexp(fileContent, pattern, 'tokens'); % Find matches
                    if ~isempty(match)
                        paramDict(param) = str2double(match{1}{1}); % Extract and store the value
                    else
                        paramDict(param) = NaN; % Default to NaN if not found
                    end
                end
                
            else
                paramDict = []; % Return empty if no file path is provided
            end
        end
        function proj = from_params(params_fp)
            function vals = get_vals(key_list, paramdict)
                % Get a map from keys into the values
                
                n_keys = length(key_list);
                vals = zeros(1,n_keys);
                for i=1:n_keys
                    key = key_list{i};
                    vals(i) = paramdict(key);
                end
                
            end
            % Parse the parameters from the file
            model_params = av.AvProjector.parse_params(params_fp);
            
            % Initialize standard projector and adjust parameters
            proj = av.AvProjector();
            
            % Retrieve values for each set of keys
            proj.inputRay = get_vals([
                "LaserInputRayThetaRadians", ...
                "LaserInputRayPhiRadians", ...
                "LaserInputRayXMM", ...
                "LaserInputRayYMM", ...
                "LaserInputRayZMM"
                ], model_params);
            
            proj.xGalvo = get_vals([
                "XGalvoRadiansPerCount", ...
                "XGalvoAxisThetaRadians", ...
                "XGalvoAxisPhiRadians", ...
                "XGalvoAxisPointX", ...
                "XGalvoAxisPointY", ...
                "XGalvoAxisPointZ"], ...
                model_params);
            
            proj.yGalvo = get_vals([
                "YGalvoRadiansPerCount", ...
                "YGalvoAxisThetaRadians", ...
                "YGalvoAxisPhiRadians", ...
                "YGalvoAxisPointX", ...
                "YGalvoAxisPointY", ...
                "YGalvoAxisPointZ"
                ], model_params);
            
            proj.xMirror = get_vals([
                "XMirrorNormalThetaRadians",  ...
                "XMirrorNormalPhiRadians", ...
                "XMirrorNormalPointX", ...
                "XMirrorNormalPointY", ...
                "XMirrorNormalPointZ"
                ], model_params);
            
            proj.yMirror = get_vals([
                "YMirrorNormalThetaRadians", ...
                "YMirrorNormalPhiRadians", ...
                "YMirrorNormalPointX", ...
                "YMirrorNormalPointY", ...
                "YMirrorNormalPointZ"
                ], model_params);
            
            proj.x_cubic = get_vals([
                "XCubicFitP1", ...
                "XCubicFitP2", ...
                "XCubicFitP3" ...
                ], model_params);
            
            proj.y_cubic = get_vals([
                "YCubicFitP1", ...
                "YCubicFitP2", ...
                "YCubicFitP3"
                ], model_params);
        end

        function [H_vec, V_vec] = est_optical_angles(points_arr, galvo_separation)
            % Estimation of H and V beam steering angles
            %
            % Inputs:
            %   points_arr       - (n x 3) array of X, Y, Z points in the
            %                      projector's coordinate frame.
            %   galvo_separation - galvo separation distance (inches)
            %
            % Outputs:
            %   H_vec - (n x 1) column vector of H angles in optical radians
            %   V_vec - (n x 1) column vector of V angles in optical radians
            %
            % Author: A. Savikovsky, Oct-29-2024

            numpoints = size(points_arr, 1);

            % Preallocation
            H_vec = zeros(numpoints, 1);
            V_vec = zeros(numpoints, 1);

            for i = 1:numpoints
                V_vec(i) = atan(-points_arr(i,2) / points_arr(i,3));
                H_vec(i) = atan(points_arr(i,1) * cos(V_vec(i)) / ...
                    (galvo_separation * cos(V_vec(i)) - points_arr(i,3)));
            end
        end
    end
    
    methods
        
        % Constructor to define a default projector
        function obj = AvProjector()
            % Default initialization
            obj.inputRay = [[0, pi/2], [0, 0, 0]];
            obj.xGalvo = [[-8.0e-06], [0, pi], [1.1938/sqrt(2), -1.1938/sqrt(2), 0]];
            obj.yGalvo = [[-8.0e-06], [0, pi/2], [0, 15.500756, -0.710099]];
            obj.xMirror = [[3/4*pi, pi/2], [0, 0, 0]];
            obj.yMirror = [[3/2*pi, deg2rad(53.5)], [0, 14.5411115, 0]];
            
            % Initialize data containers
            obj.R = {};
            obj.T = {};
            obj.worldPts = {};
            obj.foundDacs = {};
            obj.reProjDacs = {};
            obj.reProjErrors = {};
            obj.nSets = 0;
        end
        
        
        % Gets the world points in ags coordinates (in) and to EI (mm)
        function ei_pts = ags2ei(obj,X)
            X = X*25.4; % Convert to mm
            % Assumes MM conversion done
            q1 = [cos(pi/2),0,-1*sin(pi/2),0]; % Rotation by pi around the -y axis
            q2 = [cos(17/2*pi/180),sin(17/2*pi/180),0,0]; % Rotation by 17 degrees about the x axis
            
            R1 = quat.Rq(q1);
            R2 = quat.Rq(q2);
            
            % Shift due to EI vs AV conventions
            T0  = obj.yMirror(3:end); % Offset in mm probably need to change this value
            ei_pts = X*R1*R2+T0;
            
        end
        
        function av_pts = ei2ags(obj,X)
            
            % Solve the transform between EI and AGS coords (inches)
            Y_ags = [1,0,0; 0,1,0; 0,0,1; 0,0,0];
            Y_ei = obj.ags2ei(Y_ags)/25.4; % This is in inches atgain
            [R_ags,t_ags] = utils.solve_transform(Y_ei,Y_ags);
            
            X = X/25.4; % Convert points to inches for transform
            % Apply transform
            av_pts = (R_ags*X'+t_ags)';
            
        end
        
        function [dacs, flag] = calc_dacs(obj, xi, max_iters)
            % Inputs:
            %   obj   - Projector object
            %   xi    - Target points in external coordinates
            %   iters - Number of iterations for solving
            
            % Outputs:
            %   dacs - Calculated DAC pairs for each target point
            
            % Constants and initialization
            flag = struct("value", 0, "desc", "Successful calculation of DACs."); % Initialize flag with default success status
            
            
            % Check conditions of numbers
            if ~isnumeric(xi) || isempty(xi) || any(isnan(xi(:))) || any(isinf(xi(:)))
                flag.value = 1; % Bad status
                flag.desc = "Input xi must be a numeric matrix with finite values.";
                dacs = [];
                return
            end
            
            if ~isscalar(max_iters) || ~isnumeric(max_iters) || max_iters <= 0 || mod(max_iters, 1) ~= 0
                flag.value = 1;
                flag.desc = "Input iters must be a positive integer.";
                dacs = [];
                return
            end
            
            
            xi = obj.ags2ei(xi); % Convert from AGS in to EI mm
            n = size(xi, 1); % Number of target points
            rad2dac = 1 / (8 * 10^-6); % Conversion factor from radians to dacs
            dacs = zeros(n, 2); % Initialize output array
            
            % Convert target points to AV coordinates (inches) for angle estimation
            x_ags = obj.ei2ags(xi);
            [H, V] = av.AvProjector.est_optical_angles(x_ags, 0.38); % Estimate optical angles (radians)
            
            % Iterate over each target point
            for i = 1:n
                % Initial guess in DAC space
                x = [H(i) / 2 * rad2dac, V(i) / 2 * rad2dac];
                
                % Perform iterative solver (Newton's method)
                for j = 1:max_iters
                    D = zeros(3,2); % Initialize gradient array
                    % Evaluate the equation at current guess
                    f0 = ray_explicit_hom(obj, x, xi(i, :));
                    
                    % Compute derivatives
                    step = 1; % Step size for finite difference
                    g = ray_explicit_hom(obj, x + [step, 0], xi(i, :));
                    h = ray_explicit_hom(obj, x + [0, step], xi(i, :));
                    
                    % Construct derivative matrix
                    D(:, 1) = (g - f0);
                    D(:, 2) = (h - f0);
                    
                    % Solve for adjustment step
                    dx = D \ (-f0);
                    x = x + dx';
                    
                    % Exits
                    if norm(dx) < 1.0
                        break
                    end
                end
                
                % Iterations finished, but convergence could fail to be
                % less than 1.0 dacs
                
                if norm(dx) > 1.0
                    flag.value = 1;
                    flag.desc = "DAC Solver convergence failure";
                    dacs = [];
                    return
                end
                
                % Store the result
                dacs(i, :) = x;
            end
        end
        
        
        % Optimization galvonometer calibration the galvonometer slopes
        % and offsets
        
        function [x_arr,u_arr] = calc_rays(obj,xDAC,yDAC)
            
            n = size(xDAC,1);
            
            
            % Get the data input row vector format
            rawx = xDAC;
            rawy = yDAC;
            
            % Calculate galvo axis definitions from the spherical
            % angles
            ux = utils.unitvec(obj.xGalvo(2),obj.xGalvo(3)); % Pass in spherical coordinate vecotrs
            uy = utils.unitvec(obj.yGalvo(2),obj.yGalvo(3));
            
            % Note that to generate rays we do not need resultant
            % locations
            
            % Get the initial normals
            n1 = utils.unitvec(obj.xMirror(1),obj.xMirror(2));
            n2 = utils.unitvec(obj.yMirror(1),obj.yMirror(2));
            
            x_arr = zeros(n,3);
            u_arr = zeros(n,3);
            
            for i = 1:n
                
                % Get input ray
                u = utils.unitvec(obj.inputRay(1),obj.inputRay(2));
                p = obj.inputRay(3:5);
                
                % Conversion using the internal constants
                if( isempty(obj.x_cubic) || isempty(obj.y_cubic) )
                    xTheta = rawx(i)*obj.xGalvo(1);
                    yTheta = rawy(i)*obj.yGalvo(1);
                else
                    % Convert from normal dacs -> model dacs
                    
                    % Normalize
                    xnorm = rawx(i)/2^15;
                    ynorm = rawy(i)/2^15;
                    
                    xTheta = obj.x_cubic(1)*xnorm + obj.x_cubic(2)*xnorm^2 + obj.x_cubic(3)*xnorm^3;
                    yTheta = obj.y_cubic(1)*ynorm + obj.y_cubic(2)*ynorm^2 + obj.y_cubic(3)*ynorm^3;
                    
                    % Convert back to dac
                    xTheta = xTheta*2^15;
                    yTheta = yTheta*2^15;
                    
                    % Scale to radians
                    xTheta = xTheta*obj.xGalvo(1);
                    yTheta = yTheta*obj.yGalvo(1);
                    
                    
                end
                
                % Generates new mirror planes based on the rotation
                % calculation
                
                % Generate all rotation-translation matrices (LHT)
                % Rotation matrix for x*R form to get 1x3 vectors out
                RTx = [quat.Rq(quat.q_gen(xTheta,ux)); obj.xGalvo(4:6)]; % Rotation applied to the X mirror
                RTy = [quat.Rq(quat.q_gen(yTheta,uy)); obj.yGalvo(4:6)]; % Rotation applied to the Y mirror
                
                n1_r = [n1, 0]*RTx;
                n2_r = [n2, 0]*RTy;
                
                % Rotate the point on the mirror
                pX_r = [obj.xMirror(3:5)-obj.xGalvo(4:6),1]*RTx;
                pY_r = [obj.yMirror(3:5)-obj.yGalvo(4:6),1]*RTy;
                
                % Intersection and reflection calculations
                
                x1 = utils.intersect_lineplane(p,u,n1_r,pX_r); % First intersection
                u1 = utils.reflect_vector(u,n1_r); % First reflected vector
                
                x2 = utils.intersect_lineplane(x1,u1,n2_r,pY_r); % Second intersection
                u2 = utils.reflect_vector(u1,n2_r); % Second reflected vector
                
                x_arr(i,:) = x2;
                u_arr(i,:) = u2;
                
            end
            
        end
        
        function f = ray_explicit_hom(obj,xd,xi)
            xDAC = xd(1);
            yDAC = xd(2);
            
            [x,u] = calc_rays(obj,xDAC,yDAC);
            
            lambda = norm(xi-x); %
            % Theoretically shoudl be zero
            f(1,1) = (xi(1)-x(1))-lambda*u(1);
            f(2,1) = (xi(2)-x(2))-lambda*u(2);
            f(3,1) = (xi(3)-x(3))-lambda*u(3);
        end
        
        
        function generate_paramfile(obj,txtfile)
            % Generate the input ray in AGS convention
            rayIn = obj.inputRay; % Converts into a 6 vecotor from 5 vector
            pxGalvo = [obj.xGalvo(2:3) obj.xGalvo(4:6)];
            pyGalvo = [obj.yGalvo(2:3) obj.yGalvo(4:6)];
            mirrorX = obj.xMirror;
            mirrorY = obj.yMirror;
            
            % Label variable names by AV convention
            namecol = {'LaserInputRayThetaRadians', ...
                'LaserInputRayPhiRadians', ...
                'LaserInputRayXMM', ...
                'LaserInputRayYMM', ...
                'LaserInputRayZMM', ...
                'XGalvoAxisThetaRadians', ...
                'XGalvoAxisPhiRadians', ...
                'XGalvoAxisPointX', ...
                'XGalvoAxisPointY', ...
                'XGalvoAxisPointZ', ...
                'YGalvoAxisThetaRadians', ...
                'YGalvoAxisPhiRadians', ...
                'YGalvoAxisPointX', ...
                'YGalvoAxisPointY', ...
                'YGalvoAxisPointZ', ...
                'XMirrorNormalThetaRadians', ...
                'XMirrorNormalPhiRadians', ...
                'XMirrorNormalPointX', ...
                'XMirrorNormalPointY', ...
                'XMirrorNormalPointZ', ...
                'YMirrorNormalThetaRadians', ...
                'YMirrorNormalPhiRadians', ...
                'YMirrorNormalPointX', ...
                'YMirrorNormalPointY', ...
                'YMirrorNormalPointZ', ...
                'XGalvoRadiansPerCount', ...
                'YGalvoRadiansPerCount', ...
                'Koffset', ...
                'WindowIndexOfRefraction', ...
                'WindowThicknessInches', ...
                'WindowFace1NormalPointZInches', ...
                'WindowNormalThetaRadians', ...
                'WindowNormalPhiRadians', ...
                'WindowNormalPointX', ...
                'WindowNormalPointY', ...
                'WindowNormalPointZ'}';
            
            n = size(namecol,1);
            
            % Keep many decimal places
            formatSpec = '%s %.12f\n';
            
            f = [rayIn, pxGalvo,pyGalvo, mirrorX, mirrorY, obj.xGalvo(1), obj.yGalvo(1), obj.k_offset, zeros(1,8)]';
            
            % Write the text file
            fid = fopen( txtfile, 'wt');
            
            for ii=1:n
                fprintf(fid,formatSpec,namecol{ii,1}, f(ii));
            end
            
            fclose(fid);
            
        end
        
        function obj = add_data(obj, M, r, t, Units)
            % Assumes a 5-tuple in column format [xDAC,yDAC,x,y,z]
            if(strcmp(Units,'in'))
                tempPts = M(:,3:5); % No conversion
            elseif (strcmp(Units,'mm'))
                tempPts = M(:,3:5)/25.4; % Convert to inches
            end
            
            obj.nSets = obj.nSets + 1; % Add one number to the set counter
            % Reprojection data logs
            obj.meanError = [obj.meanError; 0]; % Concatenate a zero
            obj.reProjDacs{obj.nSets} = {};
            obj.reProjErrors{obj.nSets} = {};
            
            % Registration results
            obj.R{obj.nSets} = r;
            obj.T{obj.nSets} = t;
            obj.worldPts{obj.nSets} = tempPts;
            
            obj.foundDacs{obj.nSets} = M(:,1:2);
            
        end
        
        function obj = remove_data(obj)
            
            obj.worldPts = {};
            obj.foundDacs = {};
            obj.nSets = 0;
            
            % Accuracy
            obj.meanError = []; % The average dac error as a euclidian distance
            obj.reProjDacs = {};
            obj.reProjErrors = {};
            
            obj.R = {};
            obj.T = {};
            
        end
        
        function ei_pts = world2ei(obj,setIndex)
            % Assumed world points in inches, converted to EI
            % coordinates mm
            in2mm = 25.4;
            xi = obj.worldPts{setIndex};
            xi = (obj.R{setIndex}*xi' + obj.T{setIndex})'; % AGS frame
            xi = in2mm*xi; % Convert to mm ASG frame
            ei_pts = obj.ags2ei(xi); % Convert to EI coordiantes
            
        end
        
        % Uses the imported data and current parametes to reproject
        % points onto DAC space
        function obj = model_reproject(obj,setIndex,cbool)
            
            % Assuming that the world points are in EI space
            if(cbool == 1)
                [ modelDacs, errors] = dac_diff(obj,setIndex,1);
            else
                [ modelDacs, errors] = dac_diff(obj,setIndex,0);
            end
            % Based on current variables reproject onto DAC space
            
            obj.meanError(setIndex) = norm(utils.rms(errors));
            obj.reProjDacs{setIndex} = modelDacs;
            obj.reProjErrors{setIndex} = errors;
            
        end
        
        % Calculate the dacs reprojected from the model
        function [dacs, edacs] = dac_diff(obj,setIndex,fitBool)
            xi_ags = cell2mat(obj.worldPts(setIndex));
            xi_ags = (obj.R{setIndex} * xi_ags' + obj.T{setIndex})';  % Apply R,T
            
            dacData = cell2mat(obj.foundDacs(setIndex));
            
            % Use calc_dacs instead of newtonRaySolver
            [dacs, flag] = obj.calc_dacs(xi_ags, 4);  % xi_ags is in inches
            
            if flag.value ~= 0
                warning('calc_dacs failed: %s', flag.desc);
            end
            
            edacs = dacData - dacs;
            
        end
        
        function obj = calibrate(obj,calType)
            %             options = optimoptions('lsqcurvefit','Algorithm','levenberg-marquardt','MaxFunctionEvaluations',100000, 'FunctionTolerance', 1e-8,'StepTolerance',1e-8,'MaxIterations',2000);
            options = optimoptions('lsqcurvefit', ...
                'Algorithm', 'levenberg-marquardt', ...
                'MaxFunctionEvaluations', 100000, ...
                'FunctionTolerance', 1e-14, ...
                'StepTolerance', 1e-14, ...
                'OptimalityTolerance', 1e-10, ...
                'FiniteDifferenceStepSize', 1e-4, ...       % Larger step for gradients
                'FiniteDifferenceType', 'central', ...      % More accurate gradient
                'MaxIterations', 2000) ;
            % Concatenate all data points
            n = obj.nSets;
            
            for i=1:n
                if (i == 1)
                    dacData = cell2mat(obj.foundDacs(i));
                    ptData = cell2mat(obj.worldPts(i));
                else
                    dacData = [dacData; cell2mat(obj.foundDacs(i))];
                    ptData = [ptData; cell2mat(obj.worldPts(i))];
                end
            end
            
            
            if( strcmpi(calType,'rotation'))
                % Need to do some stuff to accomodate multiple sets
                
                for i=1:n
                    x0 = quat.rotation_to_q(obj.R{i});
                    [x,~,~,~,~] = lsqcurvefit(@(x,xdata)dacSolveExt(x,xdata,obj,calType,i),x0,ptData,dacData,[],[],options);
                    obj.R{i} = quat.Rq(x/norm(x)); % Convert quaternion back to rotation
                end
                
            elseif( strcmpi(calType,'translation'))
                
                % Solve translation on each set
                for i=1:n
                    x0 = obj.T{i};
                    [x,~,~,~,~] = lsqcurvefit(@(x,xdata)dacSolveExt(x,xdata,obj,calType,i),x0,ptData,dacData,[],[],options);
                    obj.T{i} = x;
                end
                
            elseif( strcmpi(calType,'rotation-translation'))
                
                % Solve translation on each set
                for i=1:n
                    x0 = [obj.T{i}; quat.rotation_to_q(obj.R{i})'];
                    [x,~,~,~,~] = lsqcurvefit(@(x,xdata)dacSolveExt(x,xdata,obj,calType,i),x0,ptData,dacData,[],[],options);
                    obj.T{i} = x(1:3);
                    obj.R{i} = quat.Rq(x(4:end)/norm(x(4:end)));
                end
            elseif( strcmpi(calType,'galvoDirection') )
                x0 = [obj.xGalvo(2:3), obj.yGalvo(2:3)];
                [x,~,~,~,~] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                obj.xGalvo(2:3) = x(1:2);
                obj.yGalvo(2:3) = x(3:4);
            elseif( strcmpi(calType,'mirrorDirection'))
                x0 = [obj.xMirror(1:2), obj.yMirror(1:2)];
                [x,~,~,~,~] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                obj.xMirror(1:2) = x(1:2);
                obj.yMirror(1:2) = x(3:4);
            elseif( strcmpi(calType,'inputDirection'))
                x0 = [obj.inputRay(1:2)];
                [x,~,~,~,~] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                obj.inputRay(1:2) = x;
            elseif( strcmpi(calType,'slopeGalvo'))
                x0 = [obj.xGalvo(1), obj.yGalvo(1)];
                [x,~,~,~,~] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                obj.xGalvo(1) = x(1);
                obj.yGalvo(1) = x(2);
            elseif( strcmpi(calType,'ark'))
                x0 = [obj.inputRay(1:2), obj.inputRay(4:5), obj.yGalvo(2)];
                [x,~,~,~,~] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                obj.inputRay(1:2) = x(1:2);
                obj.inputRay(4:5) = x(3:4);
                obj.yGalvo(2) = x(5);
            elseif( strcmpi(calType,'arkdir'))
                x0 = [obj.inputRay(1:2), obj.yGalvo(2)];
                [x,~,~,~,~] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                obj.inputRay(1:2) = x(1:2);
                obj.yGalvo(2) = x(3);
                %
            end
            
            for i=1:obj.nSets
                obj = model_reproject(obj,i,~isempty(obj.f_dac)); % Reproject the points after optimization procedure
            end
            
        end
    end
end

function [x,f0] = newtonRaySolver(proj, DACS, Xi, iter)

xD = DACS(1);
yD = DACS(2);

x = [xD yD]; % Store the x value somewhere

% The derivative is taken with respect to a 1 dac count step
step = 1;

for i=1:iter
    
    % Equation evaluation at X0
    f0 = proj.ray_explicit_hom(x, Xi);
    
    % Vector change due to step dac change
    g = proj.ray_explicit_hom(x + [step, 0], Xi);
    h = proj.ray_explicit_hom(x + [0, step], Xi);
    
    % Create derivative matrix
    D = zeros(3,2);
    D(:,1) = (g-f0);
    D(:,2) = (h-f0);
    
    % Solve the overdetermined system using backslash operator, which is
    % equivalent to the normal equation for full-rank D
    dx = D \ (-f0);
    
    x = x + dx'; % Adjust the x value
    
end

end
% Local Functions for Calibration

function DACS = dacSolveExt(x,xdata,obj,calType,setIndex)

if(strcmpi(calType,'rotation'))
    % Pass in a vector of 4 numbers, change to unit
    x = x/norm(x);
    obj.R{setIndex} = quat.Rq(x); % Create a rotation from the quaternion
elseif(strcmpi(calType,'translation'))
    obj.T{setIndex} = x;
elseif(strcmpi(calType,'rotation-translation'))
    
    obj.T{setIndex} = x(1:3);
    
    q = x(4:end);
    q = q/norm(q);
    obj.R{setIndex} = quat.Rq(q);
end

% Loop to solve on the set

% Create the DACS variable with all of the data from each
% set

for i=1:obj.nSets
    if(i == 1)
        DACS = obj.dac_diff(i,0);
    else
        DACS = [DACS; obj.dac_diff(i,0)];
    end
end

end

function DACS = dacSolve(x,xdata,obj,calType)

if(strcmpi(calType,'galvoDirection'))
    obj.xGalvo(2:3) = x(1:2);
    obj.yGalvo(2:3) = x(3:4);
elseif(strcmpi(calType,'mirrorDirection'))
    obj.xMirror(1:2) = x(1:2);
    obj.yMirror(1:2) = x(3:4);
elseif(strcmpi(calType,'inputDirection'))
    obj.inputRay(1:2) = x;
elseif(strcmpi(calType,'slopeGalvo'))
    obj.xGalvo(1) = x(1);
    obj.yGalvo(1) = x(2);
elseif(strcmpi(calType,'ark'))
    obj.inputRay(1:2) = x(1:2);
    obj.inputRay(4:5) = x(3:4);
    obj.yGalvo(2) = x(5);
elseif( strcmpi(calType,'arkdir'))
    obj.inputRay(1:2) = x(1:2);
    obj.yGalvo(2) = x(3);
end

%     scaleFactor = 2^15;
for i=1:obj.nSets
    if(i == 1)
        DACS = obj.dac_diff(i,0);
    else
        DACS = [DACS; obj.dac_diff(i,0)];
    end
end
end