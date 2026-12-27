% script_test_fcn_GPS_enu2lla.m
% Tests fcn_GPS_enu2lla
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%   2021_01_14:
%       -- wrote the code
%   2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
%       -- every case now checks its result with assert

%% Set up the workspace
close all

%% DEMO case 10001: two points, with a plot
figNum = 10001;
path_ENU = [-44915.4256, -30226.1806, -226.4526;...
             0, 0, 0];                         % east, north, up (m)
reference_LLA = [40.7934, -77.8600, 351.7392]; % latitude (deg), longitude (deg), altitude (m)
path_LLA = fcn_GPS_enu2lla(path_ENU, reference_LLA, figNum);
expected_LLA = [40.52, -78.39, 355; 40.7934, -77.8600, 351.7392];
assert(max(abs(path_LLA(:,1:2) - expected_LLA(:,1:2)), [], 'all') < 1e-8) % degrees
assert(max(abs(path_LLA(:,3) - expected_LLA(:,3))) < 1e-3)                % meters
assert(~isempty(findall(groot, 'Type', 'figure', 'Number', figNum)))

%% DEMO case 10002: many points, with a plot
figNum = 10002;
path_ENU = readmatrix('sample_path_ENU_data.csv');
reference_LLA = [40.7934, -77.8600, 351.7392];
path_LLA = fcn_GPS_enu2lla(path_ENU, reference_LLA, figNum);
assert(isequal(size(path_LLA), size(path_ENU)))
path_ENU_back = fcn_GPS_lla2enu(path_LLA, reference_LLA); % the way back must give the start
assert(max(abs(path_ENU_back - path_ENU), [], 'all') < 1e-5) % meters
assert(~isempty(findall(groot, 'Type', 'figure', 'Number', figNum)))

%% TEST case 20001: three points straight up from the reference
path_LLA = fcn_GPS_enu2lla([0 0 0; 0 0 5; 0 0 100], [40 -77 300]);
assert(max(abs(path_LLA - [40 -77 300; 40 -77 305; 40 -77 400]), [], 'all') < 1e-6)

%% TEST case 20002: bad inputs give an error that says why
fcn_INTERNAL_checkError(@() fcn_GPS_enu2lla([1 2 NaN], [40 -77 300]), 'must be a path type');  % NaN
fcn_INTERNAL_checkError(@() fcn_GPS_enu2lla([1 2 3], [100 -77 300]), 'out of range');          % reference latitude

%% Fast Mode Tests
% (none: there is no fast mode here)

%% BUG cases
% (none yet)

%% Fail conditions
if 1==0
    % (none here: wrong inputs are tested above, in TEST cases)
end

%% Functions follow
function fcn_INTERNAL_checkError(function_to_call, expected_words)
% Passes only if the call gives an error whose message has the expected words
message = '';
try
    function_to_call();
catch ME
    message = ME.message;
end
assert(contains(message, expected_words), 'Expected an error with "%s", got "%s"', expected_words, message);
end % Ends fcn_INTERNAL_checkError

