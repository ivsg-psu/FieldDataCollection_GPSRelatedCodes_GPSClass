function points = fcn_GPS_arrangePoints(points, callerName)
% fcn_GPS_arrangePoints
% Gives points as N x 3, one point per row, the layout of this library.
% Points given as 3 x N (one per column) are turned, with a warning.
% EXACTLY THREE POINTS (3 x 3) fit both layouts: they are left as they are,
% and read as one point per row. Their size cannot show a mistake.
%
% FORMAT:
%
%       points = fcn_GPS_arrangePoints(points, callerName)
%
% INPUTS:
%
%      points: an N x 3 or 3 x N matrix. Any other size is given back
%      unchanged, for the caller's own checks.
%
%      callerName: the name of the calling function, for the warning
%
% OUTPUTS:
%
%      points: N x 3, one point per row
%
% The warning is GPS:points:notNx3. To switch it off:
%       warning('off','GPS:points:notNx3')
%
% DEPENDENCIES:
%
%      GPS (the class, in this folder, which holds the rule)
%
% EXAMPLES:
%
%       See the script: script_test_fcn_GPS_arrangePoints
%
% This function was written on 2026_12_27 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Wrote the code. It has no debug mode and nothing to switch off, so it
%   % does not read MATLABFLAG_GPS_FLAG_CHECK_INPUTS or
%   % MATLABFLAG_GPS_FLAG_DO_DEBUG

% TO-DO:
% - (none)


% Declare the inputs. Both are required. There is no FigNum option: this
% function draws nothing, and is itself a check
arguments
    points
    callerName
end

%%%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%   __  __       _
%%  |  \/  |     (_)
%%  | \  / | __ _ _ _ __
%%  | |\/| |/ _` | | '_ \
%%  | |  | | (_| | | | | |
%%  |_|  |_|\__,_|_|_| |_|
%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

points = GPS.arrangePoints(points, callerName);

end % Ends main function
