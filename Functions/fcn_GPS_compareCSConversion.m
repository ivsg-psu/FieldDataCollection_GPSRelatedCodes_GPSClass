function pathResult = fcn_GPS_compareCSConversion(convertMode, pathInput, referenceLLA, GPSObject, figNum, options)
% fcn_GPS_compareCSConversion
% Does one conversion of points in three ways, and compares the answers:
%   1: with the class GPS
%   2: with the standalone functions of this library (fcn_GPS_...)
%   3: with MATLAB's own functions
%
% FORMAT:
%
%       pathResult = fcn_GPS_compareCSConversion(convertMode, pathInput, ...
%           referenceLLA, GPSObject, (FigNum=figNum))
%
%      The older form, with figNum as the last input and no name, is kept so
%      that existing code goes on working. It will be removed in a later
%      release: write FigNum=figNum in new code.
%
% INPUTS:
%
%      convertMode: the conversion, one of 'enu2lla', 'enu2xyz', 'lla2enu',
%      'lla2xyz', 'xyz2enu', 'xyz2lla', where LLA is latitude, longitude and
%      altitude, ENU is east, north and up from a base station, and XYZ is
%      earth-centered (also called ECEF)
%
%      pathInput: the points in the system the conversion starts from, an
%      N x 3 matrix, ONE POINT PER ROW. 3 x N works too, with the warning
%      GPS:points:notNx3. EXACTLY THREE POINTS (3 x 3) are always read as
%      one point per row: their size cannot show a mistake.
%
%      referenceLLA: the base station, [latitude longitude altitude], in
%      degrees, degrees and meters
%
%      GPSObject: an object of the class GPS
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: -1 for no figures and no files, only the output, and no input
%      checks. Any other value, or none, draws and saves the figures, each in
%      a new figure.
%
% OUTPUTS:
%
%      pathResult: a structure with the fields
%         Ag1, Ag2, Ag3: the points converted in way 1, 2 and 3
%         diffAg12: way 1 minus way 2
%         diffAg13: way 1 minus way 3
%         diffAg23: way 2 minus way 3
%      When the result is LLA, the first two columns of a difference are in
%      degrees and the third is in meters. Otherwise all are in meters.
%
%      Figures: histograms of the differences, saved as PNG files in the
%      current folder. When the result is LLA, one set shows latitude and
%      longitude in degrees, and another shows all three columns in meters.
%
% DEPENDENCIES:
%
%      fcn_GPS_arrangePoints, fcn_GPS_checkLimitsLLA,
%      fcn_GPS_checkColumnsXYZ, fcn_GPS_setFigureFormat, and the six
%      conversions of this library
%      MATLAB toolboxes with lla2ecef, ecef2lla, lla2enu, enu2lla, enu2ecef,
%      ecef2enu and wgs84Ellipsoid, among them the Aerospace Toolbox and the
%      Mapping Toolbox
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_GPS_compareCSConversion for a full
%       test suite, and the demo script_demo_GPS_compareMethods.
%
% This function was written on 2023_02_09 by Wushuang Bai
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
% 2023 02 09: first write of the code.
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_GPS_compareCSConversion
%   % * Renamed from fcn_compareCSConversion
%   % * Fixed bug where altitude differences, already in meters, were
%   %   multiplied by the meters in a degree, and shown among the degrees
%   % * Degrees of longitude are now scaled by the cosine of the latitude
%   % * Every plotting call names its figure or axes
%   % * Added the optional input figNum: -1 for no figures and no files
%   % * Points are N x 3, one per row; 3 x N works, with a warning
%   % * Layout of IVSG template v1.10
%   % * figNum can be given as FigNum=figNum too. The older form goes on
%   %   working

% TO-DO:
% - (none)


% Declare the inputs. This block only names them and sets the defaults; the
% checks are below, where fast mode can skip them
arguments
    convertMode
    pathInput
    referenceLLA
    GPSObject
    figNum = []         % the older form, kept for existing code
    options.FigNum = [] % -1 for no figures and no files, only the output
end

%% Debugging and Input checks

