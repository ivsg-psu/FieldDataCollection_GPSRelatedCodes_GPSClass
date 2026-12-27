function pathLLA = fcn_GPS_enu2lla(pathENU, referenceLLA, varargin)
% fcn_GPS_enu2lla
% Converts points from
% east, north and up from a base station (ENU) to
% latitude, longitude and altitude (LLA, also called geodetic).
% It does the same as the class GPS, in code of its own, so that each can
% test the other.
%
% FORMAT:
%
%       pathLLA = fcn_GPS_enu2lla(pathENU, referenceLLA, (figNum))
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
%     (OPTIONAL INPUTS)
%
%      figNum: a figure number to plot the points into, before and after.
%      Default is no plot.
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
%      fcn_GPS_enu2xyz
%      fcn_GPS_xyz2lla
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_GPS_enu2lla for a full
%       test suite.
%
% This function was written on 2021_01_14 by Satya Prasad
% Questions or comments? szm888@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%   2021_01_14:
%       - wrote the code
% 2021_01_25:
%       - Added function to check inputs
% 2021_01_28:
%       - For loop is removed as it is moved to fcn_GPS_xyz2lla.M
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

% TO-DO:
% - (none)


%% Debugging and Input checks

flag_do_debug = 0; % Flag to plot the results for debugging
flag_check_inputs = 1; % Flag to perform input checking
MATLABFLAG_GPS_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_GPS_FLAG_CHECK_INPUTS");
MATLABFLAG_GPS_FLAG_DO_DEBUG = getenv("MATLABFLAG_GPS_FLAG_DO_DEBUG");
if ~isempty(MATLABFLAG_GPS_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_GPS_FLAG_DO_DEBUG)
    flag_do_debug = str2double(MATLABFLAG_GPS_FLAG_DO_DEBUG);
    flag_check_inputs = str2double(MATLABFLAG_GPS_FLAG_CHECK_INPUTS);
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
    % Are there the right number of inputs?
    narginchk(2,3);
end

% One point per row (3 x N is turned, with a warning). Done also when the
% checks are off, since the answer depends on it
pathENU = fcn_GPS_arrangePoints(pathENU, 'fcn_GPS_enu2lla');
referenceLLA = fcn_GPS_arrangePoints(referenceLLA, 'fcn_GPS_enu2lla (base station)');

if flag_check_inputs
    fcn_GPS_checkInputsToFunctions(pathENU, 'path_ENU');
    fcn_GPS_checkInputsToFunctions(referenceLLA, 'point_LLA');
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if 3 == nargin
    figNum = varargin{1};
    flag_do_plots = 1;
elseif flag_do_debug
    figNum = []; % a new figure
    flag_do_plots = 1;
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

pointXYZ = fcn_GPS_enu2xyz(pathENU, referenceLLA); % ENU to ECEF transformation
pathLLA  = fcn_GPS_xyz2lla(pointXYZ); % ECEF to Geodetic transformation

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
