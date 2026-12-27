function fcn_setFigureFormat
% fcn_setFigureFormat
% DEPRECATED: the old name of fcn_GPS_setFigureFormat. It does the same to the
% current figure, and gives a warning that says what to change in your code. It
% will be removed in a later release.
%
% FORMAT:
%
%       fcn_setFigureFormat
%
% INPUTS and OUTPUTS: (none)
%
% DEPENDENCIES: fcn_GPS_setFigureFormat
%
% EXAMPLES: see the script: script_test_fcn_setFigureFormat

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Wrote the code, to keep the old name working. The input checks and
%   % debugging (MATLABFLAG_GPS_FLAG_CHECK_INPUTS and
%   % MATLABFLAG_GPS_FLAG_DO_DEBUG) are in fcn_GPS_setFigureFormat
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved to Functions/DEPRECATED

% TO-DO:
% - (none)

warning('GPS:oldName:setFigureFormat', ...
    ['fcn_setFigureFormat has a new name: fcn_GPS_setFigureFormat. ' ...
    'To fix this, write fcn_GPS_setFigureFormat in its place in your code.']);
fcn_GPS_setFigureFormat;

end % Ends fcn_setFigureFormat
