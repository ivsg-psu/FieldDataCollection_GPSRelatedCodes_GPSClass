function pathLLA = fcn_GPS_xyz2lla(pathXYZ, figNum, options)
% fcn_GPS_xyz2lla
% Converts points from
% earth-centered XYZ (also called ECEF) to
% latitude, longitude and altitude (LLA, also called geodetic).
% It does the same as the class GPS, in code of its own, so that each can
% test the other.
%
% FORMAT:
%
%       pathLLA = fcn_GPS_xyz2lla(pathXYZ, (FigNum=figNum))
%
%      The older form, with figNum as the last input and no name, is kept so
%      that existing code goes on working. It will be removed in a later
%      release: write FigNum=figNum in new code.
%
% INPUTS:
%
%      pathXYZ: the points, an N x 3 matrix, ONE POINT PER ROW:
%      [X Y Z], in meters.
%      3 x N works too, with the warning GPS:points:notNx3. EXACTLY THREE
%      POINTS (3 x 3) are always read as one point per row: their size
%      cannot show a mistake.
%      For three points near the ground, the warning
%      GPS:points:maybeColumns can mostly tell that they are in columns
%      (what it misses: help fcn_GPS_checkColumnsXYZ).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: a figure number to plot the points into, before and after.
%      Default is [], no plot. If set to -1, skips the input checks and the
%      debugging, and draws nothing, for speed. (In the older form, [] as
%      the last input opens a new figure, as it always did.)
%
% OUTPUTS:
%
%      pathLLA: the converted points, N x 3, one point per row:
%      [latitude longitude altitude], in degrees, degrees and meters
%
% DEPENDENCIES:
%
%      fcn_GPS_arrangePoints
%      fcn_GPS_checkInputsToFunctions
%      fcn_GPS_checkColumnsXYZ
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_GPS_xyz2lla for a full
%       test suite.
%
% This function was written on 2021_01_14 by Satya Prasad
% Questions or comments? szm888@psu.edu
% Reference: http://read.pudn.com/downloads559/sourcecode/others/2303011/gps_matlab/Wgsxyz2lla.m__.htm
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%   2021_01_14:
%       - wrote the code
%   2021_01_25:
%       - Added function to check inputs
%   2021_01_28:
%       - Added a for loop so that the function will work for multiple
%       points as well
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - IVSG template v1.10: input checks and debugging can be switched from
%   % outside, with MATLABFLAG_GPS_FLAG_CHECK_INPUTS and
%   % MATLABFLAG_GPS_FLAG_DO_DEBUG. No change to inputs, outputs or results
% - Points are N x 3, one per row. 3 x N now works, with a warning; 3 x 3 is
%   % always one point per row
% - Warns when three XYZ points seem to be in columns
% - Layout of IVSG template v1.10: header, sections, and every plotting
%   % call names its figure or axes. No change to inputs, outputs or results
% - Fixed bug where it never finished for some points very far away: it now
%   % gives an error, as the class does
% - Names of variables in camelCase
% - The figure number can be given as FigNum=figNum too, with -1 as fast
%   % mode. The older form goes on working

% TO-DO:
% - (none)


% Declare the inputs. This block only names them and sets the defaults; the
% checks are below, where fast mode can skip them
arguments
    pathXYZ
    figNum = []         % the older form, kept for existing code
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end

%% Debugging and Input checks

% The figure number comes as FigNum=figNum or, in the older form, as the last
% input. (nargin counts only the inputs without a name.)
flagOlderForm = (2 == nargin);
if ~isempty(options.FigNum)
    if flagOlderForm
        error('GPS:xyz2lla:figNumTwice', ...
            'Give the figure number once: as FigNum=figNum, or as the last input, not both.');
    end
    figNum = options.FigNum;
end

% Check if flag_max_speed set. This occurs if the figure number is -1, which
% is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(figNum,-1)
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_GPS_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_GPS_FLAG_CHECK_INPUTS");
    MATLABFLAG_GPS_FLAG_DO_DEBUG = getenv("MATLABFLAG_GPS_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_GPS_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_GPS_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_GPS_FLAG_DO_DEBUG);
        flag_check_inputs = str2double(MATLABFLAG_GPS_FLAG_CHECK_INPUTS);
    end
end

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% One point per row (3 x N is turned, with a warning). Done also when the
% checks are off, since the answer depends on it
pathXYZ = fcn_GPS_arrangePoints(pathXYZ, 'fcn_GPS_xyz2lla');

if flag_check_inputs
    fcn_GPS_checkInputsToFunctions(pathXYZ, 'path_ECEF');
    fcn_GPS_checkColumnsXYZ(pathXYZ, 'fcn_GPS_xyz2lla');
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed) && (~isempty(figNum) || flagOlderForm || flag_do_debug)
    flag_do_plots = 1; % if figNum is empty, into a new figure
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Define some parameters
factorRad2deg = 180/pi; % multiplying factor to convert radians into degrees
wgs84.semiMajorAxis = 6378137; % semi-major axis of the earth [meters]
wgs84.flattening = 1/298.257223563; % flattening of the earth
wgs84.firstEccentricitySquared = (2 - wgs84.flattening) * wgs84.flattening; % square of the first eccentricity of the ellipsoid

