classdef GPS < handle
    % CHANGELOG
    % 2023_04_14 - sbrennan@psu.edu
    % - added check for GPS conversions    
    % - disambiguated length for vectors to ensure row operations
    % 2023_06_28 - sbrennan@psu.edu
    % - added check for and disambiguation for 3 x N inputs to
    % automatically convert to N x 3 inputs
    % 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
    % - In ENU2WGSLLA
    %   % * Fixed bug where exactly three points, one per row, were turned
    %   %   on their side and converted wrongly
    %   %   A 3 x 3 input is now always read as one point per row
    %   % * One point given as a 3 x 1 column is now accepted
    % - In WGSXYZ2LLA
    %   % * Fixed bug where it never finished for some points at satellite
    %   %   heights (altitude was missing from one derivative)
    %   % * Gives an error, not an endless loop, if it finds no answer

       
    % Class properties and variables
    properties
        
        % General parameters
        % Test track base station - calibration from 03/17/2023        
        reference_latitude = 40.86368573;
        reference_longitude = -77.83592832;
        reference_altitude = 344.189;

        % OLD test track base station - near fueling station. Now
        % deprecated.
        % reference_latitude = 40.8623031194444;
        % reference_longitude = -77.8362636138889;
        % reference_altitude = 333.817;
        
    end
        
    properties (Constant)
        
        A_EARTH = 6378137;
        flattening = 1/298.257223563;
        NAV_E2 = (2 - GPS.flattening) * GPS.flattening; % also e^2
        
    end
    
    methods
        
        function obj = GPS(reference_latitude, reference_longitude, reference_altitude)
           
            if nargin == 3
                obj.reference_latitude = reference_latitude;
                obj.reference_longitude = reference_longitude;
                obj.reference_altitude = reference_altitude;
            else
                fprintf('Using default base station coordinates at LTI test track\n')
            end
            
        end
        
        function ENU = WGSLLA2ENU(obj, latitude, longitude, altitude, reference_latitude, reference_longitude, reference_altitude)
            
            if nargin == 4
               
                reference_latitude = obj.reference_latitude;
                reference_longitude = obj.reference_longitude;
                reference_altitude = obj.reference_altitude;
                
            end
            
            % Disambiguation - added 2023_06_28
            % Check if matrix is in the correct orientation
            if length(latitude(:,1))==1 && length(latitude(1,:))>1
                latitude = latitude';
                longitude = longitude';
                altitude = altitude';
            end
            
            
            %ENU = zeros(3,length(latitude));
            ENU = zeros(length(latitude(:,1)),3); % Disambiguation - added 2023_04_14
            for ith_row = 1:length(latitude(:,1))  % Disambiguation - added 2023_04_14
            
                XYZ = WGSLLA2XYZ(obj, latitude(ith_row), longitude(ith_row), altitude(ith_row))';
                ENU(ith_row,:) = WGSXYZ2ENU(obj, XYZ, reference_latitude, reference_longitude, reference_altitude);
            end
            
            
        end
        
        % Returns the equivalent WGS84 XYZ coordinates (in meters) for a given geodetic latitude (degrees),
        % longitude (degrees), and altitude above the WGS84 ellipsoid in meters.  Note: N latitude is positive,
        % S latitude is negative, E longitude is positive, W longitude is negative.
        %
        % Ref: Decker, B. L., World Geodetic System 1984,
        % Defense Mapping Agency Aerospace Center. 
        function XYZ = WGSLLA2XYZ(obj, latitude, longitude, altitude)
            
            slat = sin(deg2rad(latitude));
            clat = cos(deg2rad(latitude));
            r_n = GPS.A_EARTH / sqrt(1 - GPS.NAV_E2 * slat * slat);           
            XYZ = [ (r_n + altitude) * clat * cos(deg2rad(longitude));
                    (r_n + altitude) * clat * sin(deg2rad(longitude));
                    (r_n * (1 - GPS.NAV_E2) + altitude) * slat ];

            if ((latitude < -90.0) || (latitude > 90.0) || (longitude < -180.0) || (longitude > 360.0))
                error('WGS lat or WGS lon out of range');
            end
            
        end
        
        function ENU = WGSXYZ2ENU(obj, XYZ, reference_latitude, reference_longitude, reference_altitude)
            
            if nargin == 2
               
                reference_latitude = obj.reference_latitude;
                reference_longitude = obj.reference_longitude;
                reference_altitude = obj.reference_altitude;
                
            end
           
            % First, calculate the xyz of reflat, reflon, refalt
            refXYZ = WGSLLA2XYZ(obj, reference_latitude, reference_longitude, reference_altitude)';

            % Difference xyz from reference point
            diffXYZ = XYZ - refXYZ;

            % Now rotate the (often short) diffxyz vector to enu frame

            % Rotate about Z-axis
            R1 = eye(3);
            c = cos(deg2rad(90 + reference_longitude));
            s = sin(deg2rad(90 + reference_longitude));
            R1(1,1) = c;
            R1(2,2) = c;
            R1(2,1) = -s;
            R1(1,2) = s;
    
            % Rotate about X-axis
            R2 = eye(3);
            c = cos(deg2rad(90 - reference_latitude));
            s = sin(deg2rad(90 - reference_latitude));
            R2(2,2) = c;
            R2(3,3) = c;
            R2(2,3) = s;
            R2(3,2) = -s;
            
            R = R2 * R1;

            % Apply the rotation
            ENU = R * diffXYZ';
        end
        
        function XYZ = ENU2WGSXYZ(obj, ENU, reference_latitude, reference_longitude, reference_altitude)
            
            if nargin == 2
               
                reference_latitude = obj.reference_latitude;
                reference_longitude = obj.reference_longitude;
                reference_altitude = obj.reference_altitude;
                
            end
            
            % Rotate the ENU vector to XYZ frame
            
            % Rotate about Z-axis
            R1 = eye(3);
            c = cos(deg2rad(90 + reference_longitude));
            s = sin(deg2rad(90 + reference_longitude));
            R1(1,1) = c;
            R1(2,2) = c;
            R1(2,1) = -s;
            R1(1,2) = s;
    
            % Rotate about X-axis
            R2 = eye(3);
            c = cos(deg2rad(90 - reference_latitude));
            s = sin(deg2rad(90 - reference_latitude));
            R2(2,2) = c;
            R2(3,3) = c;
            R2(2,3) = s;
            R2(3,2) = -s;
            
            R = R2 * R1;
            
            % Rotate
            %diffXYZ = R \ ENU;
            diffXYZ = R \ ENU';
            % Calculate the XYZ of the reference latitude, longitude, altitude
            refXYZ = WGSLLA2XYZ(obj, reference_latitude, reference_longitude, reference_altitude);
            
            % Add the difference to the reference
            XYZ = diffXYZ + refXYZ;
            
        end
        
        function LLA = WGSXYZ2LLA(obj, XYZ)
           
            if ((XYZ(1) == 0.0) && (XYZ(2) == 0.0))
                longitude = 0.0;
            else
                longitude = rad2deg(atan2(XYZ(2), XYZ(1)));
            end
            
            if ((XYZ(1) == 0.0) && (XYZ(2) == 0.0) && (XYZ(3) == 0.0))
                error('WGS XYZ located at the center of the earth')
            else
                
                % Make initial latitude and altitude guesses based on
                % spherical earth.
                
                rhosqrd = XYZ(1)^2 + XYZ(2)^2;
                rho = sqrt(rhosqrd);
                templat = atan2(XYZ(3), rho);
                tempalt = sqrt(rhosqrd + XYZ(3)^2) - GPS.A_EARTH;
                rhoerror = 1000.0;
                zerror   = 1000.0;
                
                %  Newton's method iteration on templat and tempalt makes
                %	the residuals on rho and z progressively smaller.  Loop
                %	is implemented as a 'while' instead of a 'do' to simplify
                %	porting to MATLAB

                num_rounds = 0;
                while ((abs(rhoerror) > 1e-6) || (abs(zerror) > 1e-6))
                    % From the ground to the moon it needs about 4 rounds
                    num_rounds = num_rounds + 1;
                    if num_rounds > 100
                        error('GPS:WGSXYZ2LLA:didNotSettle', ...
                            'WGSXYZ2LLA did not settle on an answer for XYZ = (%g, %g, %g) meters', XYZ(1), XYZ(2), XYZ(3));
                    end
                    slat = sin(templat);
                    clat = cos(templat);
                    q = 1 - GPS.NAV_E2 * slat * slat;
                    r_n = GPS.A_EARTH / sqrt(q);
                    drdl = r_n * GPS.NAV_E2* slat * clat / q; % d(r_n)/d(latitutde) 

                    rhoerror = (r_n + tempalt) * clat - rho;
                    zerror   = (r_n * (1 - GPS.NAV_E2) + tempalt) * slat - XYZ(3);

                    %			  --                               -- --      --
                    %			  |  drhoerror/dlat  drhoerror/dalt | |  a  b  |
                                % Find Jacobian           |		       		    |=|        |
                    %			  |   dzerror/dlat    dzerror/dalt  | |  c  d  |
                    %			  --                               -- --      -- 

                    aa = drdl * clat - (r_n + tempalt) * slat;
                    bb = clat;
                    cc = (1 - GPS.NAV_E2) * (drdl * slat + r_n * clat) + tempalt * clat;
                    dd = slat;

                    %  Apply correction = inv(Jacobian)*errorvector

                    invdet = 1.0 / (aa * dd - bb * cc);
                    templat = templat - invdet * (dd*rhoerror - bb*zerror);
                    tempalt = tempalt - invdet * (-cc*rhoerror + aa*zerror);
                end

                latitude = rad2deg(templat);
                altitude = tempalt;
                
            end
            
            LLA = [latitude; longitude; altitude];
            
        end

        function LLA = ENU2WGSLLA(obj, ENU, varargin)
            % ENU2WGSLLA converts east-north-up points (in meters) to
            % latitude (degrees), longitude (degrees) and altitude (meters
            % above the WGS84 ellipsoid).
            %
            % FORMAT:
            %   LLA = gps_object.ENU2WGSLLA(ENU)
            %   LLA = gps_object.ENU2WGSLLA(ENU, reference_latitude, reference_longitude, reference_altitude)
            %
            % ENU: N x 3, one point per ROW: [east north up]. An input with
            % three rows and another number of columns (3 x N, one point per
            % column) is turned to N x 3 automatically. EXACTLY THREE POINTS
            % (3 x 3) fit both shapes and are always read as one point per
            % row. If your points are in columns, turn them yourself, which
            % is right for any number of points:
            %   LLA = gps_object.ENU2WGSLLA(ENU')
            % This is needed for the output of WGSXYZ2ENU, which has one
            % point per column.
            %
            % LLA: N x 3, one point per row

            if nargin == 2

                ref_latitude = obj.reference_latitude;
                ref_longitude = obj.reference_longitude;
                ref_altitude = obj.reference_altitude;
            else
                ref_latitude = varargin{1};
                ref_longitude = varargin{2};
                ref_altitude = varargin{3};
            end
            
            % Disambiguation - added 2023_06_28
            % Check if matrix is in the correct orientation
            % A 3 x 3 input fits both shapes: it is read as N x 3, one
            % point per row, the shape that WGSLLA2ENU gives (2026_12_27)
            if size(ENU,1)==3 && size(ENU,2)~=3
                ENU = ENU';
            end
            
            %
            %         function LLA = ENU2WGSLLA(obj, ENU, reference_latitude, reference_longitude, reference_altitude)
            %
            %             if nargin == 2
            %
            %                 reference_latitude = obj.reference_latitude;
            %                 reference_longitude = obj.reference_longitude;
            %                 reference_altitude = obj.reference_altitude;
            %
            %             end
            
            LLA = zeros(length(ENU(:,1)),3);   % Disambiguation - added 2023_04_14
            for i = 1:length(ENU(:,1))         % Disambiguation - added 2023_04_14
                
                %XYZ = ENU2WGSXYZ(obj, ENU(:,i), reference_latitude, reference_longitude, reference_altitude);
                XYZ = ENU2WGSXYZ(obj, ENU(i,:), ref_latitude, ref_longitude, ref_altitude);
                %LLA(:,i) = WGSXYZ2LLA(obj, XYZ);
                LLA(i,:) = WGSXYZ2LLA(obj, XYZ);
                
            end
            
        end
        
    end
    
end