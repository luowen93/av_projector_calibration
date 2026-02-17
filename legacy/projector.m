% Projector class

classdef projector
    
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
        
        methods
             
            % Constructor to define the projector
            function obj = projector()      
                    % Input ray [ [theta,phi], [x,y,z] ] format
                    obj.inputRay = [ [0,pi/2], [0,0,0] ];
                    
                    % [ [k,b], [theta,phi], [x,y,z] ] format
                    obj.xGalvo = [ [-8.0e-06], [0, pi], [ 1.1938/sqrt(2), -1.1938/sqrt(2), 0] ];
                    obj.yGalvo = [ [-8.0e-06], [0,pi/2], [0, 15.500756, -0.710099] ];
                    
                    obj.xMirror = [ [3/4*pi, pi/2], [0,0,0] ];
                    obj.yMirror = [ [3/2*pi, deg2rad(53.5)], [0,14.5411115,0] ];
                    
                    obj.t = 2.54; % Glass thickness in mm
                    obj.nref = 1.5;
                    
                    obj.R{1} = eye(3);
                    obj.T{1} = zeros(1,3);                    

                    obj.nSets = 0;
            end
            
            function ei_pts = world2ei(obj,setIndex)
                % Assumed world points in inches, converted to EI
                % coordinates mm               
                in2mm = 25.4;
                xi = obj.worldPts{setIndex};  
                xi = (obj.R{setIndex}*xi'+obj.T{setIndex})'; % AGS frame
                xi = in2mm*xi; % Convert to mm ASG frame
                ei_pts = obj.ags2ei(xi); % Convert to EI coordiantes               
                
            end
   
            % Gets the world points in ags coordinates (mm) and
            % converts to EI units (mm)
            function ei_pts = ags2ei(obj,X)
            
                % Assumes MM conversion done
                q1 = [cos(pi/2),0,-1*sin(pi/2),0]; % Rotation by pi around the -y axis
                q2 = [cos(17/2*pi/180),sin(17/2*pi/180),0,0]; % Rotation by 17 degrees about the x axis

                % Shift due to EI vs AV conventions
                T0  = obj.yMirror(3:end)'; % Offset in mm probably need to change this value

                n = length(X);
                ei_pts = zeros(n,3);

                for i = 1:size(X,1)

                    % Get the data
                    t_vec = X(i,:);

                    % Apply R(q1)
                    t_vec = q_rotvec(q1,t_vec);

                    % Apply R(q2)
                    t_vec = q_rotvec(q2,t_vec);

                    % Apply translation
                    t_vec = t_vec + T0';

                    ei_pts(i,:) = t_vec; % Get the result in the world coordaintes
                end
            
            end
           
            function av_pts = ei2ags(obj,X)
                
                Y_ags = [1,0,0; 0,1,0; 0,0,1; 0,0,0];
                Y_ei = obj.ags2ei(Y_ags);
                
                [R,t] = tfSolve(Y_ei,Y_ags);
                
                % Apply to the original points
                av_pts = (R*X'+t)';               
               
            end
            
            
            % imports a set of data assuming that the conversion to the
            % current coordinate system is the same
            % Assumes
            function obj = add_data(obj,M,r,t,Units)
                % Assumes a 5-tuple in column format [xDAC,yDAC,x,y,z]
                if(Units == 'in')
                    tempPts = M(:,3:5); % No conversion
                elseif (Units == 'mm')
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
                
                obj.worldPts = [];
                obj.foundDacs = [];
                obj.nSets = 0;

                % Accuracy
                obj.meanError = []; % The average dac error as a euclidian distance
                obj.reProjDacs = [];
                obj.reProjErrors = []; 
                
                obj.R = [];
                obj.T = [];
            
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
                 
                obj.meanError(setIndex) = norm(rms(errors));
                obj.reProjDacs{setIndex} = modelDacs;
                obj.reProjErrors{setIndex} = errors;
 
            end             
            
            
            function [fx, fy] = error_fit(obj,setIndex,dataobj,cbool)
                
                % Set index will be input later
     
                % Needs the set index, change later
%                 [dacs, edacs] = dac_diff(obj,setIndex,dataobj);

                % Calculate the different between the linear curve fit and
                % the theoretical rotations
                
                [tproj, ex] = galvo_est(obj,setIndex,dataobj,'X');
                [tproj, ey] = galvo_est(obj,setIndex,dataobj,'Y');
                
                close
                
                % Acutal dac angles
                xdac = dataobj.pData{setIndex}(:,1);
                ydac = dataobj.pData{setIndex}(:,2);

                % Prepare surface data for the xDAC correction
                [xData, yData] = prepareCurveData( xdac, ex );

                ft = fittype( 'smoothingspline' );
                opts = fitoptions( 'Method', 'SmoothingSpline' );
                opts.Normalize = 'on';
                opts.SmoothingParam = 0.995370888830012;

                % Get the new fit object
                fx = fit( xData, yData, ft, opts );
                
                % Create the equation g_dac
                [xData, yData] = prepareCurveData( ydac, ey );
                
                fy = fit( xData, yData, ft, opts );
                
                % Plot theta differences
                subplot(2,2,1)
                % Plots curve fit errors versus the dac
                plot(xdac,ex-fx(xdac),'r.');
                title('Radian curve fit error');
                xlabel('X DAC');
                ylabel('X error (rad)');
                
                subplot(2,2,2);
                
%                 hist(ex-fx(xdac));
                title('Error histograms');
                xlabel('X errors (rad)');
                
                subplot(2,2,3);
                plot(ydac,ey-fy(ydac),'r.');
                xlabel('Y DAC');
                ylabel('Y error (rad)');
               
                subplot(2,2,4);
                title('Y error histogram (rad)');
                hist(ey-fy(ydac));
                xlabel('Y errors (rad)');
                
                
            end
            
            function f = dac_obj(obj,setIndex,dataobj)
     
                n = length(dataobj.pData{setIndex}); % Length of the current data set
                
                % Importing the data
                raw_dac = dataobj.pData{setIndex}(:,1:2);
                xi = dataobj.pData{setIndex}(:,3:5)*25.4;
                
                % Data output arrays
                dac_arr = zeros(n,2);
%                 temp = zeros(n,2);
                
                for i = 1:n
                % Initialize guessing
                lambda = norm(xi(i,:)-obj.T(setIndex,:));
                x0 = [raw_dac(i,1), raw_dac(i,2), lambda];
                options = optimset('Display','on','TolFun',1e-3);
                x = fsolve(@(x)ray_explicit(obj,x,setIndex,xi(i,:),0),x0,options);
               
                dac_arr(i,:) = x(1:2);
                
                end 
                
                f = dac_arr; % Return the calculated dacs for comparison
                    
            end    
            
            % DAC to DAC cubic conversion
            function obj = galvo_fit_cubic(obj, setIndex)
                % Compare found dac and the actual scanned dac and return a
                % cubic fit
                
                % Normalize over 2^15
                
                % Get cubic if reprojection is done already
                if( ~isempty(obj.reProjDacs) )
                    x = obj.reProjDacs{setIndex}(:,1)/2^15;
                    found_dac = obj.foundDacs{setIndex}(:,1)/2^15;                
                    C = [found_dac, found_dac.^2, found_dac.^3];                
                    obj.x_cubic = C\x;

                    y = obj.reProjDacs{setIndex}(:,2)/2^15;
                    found_dac = obj.foundDacs{setIndex}(:,2)/2^15;                
                    C = [found_dac, found_dac.^2, found_dac.^3];                
                    obj.y_cubic = C\y;   
                end
                                  
            end
            
            % Calculate the DAC error
            function [f, ang_errors, ang_arr] = galvo_est(obj,setIndex,XY)
                
                % Importing the data              
                
                dacs = cell2mat(obj.foundDacs(setIndex));                
                xi = obj.world2ei(setIndex);
                
                n = length(dacs);                
                xDAC = dacs(:,1);
                yDAC = dacs(:,2);
                
                % Importing all relevant data sets
                
                % Data output arrays
                ang_arr = zeros(n,2);
                
                for i = 1:n
                % Initialize guessing
                % Zero rotation, rough distance from the wall on x0(3)
                options = optimset('TolX',1e-6,'TolFun',1e-6,'Display','off','Algorithm','levenberg-marquardt');
                x0 = [ xDAC(i)*obj.xGalvo(1),yDAC(i)*obj.yGalvo(1)]; % intial point for iteration
                x = fsolve(@(x)ray_explicit_hom(obj,x,xi(i,:),1),x0,options);
           
                % Convert to radians
                ang_arr(i,:) = [x(1),x(2)];
                
                end 
  
                f = obj;
                
                if(XY == 'X')
               
                % Initial linear curve fit

                fit = robustfit(xDAC,ang_arr(:,1)); % fit(1) is the offset fit(2) is the slope
                fitX = fit(1)+fit(2)*xDAC;
                f.xGalvo(1) = fit(2);
                
                subplot(2,2,1);
                plot(xDAC,ang_arr(:,1),'b.');
                hold on
                plot(xDAC,fitX);
                grid on
                title('X Calibration curve');
               
                % Adjust the parameters of the inital mirror
                ux = unitvec(f.xGalvo(2),f.xGalvo(3)); % Pass in spherical coordinate vecotrs 
                n1 = unitvec(f.xMirror(1),f.xMirror(2));
                xTheta = fit(1); % Y intercept 
                n1_r = q_rotvec(q_gen(xTheta,ux),n1); % Rotate the first mirror normal about the z axis
                pX_r = f.xGalvo(4:6) + q_rotvec(q_gen(xTheta,ux), f.xMirror(3:5)-f.xGalvo(4:6));
                % Convert n1_r to spherical and add coordinates
                f.xMirror = [atan2(n1_r(2),n1_r(1)), acos(n1_r(3)), pX_r];
                
                
                % Add cubic fitting on top
                % Take xy values               
                
                % End mirror adjustment             
%                 f.xGalvo(2) = fit(1);
%                 
                subplot(2,2,2);
                plot(xDAC,ang_arr(:,1)-fitX,'r.');
                hold on
                title('X Fit Error');
                
                ang_errors = ang_arr(:,1)-fitX;
                end
          
                if(XY == 'Y')
                subplot(2,2,3)
                plot(yDAC,ang_arr(:,2),'b.');
                fit = robustfit(yDAC,ang_arr(:,2));
                hold on
                fitY = fit(1)+fit(2)*yDAC;
                plot(yDAC,fitY);
                grid on

                % Remove the intercept
                f.yGalvo(1) = fit(2);

                    
                % Adjust the parameters of the inital mirror
                uy = unitvec(f.yGalvo(2),f.yGalvo(3)); % Pass in spherical coordinate vecotrs 
                n2 = unitvec(f.yMirror(1),f.yMirror(2));
                yTheta = fit(1); % Y intercept
                
                n2_r = q_rotvec(q_gen(yTheta,uy),n2); % Rotate the first mirror normal about the z axis
                pY_r = f.yGalvo(4:6) + q_rotvec(q_gen(yTheta,uy), f.yMirror(3:5)-f.yGalvo(4:6));
                % Convert n1_r to spherical and add coordinates
                f.yMirror = [atan2(n2_r(2),n2_r(1)), acos(n2_r(3)), pY_r];
                
                
                title('Y Calibration curve');
                subplot(2,2,4);
                plot(yDAC,ang_arr(:,2)-fitY,'r.');
                hold on
                title('Y Fit Error');
                
                ang_errors = ang_arr(:,2)-fitY;
                end
                
          
                    
            end
            
            
            % Calculate the dacs reprojected from the model
            function [dacs, edacs] = dac_diff(obj,setIndex,fitBool)                
                
                % Perform coordinate transforms               
                xi = obj.world2ei(setIndex);
                
                dacData = cell2mat(obj.foundDacs(setIndex));
                
                n = length(xi); % Length of concatenated sets
                
                % Data output arrays
                ang_arr = zeros(size(dacData));
                
                for i = 1:n
                % Initialize guessing
                % Zero rotation, rough distance from the wall on x0(3)
%                 options = optimset('TolX',1e-6,'TolFun',1e-6,'Display','off','Algorithm','levenberg-marquardt');   
                x0 = dacData(i,:); %obj.foundDacs(i,:,setIndex);
                
                if(fitBool == 0)
                    x = newtonRaySolver(x0,xi(i,:),obj,setIndex,4);
                elseif(fitBool == 1)
                    x = newtonRaySolverCompensated(x0,xi(i,:),obj,setIndex,3,'LOESS');
                end
                % Convert to DAC
                ang_arr(i,:) = x;
                
                end 
                
                % Calculate the error
                edacs = dacData - ang_arr;
                
                dacs = ang_arr;
                    
            end
            
            function [x,f0] = newtonRaySolver(DACS,Xi,proj,setIndex,iter)
    
                xD = DACS(1);
                yD = DACS(2);

                x = [xD yD]; % Store the x value somewhere
                dx = 0; % Differential increment

                % The derivative is taken with respect to 0.1 dac count step
                step = 1;

                for i=1:iter

                % Equation evaluation at X0
                f0 = ray_explicit_hom(proj,x,Xi,0);

                % Vector change due to step dac change
                g = ray_explicit_hom(proj,x+[step,0],Xi,0);
                h = ray_explicit_hom(proj,x+[0,step],Xi,0);

                % Create derivative matrix
                D(:,1) = (g-f0); %/step;
                D(:,2) = (h-f0); %/step;

                dx = inv(D'*D)*D'*(-f0); % Solve the over determined system

                x = x+dx'; % Adjust the x value

                end

            end
            
            
            function [x,f0] = newtonRaySolverCompensated(DACS,Xi,proj,setIndex,iter,type)
    
                xD = DACS(1);
                yD = DACS(2);

                x = [xD yD]; % Store the x value somewhere

                % The derivative is taken with respect to 0.1 dac count step
                step = 1;

                for i=1:iter
                    % Equation evaluation at X0
                    f0 = ray_explicit_hom(proj,x,Xi,0);

                    % Vector change due to step dac change
                    g = ray_explicit_hom(proj,x+[step,0],Xi,0);
                    h = ray_explicit_hom(proj,x+[0,step],Xi,0);

                    % Create derivative matrix
                    D(:,1) = (g-f0); %/step;
                    D(:,2) = (h-f0); %/step;

                    dx = inv(D'*D)*D'*(-f0); % Solve the over determined system
                    x = x+dx'; % Adjust the x value
                end

                % Compensate with the fitted functions
                if(strcmp(type,'LOESS'))
                    x(1) = x(1) + proj.f_dac(x(1),x(2)); % Apply the fit to model dacs
                    x(2) = x(2) + proj.g_dac(x(1),x(2));
                end

            end
            
            % Calculate intersection of line and plane
            function y = intersect_lineplane(p,v,n,x0)

                s = (dot(x0,n)-dot(p,n))/dot(v,n);
                y = p+s*v;

            end
            
            % Reflect vector across normal n
            function v = reflect_vector(u,n)
                    v = u-2*dot(u,n)*n;
            end
            
            function y = rms(X)
                y = sqrt(sum(X.^2)/size(X,1));
            end


            % Based on two spherical coordinate angles, generates a 1x3 unit vector
          % Based on two spherical coordinate angles, generates a 1x3 unit vector
            function n = unitvec(theta,phi)
                n = [ sin(phi)*cos(theta), sin(phi)*sin(theta), cos(phi) ];
            end
            
            function U = vecs2pixel(u)

                qt = q_gen2([deg2rad(17), 0, pi/2]);
                R = Rq(qt);

                Utemp1 = (R*u')';

                % Project onto plane at z = 1
                Utemp2 = Utemp1./repmat(Utemp1(:,3),[1 3]);
                % 
                U = Utemp2(:,1:2);                
            end
            
            % Perform registration on the dataset
            function obj = register_projector(obj,setIndex)
                DACS = obj.foundDacs{setIndex};
                X = obj.worldPts{setIndex};   % Assumed to be in inches   

                if( isempty(obj.f_dac) || isempty(obj.g_dac))
                    [~, ~, r,t] = tfRefine(DACS,X,obj,0,0.00001);
                else
                    [~, ~, r,t] = tfRefine(DACS,X,obj,1,0.00001);
                end
                
                % Adjust the points -> AV transform
                obj.R{setIndex} = r;
                obj.T{setIndex} = t;                            
            end    

            % Optimization galvonometer calibration the galvonometer slopes
            % and offsets
            
            function [x_arr,u_arr] = modelsim(obj,xDAC,yDAC,radbool)
                
                n = length(xDAC);
          
                
                % Get the data input row vector format
                rawx = xDAC;
                rawy = yDAC;                
                
                % Calculate galvo axis definitions from the spherical
                % angles
                ux = unitvec(obj.xGalvo(2),obj.xGalvo(3)); % Pass in spherical coordinate vecotrs
                uy = unitvec(obj.yGalvo(2),obj.yGalvo(3));
                
                % Note that to generate rays we do not need resultant
                % locations
                                
                % Get the initial normals
                n1 = unitvec(obj.xMirror(1),obj.xMirror(2));
                n2 = unitvec(obj.yMirror(1),obj.yMirror(2));                
                
                for i = 1:n
                    
                % Get input ray
                u = unitvec(obj.inputRay(1),obj.inputRay(2));
                p = obj.inputRay(3:5);
                
                % Conversion using the internal constants
                if(radbool == 0)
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
                elseif (radbool == 1)
                    xTheta = rawx(i);
                    yTheta = rawy(i);
                end
                
                % Generates new mirror planes based on the rotation
                % calculation
                
                % Generate all rotation-translation matrices (LHT)
                % Rotation matrix for x*R form to get 1x3 vectors out
                RTx = [Rq(q_gen(xTheta,ux)); obj.xGalvo(4:6)]; % Rotation applied to the X mirror
                RTy = [Rq(q_gen(yTheta,uy)); obj.yGalvo(4:6)]; % Rotation applied to the Y mirror
                       
                n1_r = [n1, 0]*RTx; 
                n2_r = [n2, 0]*RTy;
                
                % Rotate the point on the mirror
                pX_r = [obj.xMirror(3:5)-obj.xGalvo(4:6),1]*RTx;
                pY_r = [obj.yMirror(3:5)-obj.yGalvo(4:6),1]*RTy;

                % Intersection and reflection calculations
                
                x1 = intersect_lineplane(p,u,n1_r,pX_r); % First intersection
                u1 = reflect_vector(u,n1_r); % First reflected vector
                
                x2 = intersect_lineplane(x1,u1,n2_r,pY_r); % Second intersection
                u2 = reflect_vector(u1,n2_r); % Second reflected vector    

%                 [x2,u2] = refraction_offset(x2,u2,u0,obj.t,obj.nref);

                x_arr(i,:) = x2;
                u_arr(i,:) = u2;
                
                end
               
            end   
            
            function f = ray_explicit_hom(obj,X,xi,radbool)
                xDAC = X(1);
                yDAC = X(2);
                
                [x,u] = modelsim(obj,xDAC,yDAC,radbool);            

                lambda = norm(xi-x); %                 
                % Theoretically shoudl be zero             
                f(1,1) = (xi(1)-x(1))-lambda*u(1);
                f(2,1) = (xi(2)-x(2))-lambda*u(2);
                f(3,1) = (xi(3)-x(3))-lambda*u(3);
            end          
            
            %% Optimization functions
            % Optimization
            
            % Gets the dac values 
            function DACS = dacSolveExt(x,xdata,obj,calType,setIndex)
                
                if(strcmpi(calType,'rotation'))                     
                    % Pass in a vector of 4 numbers, change to unit
                    x = x/norm(x);                    
                    obj.R{setIndex} = Rq(x); % Create a rotation from the quaternion
                elseif(strcmpi(calType,'translation'))
                    obj.T{setIndex} = x;
                elseif(strcmpi(calType,'rotation-translation'))
                   
                    obj.T{setIndex} = x(1:3);
                    
                    q = x(4:end);
                    q = q/norm(q);
                    obj.R{setIndex} = Rq(q);                   
                end
                
                % Loop to solve on the set
                
                % Create the DACS variable with all of the data from each
                % set
                
                for i=1:obj.nSets
                    if(i == 1)
                        DACS = dac_diff(obj,i,0);
                    else
                        DACS = [DACS; dac_diff(obj,i,0)];
                    end
                end
                
            end
            
            function DACS = dacSolveExtFit(x,xdata,obj,calType,setIndex)
                
                if(strcmpi(calType,'quaternionFit')) 
                    x = x/norm(x);                    
                    obj.R{setIndex} = Rq(x); % Create a rotation from the quaternion
                elseif(strcmpi(calType,'translationFit'))
                    obj.T{setIndex} = x;     
                elseif(strcmpi(calType,'rotation-translationFit'))                    
                    obj.T{setIndex} = x(1:3);
                    
                    q = x(4:end);
                    q = q/norm(q);
                    obj.R{setIndex} = Rq(q);                    
                end
                
                % Loop to solve on the set
                
                % Create the DACS variable with all of the data from each
                % set
                
                for i=1:obj.nSets
                    if(i == 1)
                        DACS = dac_diff(obj,i,1);
                    else
                        DACS = [DACS; dac_diff(obj,i,1)];
                    end
                end
                
            end
            
            % Function to return a dac solve on all relevant sets
            function DACS = dacSolve(x,xdata,obj,calType)
                
                
                if(strcmpi(calType,'galvoDirection'))
                    obj.xGalvo(2:3) = x(1:2);
                    obj.yGalvo(2:3) = x(3:4);
                elseif(strcmpi(calType,'galvoPosition'))
                    obj.xGalvo(4:5) = x(1:2);
                    obj.yGalvo(5:6) = x(3:4);
                elseif(strcmpi(calType,'mirrorDirection'))
                    obj.xMirror(1:2) = x(1:2);
                    obj.yMirror(1:2) = x(3:4);
                elseif(strcmpi(calType,'inputDirection'))
                    obj.inputRay(1:2) = x;
                elseif(strcmpi(calType,'inputPosition'))
                    obj.inputRay(3:5) = x;
                elseif(strcmpi(calType,'xAsm'))
                    obj.xGalvo(2:3) = x(1:2);
                    obj.xMirror(1:2) = x(3:4);
                elseif(strcmpi(calType,'yAsm'))
                    obj.yGalvo(2:3) = x(1:2);
                    obj.yMirror(1:2) = x(3:4);
                elseif(strcmpi(calType,'fullGalvo'))
                    obj.xGalvo(1:3) = x(1:3);
                    obj.yGalvo(1:3) = x(4:6);
                elseif(strcmpi(calType,'allDirections'))
                    obj.xGalvo(1:3) = x(1:3);
                    obj.yGalvo(1:3) = x(4:6);
                    obj.xMirror(1:2) = x(7:8);
                    obj.yMirror(1:2) = x(9:10);
                elseif(strcmpi(calType,'slopeGalvo'))
                    obj.xGalvo(1) = x(1);
                    obj.yGalvo(1) = x(2);
                elseif(strcmpi(calType,'nref')) 
                    obj.nref = x(1);
                end
                
                % Loop to solve on the set
                
                % Create the DACS variable with all of the data from each
                % set
                
                for i=1:obj.nSets
                    if(i == 1)
                        DACS = dac_diff(obj,i,0);
                    else
                        DACS = [DACS; dac_diff(obj,i,0)];  
                    end
                end
                
              
            end
            
            function obj = dacFit(obj)
                
                
                % Loop to solve on the set
                
                % Create the DACS variable with all of the data from each
                % set
                
                for i=1:obj.nSets
                    if(i == 1)
                        [DACS,EDACS] = dac_diff(obj,i,0);
                    else
                        [tempDAC, tempEDAC] = dac_diff(obj,i,0);
                        
                        EDACS = [EDACS; tempEDAC];
                        DACS = [DACS; tempDAC];  
                    end
                end
                
                xD = DACS(:,1);
                yD = DACS(:,2);
                xE = EDACS(:,1);
                yE = EDACS(:,2);
                
                % Remove with threshold of 200
                ix = find( abs(xE) < 200); 
                iy = find( abs(yE) < 200);
                
                valid = intersect(ix,iy);
                
                xD = xD(valid);
                yD = yD(valid);
                xE = xE(valid);
                yE = yE(valid);
                
                
                % Do a lowess smoother on each of the functions to generate
                
                [xData, yData, zData] = prepareSurfaceData( xD, yD, xE );
                ft = fittype( 'loess' );
                opts = fitoptions( 'Method', 'LowessFit' );
                opts.Normalize = 'on';
                opts.Span = 0.12;                
                [fitresult, gof] = fit( [xData, yData], zData, ft, opts );                
                obj.f_dac = fitresult;                
                figure( 'Name', 'X DAC' );                
                subplot(1,2,1)
                h = plot( fitresult, [xData, yData], zData );
                xlabel 'X DAC'
                ylabel 'Y DAC'
                zlabel 'X Error'
                grid on
                view( 4.1, 26.0 );
                
                [xData, yData, zData] = prepareSurfaceData( xD, yD, yE );
                ft = fittype( 'loess' );
                opts = fitoptions( 'Method', 'LowessFit' );
                opts.Normalize = 'on';
                opts.Span = 0.12;                
                [fitresult, gof] = fit( [xData, yData], zData, ft, opts );                
                obj.g_dac = fitresult;
                
                subplot(1,2,2)
                h = plot( fitresult, [xData, yData], zData );
                xlabel 'X DAC'
                ylabel 'Y DAC'
                zlabel 'Y Error'
                grid on
                view( 4.1, 26.0 );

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
            
            function calView(obj)
                
                figure(2)
                
                subplot(2,3,1)
                legendstr = {};
                
                for i=1:obj.nSets
                    
                   % Plots the planes
                   M=cell2mat(obj.worldPts(i));

                   x = M(:,1);
                   y = M(:,2);
                   z = M(:,3);
%                    legendstr{i} = num2str(i);
                   tri = delaunay(x,y);

                   s = trisurf(tri,x,y,z,'edgecolor','none');
                   s.FaceColor = rand(1,3); % cArr{i};
                   alpha(s,0.75)
                   hold on
                   
                   
                end
                
                 hold on
                plotCamera('Size',250)
                axis equal
                xlim([-4000 4000]);
                xlabel('X (mm)');
                ylabel('Y (mm)');
                zlabel('Z (mm)');
                view(180,0);
                
%                 legend(legendstr)
                title('Calibration Planes')
                
                % 2D Heatmap of the points
                subplot(2,3,2)
                DAC_ARR = [];
                 for i=1:obj.nSets

                   % Inverse on the points to find the angles
                   [DACS, EDACS] = dac_diff(obj,i,0);
                    
                   DAC_ARR = [DAC_ARR; DACS];
                   
                 end
                 
                 pts = linspace(-2^15,2^15,25);
                 N = histcounts2(DAC_ARR(:,1),DAC_ARR(:,2),pts,pts);
                
                imagesc(pts, pts, N);
                axis equal;
                set(gca, 'XLim', pts([1 end]), 'YLim', pts([1 end]), 'YDir', 'normal');
                
                title('XY DAC Heatmap')
                
                subplot(2,3,4)
                
                 for i=1:obj.nSets

                   % Inverse on the points to find the angles
                   [DACS, EDACS] = dac_diff(obj,i,0);
    %                    DACS(:,1)
                   [Y,I] = sort(DACS(:,1));
                   plot(DACS(I,1),EDACS(I,1));
                   hold on

                 end
                 
                 ylabel('X DAC Error');
                xlabel('X DAC');
                

                
                subplot(2,3,5)
                
                 for i=1:obj.nSets

                   % Inverse on the points to find the angles
                   [DACS, EDACS] = dac_diff(obj,i,0);
%                    DACS(:,1)
                   [Y,I] = sort(DACS(:,2));
                   plot(DACS(I,2),EDACS(I,2));
                   hold on

                 end
                ylabel('Y DAC Error');
                xlabel('Y DAC')
                
                subplot(2,3,3)
                bar(obj.meanError)
                ylabel('Cartesian DAC Error')
                xlabel('Set Index')
                title('Error Summary Calibrated')
                
                subplot(2,3,6)
                
                errors = zeros(obj.nSets,1);
                for i=1:obj.nSets
                   [DACS, EDACS] = dac_diff(obj,i,1);
                   errors(i) = norm(rms(EDACS));
                end
                
                bar(errors)
                ylabel('Cartesian DAC Error')
                xlabel('Set Index')
                title('Error Summary Compensated')
                
            end
            
            function obj = calibrate(obj,calType)
                options = optimoptions('lsqcurvefit','Algorithm','levenberg-marquardt','MaxFunctionEvaluations',100000, 'FunctionTolerance', 1e-8,'StepTolerance',1e-8,'MaxIterations',2000);
                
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
%                     size = obj.q; 
                    % Need to do some stuff to accomodate multiple sets
                    
                    for i=1:n
                        x0 = rotation_to_q(obj.R{i});
                        [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolveExt(x,xdata,obj,calType,i),x0,ptData,dacData,[],[],options);
                        obj.R{i} = Rq(x/norm(x)); % Convert quaternion back to rotation
                    end

                elseif( strcmpi(calType,'translation'))
                    
                    % Solve translation on each set
                    for i=1:n
                       x0 = obj.T{i};
                       [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolveExt(x,xdata,obj,calType,i),x0,ptData,dacData,[],[],options);
                        obj.T{i} = x;
                    end
                    
                elseif( strcmpi(calType,'rotation-translation'))
                    
                    % Solve translation on each set
                    for i=1:n
                       x0 = [obj.T{i}; rotation_to_q(obj.R{i})'];
                       [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolveExt(x,xdata,obj,calType,i),x0,ptData,dacData,[],[],options);
                       obj.T{i} = x(1:3);
                       obj.R{i} = Rq(x(4:end)/norm(x(4:end)));
                    end
                    
                    
                elseif( strcmpi(calType,'translationFit'))
                    
                    % Solve translation on each set
                    for i=1:n
                       x0 = obj.T{i};
                       [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolveExtFit(x,xdata,obj,calType,i),x0,ptData,dacData,[],[],options);
                        obj.T{i} = x;
                    end
                    
                elseif( strcmpi(calType,'rotationFit'))
                    
                    % Solve translation on each set
                    for i=1:n
                       x0 = rotation_to_q(obj.R{i});
                       [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolveExtFit(x,xdata,obj,calType,i),x0,ptData,dacData,[],[],options);
                       obj.R{i} = Rq(x/norm(x))
                    end
                    
                elseif( strcmpi(calType,'rotation-translationFit'))
                    
                    % Solve translation on each set
                    for i=1:n
                       x0 = [obj.T{i}; rotation_to_q(obj.R{i})'];
                       [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolveExtFit(x,xdata,obj,calType,i),x0,ptData,dacData,[],[],options);
                       obj.T{i} = x(1:3);
                       obj.R{i} = Rq(x(4:end)/norm(x(4:end)));
                    end
                    
                elseif( strcmpi(calType,'galvoDirection') )
                    x0 = [obj.xGalvo(2:3), obj.yGalvo(2:3)];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.xGalvo(2:3) = x(1:2);
                    obj.yGalvo(2:3) = x(3:4);
                elseif( strcmpi(calType,'galvoPosition') )
                    x0 = [obj.xGalvo(4:5), obj.yGalvo(5:6)];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.xGalvo(4:5) = x(1:2);
                    obj.yGalvo(5:6) = x(3:4);
                elseif( strcmpi(calType,'mirrorDirection'))
                    x0 = [obj.xMirror(1:2), obj.yMirror(1:2)];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.xMirror(1:2) = x(1:2);
                    obj.yMirror(1:2) = x(3:4);
                elseif( strcmpi(calType,'inputDirection'))
                    x0 = [obj.inputRay(1:2)];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.inputRay(1:2) = x;
                elseif( strcmpi(calType,'inputPosition'))
                    x0 = [obj.inputRay(3:5)];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.inputRay(3:5) = x;
                elseif( strcmpi(calType,'xAsm'))
                    x0 = [obj.xGalvo(2:3), obj.xMirror(1:2)];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.xGalvo(2:3)= x(1:2);
                    obj.xMirror(1:2) = x(3:4);
                elseif( strcmpi(calType,'yAsm'))
                    x0 = [obj.yGalvo(2:3), obj.yMirror(1:2)];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.yGalvo(2:3) = x(1:2);
                    obj.yMirror(1:2) = x(3:4);
                elseif( strcmpi(calType,'fullGalvo'))
                    x0 = [obj.xGalvo(1:3), obj.yGalvo(1:3)];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.xGalvo(1:3) = x(1:3);
                    obj.yGalvo(1:3) = x(4:6);
                elseif( strcmpi(calType,'allDirections'))
                    x0 = [obj.xGalvo(1:3), obj.yGalvo(1:3), obj.xMirror(1:2),obj.yMirror(1:2)];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.xGalvo(1:3) = x(1:3);
                    obj.yGalvo(1:3) = x(4:6);
                    obj.xMirror(1:2) = x(7:8);
                    obj.yMirror(1:2) = x(9:10);
                    
                elseif( strcmpi(calType,'slopeGalvo'))
                    x0 = [obj.xGalvo(1), obj.yGalvo(1)];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.xGalvo(1) = x(1);
                    obj.yGalvo(1) = x(2);
                elseif( strcmpi(calType,'nref'))
                    x0 = [obj.nref];
                    [x,resnorm,residual,exitflag,output] = lsqcurvefit(@(x,xdata)dacSolve(x,xdata,obj,calType),x0,ptData,dacData,[],[],options);
                    obj.nref = x(1);
                end
               
                for i=1:obj.nSets
                  obj = model_reproject(obj,i,~isempty(obj.f_dac)); % Reproject the points after optimization procedure
                end
                
            end
            
            
        end
end
