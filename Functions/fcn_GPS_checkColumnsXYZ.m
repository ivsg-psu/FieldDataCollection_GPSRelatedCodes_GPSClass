function fcn_GPS_checkColumnsXYZ(points, callerName)
% fcn_GPS_checkColumnsXYZ
% Warns if three XYZ points (earth-centered, also called ECEF) seem to be
% given one per column, where this library reads one per row.
%
% How it works: near the ground, a point is 6356 to 6394 km from the Earth's
% center. If the three columns are at that distance and the three rows are
% not, the points are in columns.
%
% WHAT IT MISSES (then there is no warning, and the answer is wrong):
%   * places where |X|, |Y| and |Z| are nearly equal, so that rows and
%     columns look alike: within about 20 km of latitude 35.45 or -35.45
%     degrees and longitude 45, 135, -45 or -135 degrees. One of these
%     places is on land in Japan, and one in Iraq
%   * points that are not near the ground: altitude below about -500 m or
%     above about 15000 m, such as satellites
%   * points in ENU: there is no such check for them
% So always give one point per row.
%
% FORMAT:
%
%       fcn_GPS_checkColumnsXYZ(points, callerName)
%
% INPUTS:
%
%      points: an N x 3 matrix, one point per row: [X Y Z], in meters. Only
%      a 3 x 3 input is checked.
%
%      callerName: the name of the calling function, for the warning
%
% OUTPUTS:
%
%      (none)
%
% The warning is GPS:points:maybeColumns. To switch it off:
%       warning('off','GPS:points:maybeColumns')
%
% DEPENDENCIES:
%
%      GPS (the class, in this folder, which holds the check)
%
% EXAMPLES:
%
%       See the script: script_test_fcn_GPS_checkColumnsXYZ
%
% This function was written on 2026_12_27 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Wrote the code. Its callers skip it when
%   % MATLABFLAG_GPS_FLAG_CHECK_INPUTS is 0; it has no debug mode, so it
%   % does not read MATLABFLAG_GPS_FLAG_DO_DEBUG
% - Added the section titles of the template that were missing

% TO-DO:
% - (none)


% Declare the inputs. Both are required. There is no FigNum option: this
% function draws nothing, and is itself a check
arguments
    points
    callerName
end

%% Debugging and Input checks
% (none: this function has no debug mode)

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
% (none: this function is itself a check; sizes other than 3 x 3 are left alone)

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

GPS.checkColumnsXYZ(points, callerName);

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
% (none: this function draws nothing)

end % Ends main function
