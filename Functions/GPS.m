classdef GPS < handle
    % GPS converts points between three coordinate systems:
    %   LLA: latitude (degrees), longitude (degrees), altitude (meters above
    %        the WGS84 ellipsoid)
    %   ENU: east, north, up (meters) from a base station
    %   XYZ: earth-centered coordinates, also called ECEF (meters)
    %
    % HOW TO GIVE POINTS: N x 3, ONE POINT PER ROW, for example
    %   [east1 north1 up1; east2 north2 up2]
    %   * 3 x N (one point per column) still works, with the warning
    %     GPS:points:notNx3. Please turn such points yourself: points'
    %   * EXACTLY THREE POINTS (3 x 3) fit both layouts, and are always read
    %     as one point per row. Their size cannot show a mistake: three
    %     points given one per column are converted WRONGLY, mostly without
    %     a warning. So always give one point per row.
    %   * WGSLLA2ENU takes latitude, longitude and altitude as three lists:
    %     give three columns
    %   * For three XYZ points near the ground, the class can mostly see
    %     that they are in columns, and warns (GPS:points:maybeColumns; its
    %     limits: help fcn_GPS_checkColumnsXYZ). For ENU it cannot.
    %
    % WHAT YOU GET: every method gives N x 3, one point per row, and 1 x 3 for
    % one point. Up to release GPSClass_v2023_06_29, WGSXYZ2ENU and
    % ENU2WGSXYZ gave 3 x N, and WGSLLA2XYZ and WGSXYZ2LLA gave 3 x 1. So
    % code written for them must no longer turn the result. The first two
    % say so once per MATLAB session (GPS:points:outputIsNx3).
    %
    % LIMITS for LLA input: a latitude outside -90 to 90 or a longitude
    % outside -180 to 180 degrees stops with an error (for a longitude of
    % 180 to 360, subtract 360). An altitude outside -500 to 15000 meters
    % brings the warning GPS:points:outsideLimits, and is still converted.
    % For satellites, switch that warning off with
    %   warning('off','GPS:points:outsideLimits')
    %
    % REVISION HISTORY:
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
    %   % * Fixed bug where several points gave one wrong answer: it now
    %   %   takes N x 3 and gives N x 3
    % - In all methods
    %   % * Points are N x 3, one per row. 3 x N works in every method, with
    %   %   a warning; 3 x 3 is always one point per row
    %   % * Every method gives N x 3. WGSXYZ2ENU and ENU2WGSXYZ gave 3 x N,
    %   %   WGSLLA2XYZ and WGSXYZ2LLA gave 3 x 1
    %   % * A longitude of 180 to 360 is now an error too. Warns when an
    %   %   altitude is outside -500 to 15000 m
    %   % * Warns when three XYZ points seem to be in columns
    %
    % TO-DO:
    % - (none)

       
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
                GPS.checkLimitsLLA([reference_latitude, reference_longitude, reference_altitude], 'GPS (base station)');
            else
                fprintf('Using default base station coordinates at LTI test track\n')
            end
            
        end
        
        function ENU = WGSLLA2ENU(obj, latitude, longitude, altitude, reference_latitude, reference_longitude, reference_altitude)
            % WGSLLA2ENU converts latitude, longitude (degrees) and altitude
            % (meters) to east, north, up (meters) from the base station.
            %
            % FORMAT:
            %   ENU = gps_object.WGSLLA2ENU(latitude, longitude, altitude)
            %   ENU = gps_object.WGSLLA2ENU(latitude, longitude, altitude, reference_latitude, reference_longitude, reference_altitude)
            %
            % latitude, longitude, altitude: three N x 1 COLUMNS, so one
            % point per row. Rows (1 x N) work too, with a warning. Input
            % outside the limits (see "help GPS") brings a warning.
            %
            % ENU: N x 3, one point per row

            if nargin == 4

                reference_latitude = obj.reference_latitude;
                reference_longitude = obj.reference_longitude;
                reference_altitude = obj.reference_altitude;
            else
                GPS.checkLimitsLLA([reference_latitude, reference_longitude, reference_altitude], 'WGSLLA2ENU (base station)');
            end

            % Disambiguation - added 2023_06_28
            % Check if matrix is in the correct orientation
            if size(latitude,1)==1 && size(latitude,2)>1
                warning('GPS:points:notNx3', ...
                    ['WGSLLA2ENU: latitude, longitude and altitude were given as rows (1 x N). ' ...
                    'They were turned. Please give columns (N x 1), one point per row.']);
                latitude = latitude';
                longitude = longitude';
                altitude = altitude';
            end
            GPS.checkLimitsLLA([latitude(:), longitude(:), altitude(:)], 'WGSLLA2ENU');

            %ENU = zeros(3,length(latitude));
            ENU = zeros(length(latitude(:,1)),3); % Disambiguation - added 2023_04_14
            for ith_row = 1:length(latitude(:,1))  % Disambiguation - added 2023_04_14

                XYZ = GPS.convertLLA2XYZ(latitude(ith_row), longitude(ith_row), altitude(ith_row))';
                ENU(ith_row,:) = GPS.convertXYZ2ENU(XYZ, reference_latitude, reference_longitude, reference_altitude);
            end


        end

        function XYZ = WGSLLA2XYZ(~, latitude, longitude, altitude)
            % WGSLLA2XYZ converts ONE point from latitude, longitude
            % (degrees) and altitude (meters) to earth-centered XYZ (meters).
            %
            % FORMAT:
            %   XYZ = gps_object.WGSLLA2XYZ(latitude, longitude, altitude)
            %
            % latitude, longitude, altitude: one number each. Input outside
            % the limits (see "help GPS") brings a warning. For several
            % points, use fcn_GPS_lla2xyz.
            %
            % XYZ: 1 x 3, one row (3 x 1 up to GPSClass_v2023_06_29)

            GPS.checkLimitsLLA([latitude, longitude, altitude], 'WGSLLA2XYZ');
            XYZ = GPS.convertLLA2XYZ(latitude, longitude, altitude)';

        end

        function ENU = WGSXYZ2ENU(obj, XYZ, reference_latitude, reference_longitude, reference_altitude)
            % WGSXYZ2ENU converts earth-centered XYZ (meters) to east,
            % north, up (meters) from the base station.
            %
            % FORMAT:
            %   ENU = gps_object.WGSXYZ2ENU(XYZ)
            %   ENU = gps_object.WGSXYZ2ENU(XYZ, reference_latitude, reference_longitude, reference_altitude)
            %
            % XYZ: N x 3, one point per ROW. 3 x N works too, with a
            % warning. EXACTLY THREE POINTS (3 x 3) are always read as one
            % point per row.
            %
            % ENU: N x 3, one point per row. Up to GPSClass_v2023_06_29 it was
            % 3 x N: code that turns the result must stop doing so. This is
            % said once per MATLAB session (GPS:points:outputIsNx3).

            if nargin == 2

                reference_latitude = obj.reference_latitude;
                reference_longitude = obj.reference_longitude;
                reference_altitude = obj.reference_altitude;
            else
                GPS.checkLimitsLLA([reference_latitude, reference_longitude, reference_altitude], 'WGSXYZ2ENU (base station)');
            end

            XYZ = GPS.arrangePoints(XYZ, 'WGSXYZ2ENU');
            GPS.checkColumnsXYZ(XYZ, 'WGSXYZ2ENU');
            ENU = GPS.convertXYZ2ENU(XYZ, reference_latitude, reference_longitude, reference_altitude)';
            GPS.tellOutputIsNx3;

        end

        function XYZ = ENU2WGSXYZ(obj, ENU, reference_latitude, reference_longitude, reference_altitude)
            % ENU2WGSXYZ converts east, north, up (meters) from the base
            % station to earth-centered XYZ (meters).
            %
            % FORMAT:
            %   XYZ = gps_object.ENU2WGSXYZ(ENU)
            %   XYZ = gps_object.ENU2WGSXYZ(ENU, reference_latitude, reference_longitude, reference_altitude)
            %
            % ENU: N x 3, one point per ROW. 3 x N works too, with a
            % warning. EXACTLY THREE POINTS (3 x 3) are always read as one
            % point per row.
            %
            % XYZ: N x 3, one point per row. Up to GPSClass_v2023_06_29 it was
            % 3 x N: code that turns the result must stop doing so. This is
            % said once per MATLAB session (GPS:points:outputIsNx3).

            if nargin == 2

                reference_latitude = obj.reference_latitude;
                reference_longitude = obj.reference_longitude;
                reference_altitude = obj.reference_altitude;
            else
                GPS.checkLimitsLLA([reference_latitude, reference_longitude, reference_altitude], 'ENU2WGSXYZ (base station)');
            end

            ENU = GPS.arrangePoints(ENU, 'ENU2WGSXYZ');
            XYZ = GPS.convertENU2XYZ(ENU, reference_latitude, reference_longitude, reference_altitude)';
            GPS.tellOutputIsNx3;

        end

        function LLA = WGSXYZ2LLA(~, XYZ)
            % WGSXYZ2LLA converts earth-centered XYZ (meters) to latitude,
            % longitude (degrees) and altitude (meters).
            %
            % FORMAT:
            %   LLA = gps_object.WGSXYZ2LLA(XYZ)
            %
            % XYZ: N x 3, one point per ROW. 3 x N works too, with a
            % warning. EXACTLY THREE POINTS (3 x 3) are always read as one
            % point per row.
            %
            % LLA: N x 3, one point per row (for one point, 3 x 1 up to
            % GPSClass_v2023_06_29)

            XYZ = GPS.arrangePoints(XYZ, 'WGSXYZ2LLA');
            GPS.checkColumnsXYZ(XYZ, 'WGSXYZ2LLA');
            numPoints = size(XYZ,1);
            LLA = zeros(numPoints,3);
            for ith_row = 1:numPoints
                LLA(ith_row,:) = GPS.convertXYZ2LLA(XYZ(ith_row,:));
            end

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
            % ENU: N x 3, one point per ROW: [east north up]. 3 x N (one
            % point per column) works too, with a warning. EXACTLY THREE
            % POINTS (3 x 3) fit both layouts and are always read as one
            % point per row. If your points are in columns, turn them
            % yourself, which is right for any number of points:
            %   LLA = gps_object.ENU2WGSLLA(ENU')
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
                GPS.checkLimitsLLA([ref_latitude, ref_longitude, ref_altitude], 'ENU2WGSLLA (base station)');
            end

            ENU = GPS.arrangePoints(ENU, 'ENU2WGSLLA');

            LLA = zeros(length(ENU(:,1)),3);   % Disambiguation - added 2023_04_14
            for i = 1:length(ENU(:,1))         % Disambiguation - added 2023_04_14

                XYZ = GPS.convertENU2XYZ(ENU(i,:), ref_latitude, ref_longitude, ref_altitude);
                LLA(i,:) = GPS.convertXYZ2LLA(XYZ);

            end

        end

    end

    % The two checks, also used by the functions fcn_GPS_arrangePoints and
    % fcn_GPS_checkLimitsLLA. They are here so that the class needs no other
    % file
    methods (Static, Hidden)

        function points = arrangePoints(points, callerName)
            % Gives N x 3, one point per row. 3 x N is turned, with a
            % warning. 3 x 3 is left as it is: its size cannot show which
            % way it is meant. Any other size is left for the caller.
            if size(points,1)==3 && size(points,2)~=3
                warning('GPS:points:notNx3', ...
                    ['%s: the points were given as 3 x %.0f, one point per column. They were turned. ' ...
                    'Please give N x 3, one point per row (write points'' in place of points): ' ...
                    'with exactly three points, this code cannot see the difference, and the answer is wrong.'], ...
                    callerName, size(points,2));
                points = points';
            end
        end

        function checkLimitsLLA(points, callerName)
            % Stops with an error if any row of [latitude longitude altitude]
            % has a latitude outside -90 to 90 or a longitude outside -180 to
            % 180 degrees. Warns, once, if any altitude is outside -500 to
            % 15000 meters
            outside = {};
            if any(points(:,1) < -90 | points(:,1) > 90)
                outside{end+1} = 'latitude outside -90 to 90 degrees';
            end
            if any(points(:,2) < -180 | points(:,2) > 180)
                outside{end+1} = 'longitude outside -180 to 180 degrees';
            end
            if ~isempty(outside)
                error('GPS:points:outOfRange', '%s: the input is out of range: %s.%s', ...
                    callerName, strjoin(outside,'; '), GPS.hintLLA(points));
            end
            if any(points(:,3) < -500 | points(:,3) > 15000)
                warning('GPS:points:outsideLimits', '%s: altitude outside -500 to 15000 meters.%s', ...
                    callerName, GPS.hintLLA(points));
            end
        end
        
        function hint = hintLLA(points)
            % What may be wrong with LLA points that are out of range
            hint = '';
            if isequal(size(points),[3 3])
                hint = [hint ' With exactly three points, this can mean that they were given in columns: ' ...
                    'give one point per row, [latitude longitude altitude].'];
            end
            if any(points(:,2) > 180 & points(:,2) <= 360)
                hint = [hint ' For a longitude of 180 to 360 degrees, subtract 360.'];
            end
        end
        
        function checkColumnsXYZ(points, callerName)
            % Warns if a 3 x 3 input holds three XYZ points in columns. Near
            % the ground, a point is 6356 to 6394 km from the Earth's center:
            % the columns are at that distance, and the rows are not. What it
            % misses: help fcn_GPS_checkColumnsXYZ
            if isequal(size(points),[3 3])
                isNearGround = @(distances) all(distances > 6356e3 & distances < 6394e3);
                if isNearGround(vecnorm(points,2,1)) && ~isNearGround(vecnorm(points,2,2))
                    warning('GPS:points:maybeColumns', ...
                        ['%s: the three XYZ points seem to be given one per column. They were read as one ' ...
                        'point per row, so the answer is wrong. Please give one point per row ' ...
                        '(write points'' in place of points).'], callerName);
                end
            end
        end
        
        function tellOutputIsNx3(action)
            % Says, once per MATLAB session, that two methods changed the
            % layout of their output. 'reset' makes it say so again (tests)
            persistent hasSaid
            if nargin == 1 && strcmp(action,'reset')
                hasSaid = [];
                return
            end
            warningState = warning('query','GPS:points:outputIsNx3');
            if isempty(hasSaid) && strcmp(warningState.state,'on')
                hasSaid = true;
                warning('GPS:points:outputIsNx3', ...
                    ['WGSXYZ2ENU and ENU2WGSXYZ now give N x 3, one point per row. Up to release ' ...
                    'GPSClass_v2023_06_29 they gave 3 x N. If your code turns the result, take that out. ' ...
                    'This is said once per MATLAB session. To switch it off: ' ...
                    'warning(''off'',''GPS:points:outputIsNx3'')']);
            end
        end
        
    end
    
    % The conversions themselves, without checks of layout and limits
    methods (Static, Access = private)

        % Returns the equivalent WGS84 XYZ coordinates (in meters) for a given geodetic latitude (degrees),
        % longitude (degrees), and altitude above the WGS84 ellipsoid in meters.  Note: N latitude is positive,
        % S latitude is negative, E longitude is positive, W longitude is negative.
        %
        % Ref: Decker, B. L., World Geodetic System 1984,
        % Defense Mapping Agency Aerospace Center.
        function XYZ = convertLLA2XYZ(latitude, longitude, altitude)

            slat = sin(deg2rad(latitude));
            clat = cos(deg2rad(latitude));
            r_n = GPS.A_EARTH / sqrt(1 - GPS.NAV_E2 * slat * slat);           
            XYZ = [ (r_n + altitude) * clat * cos(deg2rad(longitude));
                    (r_n + altitude) * clat * sin(deg2rad(longitude));
                    (r_n * (1 - GPS.NAV_E2) + altitude) * slat ];

            if ((latitude < -90.0) || (latitude > 90.0) || (longitude < -180.0) || (longitude > 180.0))
                GPS.checkLimitsLLA([latitude, longitude, altitude], 'GPS'); % stops with the error
            end
            
        end
        
        % XYZ is N x 3, ENU is 3 x N
        function ENU = convertXYZ2ENU(XYZ, reference_latitude, reference_longitude, reference_altitude)

            % First, calculate the xyz of reflat, reflon, refalt
            refXYZ = GPS.convertLLA2XYZ(reference_latitude, reference_longitude, reference_altitude)';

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
        
        % ENU is N x 3, XYZ is 3 x N
        function XYZ = convertENU2XYZ(ENU, reference_latitude, reference_longitude, reference_altitude)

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
            refXYZ = GPS.convertLLA2XYZ(reference_latitude, reference_longitude, reference_altitude);
            
            % Add the difference to the reference
            XYZ = diffXYZ + refXYZ;
            
        end
        
        % XYZ is one point, LLA is 3 x 1
        function LLA = convertXYZ2LLA(XYZ)

            if ((XYZ(1) == 0.0) && (XYZ(2) == 0.0))
                longitude = 0.0;
            else
                longitude = rad2deg(atan2(XYZ(2), XYZ(1)));
            end
            
            if ((XYZ(1) == 0.0) && (XYZ(2) == 0.0) && (XYZ(3) == 0.0))
                error('GPS:WGSXYZ2LLA:atCenter', 'WGS XYZ located at the center of the earth')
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

                numRounds = 0;
                while ((abs(rhoerror) > 1e-6) || (abs(zerror) > 1e-6))
                    % From the ground to the moon it needs about 4 rounds
                    numRounds = numRounds + 1;
                    if numRounds > 100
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

    end
    
end
