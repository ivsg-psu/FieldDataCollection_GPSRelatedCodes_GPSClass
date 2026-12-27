function fcn_GPS_checkLimitsLLA(points, callerName)
% fcn_GPS_checkLimitsLLA
% Checks latitude, longitude and altitude:
%       latitude   -90 to    90 degrees: outside is an ERROR
%       longitude -180 to   180 degrees: outside is an ERROR
%       altitude  -500 to 15000 meters:  outside is a warning
% The message says what may be wrong: for a longitude of 180 to 360,
% subtract 360; exactly three points may have been given in columns.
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
% The error is GPS:points:outOfRange. The warning is
% GPS:points:outsideLimits, once for all points. To switch it off, for example for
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
