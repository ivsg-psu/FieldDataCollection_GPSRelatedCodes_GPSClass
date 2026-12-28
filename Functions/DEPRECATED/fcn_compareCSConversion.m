function pathResult = fcn_compareCSConversion(varargin)
% fcn_compareCSConversion
% DEPRECATED: the old name of fcn_GPS_compareCSConversion. It gives the same
% answer, and a warning that says what to change in your code. It will be
% removed in a later release.
%
% FORMAT:
%
%       pathResult = fcn_compareCSConversion(convertMode,pathInput,referenceLLA,GPSObject)
%
% INPUTS and OUTPUTS: see fcn_GPS_compareCSConversion
%
% DEPENDENCIES: fcn_GPS_compareCSConversion
%
% EXAMPLES: see the script: script_test_fcn_compareCSConversion

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Wrote the code, to keep the old name working. The input checks and
%   % debugging (MATLABFLAG_GPS_FLAG_CHECK_INPUTS and
%   % MATLABFLAG_GPS_FLAG_DO_DEBUG) are in fcn_GPS_compareCSConversion
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved to Functions/DEPRECATED

% TO-DO:
% - (none)

warning('GPS:oldName:compareCSConversion', ...
    ['fcn_compareCSConversion has a new name: fcn_GPS_compareCSConversion. ' ...
    'To fix this, write fcn_GPS_compareCSConversion in its place in your code; the inputs and outputs are the same.']);
pathResult = fcn_GPS_compareCSConversion(varargin{:});

end % Ends fcn_compareCSConversion
