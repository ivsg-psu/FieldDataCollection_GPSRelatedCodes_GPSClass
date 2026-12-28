function pathXYZ = fcn_GPS_lla2xyz(pathLLA, figNum, options)
% fcn_GPS_lla2xyz
% Converts points from
% latitude, longitude and altitude (LLA, also called geodetic) to
% earth-centered XYZ (also called ECEF).
% It does the same as the class GPS, in code of its own, so that each can
% test the other.
%
% FORMAT:
%
%       pathXYZ = fcn_GPS_lla2xyz(pathLLA, (FigNum=figNum))
%
%      The older form, with figNum as the last input and no name, is kept so
%      that existing code goes on working. It will be removed in a later
%      release: write FigNum=figNum in new code.
%
% INPUTS:
%
%      pathLLA: the points, an N x 3 matrix, ONE POINT PER ROW:
%      [latitude longitude altitude], in degrees, degrees and meters.
%      3 x N works too, with the warning GPS:points:notNx3. EXACTLY THREE
%      POINTS (3 x 3) are always read as one point per row: their size
%      cannot show a mistake.
%      A latitude outside -90 to 90 or a longitude outside -180 to 180
%      degrees is an error (for a longitude of 180 to 360, subtract 360).
%      An altitude outside -500 to 15000 m brings the warning
%      GPS:points:outsideLimits.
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
%      pathXYZ: the converted points, N x 3, one point per row:
%      [X Y Z], in meters
%
% DEPENDENCIES:
%
%      fcn_GPS_arrangePoints
%      fcn_GPS_checkInputsToFunctions
%      fcn_GPS_checkLimitsLLA
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_GPS_lla2xyz for a full
%       test suite.
%
% This function was written on 2021_01_14 by Satya Prasad
% Questions or comments? szm888@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%   2021_01_14:
%       - wrote the code
%   2021_01_25:
%       - Added function to check inputs
%   2021_01_28:
%       - Vectorized the function
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - IVSG template v1.10: input checks and debugging can be switched from
%   % outside, with MATLABFLAG_GPS_FLAG_CHECK_INPUTS and
%   % MATLABFLAG_GPS_FLAG_DO_DEBUG. No change to inputs, outputs or results
% - Points are N x 3, one per row. 3 x N now works, with a warning; 3 x 3 is
%   % always one point per row
% - Warns when an altitude is outside -500 to 15000 m
% - Layout of IVSG template v1.10: header, sections, and every plotting
%   % call names its figure or axes. No change to inputs, outputs or results
% - Names of variables in camelCase
% - The figure number can be given as FigNum=figNum too, with -1 as fast
%   % mode. The older form goes on working

% TO-DO:
% - (none)


% Declare the inputs. This block only names them and sets the defaults; the
% checks are below, where fast mode can skip them
arguments
    pathLLA
    figNum = []         % the older form, kept for existing code
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end

%% Debugging and Input checks

% The figure number comes as FigNum=figNum or, in the older form, as the last
% input. (nargin counts only the inputs without a name.)
flagOlderForm = (2 == nargin);
if ~isempty(options.FigNum)
    if flagOlderForm
        error('GPS:lla2xyz:figNumTwice', ...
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
pathLLA = fcn_GPS_arrangePoints(pathLLA, 'fcn_GPS_lla2xyz');

if flag_check_inputs
    fcn_GPS_checkInputsToFunctions(pathLLA, 'path_LLA');
    fcn_GPS_checkLimitsLLA(pathLLA, 'fcn_GPS_lla2xyz');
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

% Defining parameters
factorDeg2rad      = pi/180; % multiplying factor to convert degrees into radians
wgs84.semiMajorAxis = 6378137; % semi-major axis of the earth [meters]
wgs84.flattening      = 1/298.257223563; % flattening of the earth
wgs84.firstEccentricitySquared = (2-wgs84.flattening) * wgs84.flattening; % square of the first eccentricity of the ellipsoid

% Read input data into separate variables
latitude  = pathLLA(:,1);
longitude = pathLLA(:,2);
altitude  = pathLLA(:,3);

% Transformation process begins from here
slat = sin(factorDeg2rad*latitude); % sine of latitude
clat = cos(factorDeg2rad*latitude); % cosine of latitude

slon = sin(factorDeg2rad*longitude); % sine of longitude
clon = cos(factorDeg2rad*longitude); % cosine of longitude

primalVerticalRadiusOfCurvature = wgs84.semiMajorAxis ./ sqrt(1 - wgs84.firstEccentricitySquared * slat.^2); % primal vertical radius of curvature [meters]

% first column is X, second column is Y, and third column is Z in ECEF
pathXYZ = [ (primalVerticalRadiusOfCurvature+altitude) .* clat .* clon,...
             (primalVerticalRadiusOfCurvature+altitude) .* clat .* slon,...
             ((1-wgs84.firstEccentricitySquared) * primalVerticalRadiusOfCurvature + altitude) .* slat ];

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

    % Tile 1: on a map
    mapAxes = geoaxes(tiles);
    mapAxes.Layout.Tile = 1;
    geoplot(mapAxes, pathLLA(:,1), pathLLA(:,2));
    geobasemap(mapAxes,'colorterrain');
    title(mapAxes,'Points in LLA (latitude and longitude in degrees)');

    % Tile 2: Y against X
    axesXYZ = nexttile(tiles,2);
    plot(axesXYZ, pathXYZ(:,1), pathXYZ(:,2));
    grid(axesXYZ,'on');
    axis(axesXYZ,'equal');
    title(axesXYZ,'Points in XYZ (earth-centered)');
    xlabel(axesXYZ,'X (m)');
    ylabel(axesXYZ,'Y (m)');
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function
