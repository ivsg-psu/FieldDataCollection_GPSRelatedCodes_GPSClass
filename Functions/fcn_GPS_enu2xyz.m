function pathXYZ = fcn_GPS_enu2xyz(pathENU, referenceLLA, figNum, options)
% fcn_GPS_enu2xyz
% Converts points from
% east, north and up from a base station (ENU) to
% earth-centered XYZ (also called ECEF).
% It does the same as the class GPS, in code of its own, so that each can
% test the other.
%
% FORMAT:
%
%       pathXYZ = fcn_GPS_enu2xyz(pathENU, referenceLLA, (FigNum=figNum))
%
%      The older form, with figNum as the last input and no name, is kept so
%      that existing code goes on working. It will be removed in a later
%      release: write FigNum=figNum in new code.
%
% INPUTS:
%
%      pathENU: the points, an N x 3 matrix, ONE POINT PER ROW:
%      [east north up], in meters.
%      3 x N works too, with the warning GPS:points:notNx3. EXACTLY THREE
%      POINTS (3 x 3) are always read as one point per row: their size
%      cannot show a mistake.
%
%      referenceLLA: the base station, where east, north and up are
%      zero: [latitude longitude altitude], 1 x 3, in degrees, degrees and
%      meters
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
%      fcn_GPS_lla2xyz
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_GPS_enu2xyz for a full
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
    pathENU
    referenceLLA
    figNum = []         % the older form, kept for existing code
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end

%% Debugging and Input checks

% The figure number comes as FigNum=figNum or, in the older form, as the last
% input. (nargin counts only the inputs without a name.)
flagOlderForm = (3 == nargin);
if ~isempty(options.FigNum)
    if flagOlderForm
        error('GPS:enu2xyz:figNumTwice', ...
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
pathENU = fcn_GPS_arrangePoints(pathENU, 'fcn_GPS_enu2xyz');
referenceLLA = fcn_GPS_arrangePoints(referenceLLA, 'fcn_GPS_enu2xyz (base station)');

if flag_check_inputs
    fcn_GPS_checkInputsToFunctions(pathENU, 'path_ENU');
    fcn_GPS_checkInputsToFunctions(referenceLLA, 'point_LLA');
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed) && (~isempty(figNum) || flagOlderForm || flag_do_debug)
    flag_do_plots = 1; % if figNum is empty, into a new figure
end

% The conversions called below draw nothing; in fast mode they are fast too
figNumInside = [];
if flag_max_speed
    figNumInside = -1;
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
factorDeg2rad = pi/180; % multiplying factor to convert degrees into radians

% Transformation process
% Read input data into separate variables
referenceLatitude  = referenceLLA(1,1);
referenceLongitude = referenceLLA(1,2);

% Rotate the ENU vector to ECEF coordinate system
slat = sin(factorDeg2rad*referenceLatitude); % sine of latitude
clat = cos(factorDeg2rad*referenceLatitude); % cosine of latitude

slon = sin(factorDeg2rad*referenceLongitude); % sine of longitude
clon = cos(factorDeg2rad*referenceLongitude); % cosine of longitude

rotationMatrix = eye(3);
rotationMatrix(1,1) = -slon;
rotationMatrix(1,2) = -slat * clon;
rotationMatrix(1,3) = clat * clon;
rotationMatrix(2,1) = clon;
rotationMatrix(2,2) = -slat * slon;
rotationMatrix(2,3) = clat * slon;
rotationMatrix(3,2) = clat;
rotationMatrix(3,3) = slat;

diffXYZ = [ sum(rotationMatrix(1,:).*pathENU, 2), ...
            sum(rotationMatrix(2,:).*pathENU, 2), ...
            sum(rotationMatrix(3,:).*pathENU, 2) ];

referenceXYZ = fcn_GPS_lla2xyz(referenceLLA, FigNum=figNumInside); % Transform referenceLLA into ECEF coordinates
pathXYZ      = diffXYZ + referenceXYZ; % Shift the origin from reference to center of earth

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

    % Tile 1: North against East
    axesENU = nexttile(tiles,1);
    plot(axesENU, pathENU(:,1), pathENU(:,2));
    grid(axesENU,'on');
    axis(axesENU,'equal');
    title(axesENU,'Points in ENU');
    xlabel(axesENU,'East (m)');
    ylabel(axesENU,'North (m)');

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