pathLLA = NaN(size(pathXYZ, 1), 3); % intialize variable to store the path in LLA

% loop over all the points
for i = 1:size(pathXYZ, 1)
    % Longitude estimation
    if (0.0 == pathXYZ(i,1)) && (0.0 == pathXYZ(i,2))
        longitude = 0.0;
    else
        longitude = factorRad2deg * atan2(pathXYZ(i,2), pathXYZ(i,1));
    end

    % Latitude and altitude estimation
    if (0.0 == pathXYZ(i,1)) && (0.0 == pathXYZ(i,2)) && (0.0 == pathXYZ(i,3))
        error('GPS:xyz2lla:atCenter', 'WGS XYZ is located at the center of the earth')
    else
        % Make initial estimates of latitude and altitude based on spherical 
        % earth assumption
        rhoSquared = pathXYZ(i,1)^2 + pathXYZ(i,2)^2;
        rho = sqrt(rhoSquared);
        estLat = atan2(pathXYZ(i,3), rho);
        estAlt = sqrt(rhoSquared + pathXYZ(i,3)^2) - wgs84.semiMajorAxis;
        % initialize errors/residuals on rho and z
        errorRho = 1.0;
        errorZ   = 1.0;

        % Newton's method iteration on estLat and estAlt makes the
        % residuals on rho and z progressively smaller.
        % Loop is implemented as a 'while' instead of a 'do' to simplify
        % porting to MATLAB
        numRounds = 0;
        while (1e-6 < abs(errorRho)) || (1e-6 < abs(errorZ))
            % From the ground to the moon it needs about 4 rounds
            numRounds = numRounds + 1;
            if numRounds > 100
                error('GPS:xyz2lla:didNotSettle', ...
                    'fcn_GPS_xyz2lla did not settle on an answer for XYZ = (%g, %g, %g) meters', pathXYZ(i,1), pathXYZ(i,2), pathXYZ(i,3));
            end
            slat = sin(estLat); % sine of latitude
            clat = cos(estLat); % cosine of latitude

            q = 1 - wgs84.firstEccentricitySquared * slat * slat;
            primalVerticalRadiusOfCurvature = wgs84.semiMajorAxis / sqrt(q); % primal vertical radius of curvature [meters]
            drdl = primalVerticalRadiusOfCurvature * wgs84.firstEccentricitySquared * slat * clat / q; % d(primalVerticalRadiusOfCurvature)/d(estLat)

            % error in rho and z (Z-coordinates in ECEF)
            errorRho = (primalVerticalRadiusOfCurvature + estAlt) * clat - rho;
            errorZ   = ((1 - wgs84.firstEccentricitySquared) * ...
                primalVerticalRadiusOfCurvature + estAlt) * slat - pathXYZ(i,3);

            %   --   Find Jacobian               -- --      --
            %   |  d(errorRho)/d(estLat)  d(errorRho)/d(estAlt) | |  a  b  |
            %   |                                                   |=|        |
            %   |  d(errorZ)/d(estLat)    d(errorZ)/d(estAlt)   | |  c  d  |
            %   --                               -- --      --
            jacobianA = drdl * clat - (primalVerticalRadiusOfCurvature + estAlt) * slat;
            jacobianB = clat;
            jacobianC = (1 - wgs84.firstEccentricitySquared) * drdl * slat + ...
                         ((1 - wgs84.firstEccentricitySquared) * primalVerticalRadiusOfCurvature + estAlt) * clat;
            jacobianD = slat;

            determinantInverse = 1.0 / (jacobianA * jacobianD - jacobianB * jacobianC);
            estLat = estLat - determinantInverse * (jacobianD*errorRho - jacobianB*errorZ);
            estAlt = estAlt - determinantInverse * (-jacobianC*errorRho + jacobianA*errorZ);
        end

        latitude = factorRad2deg * estLat;
        altitude = estAlt;
    end

    pathLLA(i,:) = [latitude, longitude, altitude];
end

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots

    % Every plotting call is given the figure or axes handle, so nothing
    % can land in another figure
    if isempty(figNum)
        figHandle = figure;
    else
        figHandle = figure(figNum);
    end
    clf(figHandle);
    tiles = tiledlayout(figHandle,2,1);

    % Tile 1: Y against X
    axesXYZ = nexttile(tiles,1);
    plot(axesXYZ, pathXYZ(:,1), pathXYZ(:,2));
    grid(axesXYZ,'on');
    axis(axesXYZ,'equal');
    title(axesXYZ,'Points in XYZ (earth-centered)');
    xlabel(axesXYZ,'X (m)');
    ylabel(axesXYZ,'Y (m)');

    % Tile 2: on a map
    mapAxes = geoaxes(tiles);
    mapAxes.Layout.Tile = 2;
    geoplot(mapAxes, pathLLA(:,1), pathLLA(:,2));
    geobasemap(mapAxes,'colorterrain');
    title(mapAxes,'Points in LLA (latitude and longitude in degrees)');
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function
