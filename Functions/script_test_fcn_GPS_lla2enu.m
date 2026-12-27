% script_test_fcn_GPS_lla2enu.m
% Tests fcn_GPS_lla2enu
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
path_LLA = [40.7934, -77.8600, 351.7392;...
            40.52, -78.39, 355];               % latitude (deg), longitude (deg), altitude (m)
reference_LLA = [40.7934, -77.8600, 351.7392];
path_ENU = fcn_GPS_lla2enu(path_LLA, reference_LLA, figNum);
assert(max(abs(path_ENU - [0 0 0; -44915.4256, -30226.1806, -226.4526]), [], 'all') < 1e-3) % meters
assert(~isempty(findall(groot, 'Type', 'figure', 'Number', figNum)))

%% DEMO case 10002: many points, with a plot
figNum = 10002;
path_LLA = readmatrix('sample_path_LLA_data.csv');
reference_LLA = [40.7934, -77.8600, 351.7392];
path_ENU = fcn_GPS_lla2enu(path_LLA, reference_LLA, figNum);
assert(isequal(size(path_ENU), size(path_LLA)))
path_LLA_back = fcn_GPS_enu2lla(path_ENU, reference_LLA); % the way back must give the start
assert(max(abs(path_LLA_back(:,1:2) - path_LLA(:,1:2)), [], 'all') < 1e-10) % degrees
assert(max(abs(path_LLA_back(:,3) - path_LLA(:,3))) < 1e-6)                 % meters
assert(~isempty(findall(groot, 'Type', 'figure', 'Number', figNum)))

%% TEST case 20001: three points straight up from the reference
path_ENU = fcn_GPS_lla2enu([40 -77 300; 40 -77 305; 40 -77 400], [40 -77 300]);
assert(max(abs(path_ENU - [0 0 0; 0 0 5; 0 0 100]), [], 'all') < 1e-6)

%% TEST case 20002: bad inputs give an error that says why
fcn_INTERNAL_checkError(@() fcn_GPS_lla2enu([40 -77 NaN], [40 -77 300]), 'must be a path type'); % NaN
fcn_INTERNAL_checkError(@() fcn_GPS_lla2enu([100 -77 300], [40 -77 300]), 'out of range');       % latitude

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

