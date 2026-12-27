function fcn_GPS_checkLimitsLLA(points, callerName)
% fcn_GPS_checkLimitsLLA
% Warns if any point is outside these limits:
%       latitude   -90 to    90 degrees
%       longitude -180 to   180 degrees
%       altitude  -500 to 15000 meters
% It gives one warning for all points, and never an error. For exactly three
% points, the warning adds that they may have been given in columns.
%
% FORMAT:
%
%       fcn_GPS_checkLimitsLLA(points, callerName)
%
% INPUTS:
%
%      points: an N x 3 matrix, one point per row:
%      [latitude longitude altitude], in degrees, degrees and meters
%
%      callerName: the name of the calling function, for the warning
%
% OUTPUTS:
%
%      (none)
%
% The warning is GPS:points:outsideLimits. To switch it off, for example for
% satellites:
%       warning('off','GPS:points:outsideLimits')
%
% DEPENDENCIES:
%
%      GPS (the class, in this folder, which holds the limits)
%
% EXAMPLES:
%
%       See the script: script_test_fcn_GPS_checkLimitsLLA
%
% This function was written on 2026_12_27 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Wrote the code. Its callers skip it when
%   % MATLABFLAG_GPS_FLAG_CHECK_INPUTS is 0; it has no debug mode, so it
%   % does not read MATLABFLAG_GPS_FLAG_DO_DEBUG

% TO-DO:
% - (none)

GPS.checkLimitsLLA(points, callerName);

end % Ends fcn_GPS_checkLimitsLLA