% The figure number comes as FigNum=figNum or, in the older form, as the last
% input. (nargin counts only the inputs without a name.)
if ~isempty(options.FigNum)
    if 5 == nargin
        error('GPS:compareCSConversion:figNumTwice', ...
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
if flag_check_inputs
    % Is it one of the six conversions?
    if ~any(strcmp(convertMode,{'enu2lla','enu2xyz','lla2enu','lla2xyz','xyz2enu','xyz2lla'}))
        error('GPS:compareCSConversion:badMode', ...
            'convertMode must be one of enu2lla, enu2xyz, lla2enu, lla2xyz, xyz2enu or xyz2lla.');
    end
end

% One point per row (3 x N is turned, with a warning). Done also when the
% checks are off, since the answer depends on it
pathInput = fcn_GPS_arrangePoints(pathInput, 'fcn_GPS_compareCSConversion');

% The points are checked here once, then not again for every point below
if flag_check_inputs && startsWith(convertMode,'lla')
    fcn_GPS_checkLimitsLLA(pathInput, 'fcn_GPS_compareCSConversion');
elseif flag_check_inputs && startsWith(convertMode,'xyz')
    fcn_GPS_checkColumnsXYZ(pathInput, 'fcn_GPS_compareCSConversion');
end
warningState = [warning('off','GPS:points:outsideLimits'); ...
    warning('off','GPS:points:maybeColumns'); ...
    warning('off','GPS:points:outputIsNx3')];
restoreWarning = onCleanup(@() warning(warningState));

% Does user want the figures?
flag_do_plots = (0==flag_max_speed);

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

numPoints = size(pathInput,1);
resultAg1 = zeros(numPoints,3);
resultAg3 = zeros(numPoints,3);
referenceLatitude  = referenceLLA(1);
referenceLongitude = referenceLLA(2);
referenceAltitude  = referenceLLA(3);

switch convertMode
    case 'lla2xyz'
        for ith_point = 1:numPoints
            resultAg1(ith_point,:) = GPSObject.WGSLLA2XYZ(pathInput(ith_point,1), pathInput(ith_point,2), pathInput(ith_point,3));
        end
        resultAg2 = fcn_GPS_lla2xyz(pathInput);
        resultAg3 = lla2ecef(pathInput);

    case 'lla2enu'
        resultAg1 = GPSObject.WGSLLA2ENU(pathInput(:,1), pathInput(:,2), pathInput(:,3), ...
            referenceLatitude, referenceLongitude, referenceAltitude);
        resultAg2 = fcn_GPS_lla2enu(pathInput, referenceLLA);
        resultAg3 = lla2enu(pathInput, referenceLLA, 'ellipsoid');

    case 'enu2xyz'
        resultAg1 = GPSObject.ENU2WGSXYZ(pathInput, referenceLatitude, referenceLongitude, referenceAltitude);
        resultAg2 = fcn_GPS_enu2xyz(pathInput, referenceLLA);
        wgs84 = wgs84Ellipsoid('meter');
        for ith_point = 1:numPoints
            [resultAg3(ith_point,1), resultAg3(ith_point,2), resultAg3(ith_point,3)] = ...
                enu2ecef(pathInput(ith_point,1), pathInput(ith_point,2), pathInput(ith_point,3), ...
                referenceLatitude, referenceLongitude, referenceAltitude, wgs84);
        end

    case 'enu2lla'
        resultAg1 = GPSObject.ENU2WGSLLA(pathInput, referenceLatitude, referenceLongitude, referenceAltitude);
        resultAg2 = fcn_GPS_enu2lla(pathInput, referenceLLA);
        resultAg3 = enu2lla(pathInput, referenceLLA, 'ellipsoid');

    case 'xyz2enu'
        resultAg1 = GPSObject.WGSXYZ2ENU(pathInput, referenceLatitude, referenceLongitude, referenceAltitude);
        resultAg2 = fcn_GPS_xyz2enu(pathInput, referenceLLA);
        wgs84 = wgs84Ellipsoid('meter');
        for ith_point = 1:numPoints
            [resultAg3(ith_point,1), resultAg3(ith_point,2), resultAg3(ith_point,3)] = ...
                ecef2enu(pathInput(ith_point,1), pathInput(ith_point,2), pathInput(ith_point,3), ...
                referenceLatitude, referenceLongitude, referenceAltitude, wgs84);
        end

    case 'xyz2lla'
        resultAg1 = GPSObject.WGSXYZ2LLA(pathInput);
        resultAg2 = fcn_GPS_xyz2lla(pathInput);
        resultAg3 = ecef2lla(pathInput);
end

% Put everything into an output structure
pathResult.Ag1 = resultAg1;
pathResult.Ag2 = resultAg2;
pathResult.Ag3 = resultAg3;
pathResult.diffAg13 = resultAg1 - resultAg3;
pathResult.diffAg23 = resultAg2 - resultAg3;
pathResult.diffAg12 = resultAg1 - resultAg2;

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

    % One figure for each pair of ways
    pairNames = {'GPS class and MATLAB built-in', 'Standalone and MATLAB built-in', 'GPS class and Standalone'};
    pairDifferences = {pathResult.diffAg13, pathResult.diffAg23, pathResult.diffAg12};

    for ith_pair = 1:length(pairNames)
        thisDifference = pairDifferences{ith_pair};
        thisLabel      = ['Difference between ' pairNames{ith_pair}];
        thisFileName   = [convertMode '-' thisLabel];

        if endsWith(convertMode,'2lla')
            % Latitude and longitude are in degrees; altitude is in meters,
            % so it is only in the second figure
            fcn_INTERNAL_saveHistogram(thisDifference(:,1:2), [thisLabel ' [deg]'], thisFileName);
            fcn_INTERNAL_saveHistogram(fcn_INTERNAL_convertToMeters(thisDifference, resultAg3(:,1)), ...
                [thisLabel ' [m]'], [thisFileName '-In meters equivalent']);
        else
            fcn_INTERNAL_saveHistogram(thisDifference, [thisLabel ' [m]'], thisFileName);
        end
    end
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_convertToMeters
function differenceInMeters = fcn_INTERNAL_convertToMeters(differenceLLA, latitude)
% Turns differences in [degrees degrees meters] into meters
metersPerDegree    = 111111; % along a meridian: 10,000 km from equator to pole, over 90 degrees
differenceInMeters = [differenceLLA(:,1) * metersPerDegree, ...
                      differenceLLA(:,2) * metersPerDegree .* cosd(latitude), ... % shorter away from the equator
                      differenceLLA(:,3)];                                        % already in meters
end % Ends fcn_INTERNAL_convertToMeters

%% fcn_INTERNAL_saveHistogram
function fcn_INTERNAL_saveHistogram(values, labelWithUnit, fileName)
% Draws one histogram and saves it as a PNG file in the current folder
figHandle  = figure();
axesHandle = axes('Parent',figHandle);
histogram(axesHandle, values);
xlabel(axesHandle, labelWithUnit);
ylabel(axesHandle, 'Number of values');
fcn_GPS_setFigureFormat(figHandle);
print(figHandle, fileName, '-dpng');
end % Ends fcn_INTERNAL_saveHistogram
