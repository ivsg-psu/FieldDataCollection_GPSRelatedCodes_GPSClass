% script_test_fcn_compareCSConversion.m
% Tests fcn_compareCSConversion, the old name of fcn_GPS_compareCSConversion
% (deprecated: to be removed in a later release)
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Wrote the script
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved to Functions/DEPRECATED

% TO-DO:
% - (none)

%% Set up the workspace
close all

%% TEST case 20001: the old name gives the same answer, and a warning with the fix
reference_LLA = [40.8623031194444, -77.8362636138889, 333.817];
gps_object    = GPS(reference_LLA(1), reference_LLA(2), reference_LLA(3));
path_ENU      = [0 0 0; 100 200 3; -500 40 10; 7 8 9];
lastwarn('');
old_result = fcn_compareCSConversion('enu2xyz', path_ENU, reference_LLA, gps_object, -1);
[warning_text, warning_ID] = lastwarn;
new_result = fcn_GPS_compareCSConversion('enu2xyz', path_ENU, reference_LLA, gps_object, -1);
assert(isequal(old_result, new_result))
assert(strcmp(warning_ID, 'GPS:oldName:compareCSConversion'))
assert(contains(warning_text, 'write fcn_GPS_compareCSConversion in its place'))

%% Fast Mode Tests
% (none: there is no fast mode here)

%% BUG cases
% (none yet)

%% Fail conditions
if 1==0
    % (none here: wrong inputs are tested above, in TEST cases)
end

