% script_test_fcn_GPS_xyz2enu.m
% Tests fcn_GPS_xyz2enu
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%   2021_01_14:
%       -- wrote the code
%   2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
%       -- every case now checks its result with assert
%       -- the cases that must give an error no longer stop the script

%% Set up the workspace
close all

%% DEMO case 10001: basic call, the reference point itself
path_XYZ = [1016990.6723, -4727731.8284, 4145310.3562]; % X, Y, Z (m)
reference_LLA = [40.7934, -77.8600, 351.7392];          % latitude (deg), longitude (deg), altitude (m)
path_ENU = fcn_GPS_xyz2enu(path_XYZ, reference_LLA);
fprintf(1, 'INPUT:  Point in ECEF coordinate system is ( %.4f, %.4f, %.4f ) \n', path_XYZ)
fprintf(1, 'OUTPUT: Point in ENU coordinate system is ( %.4f, %.4f, %.4f ) \n', path_ENU)
assert(max(abs(path_ENU)) < 1e-3)

%% DEMO case 10002: two points, with a plot
figNum = 10002;
path_XYZ = [1016990.6723, -4727731.8284, 4145310.3562;...
             977196.6307, -4756316.1339, 4122279.0630];
reference_LLA = [40.7934, -77.8600, 351.7392];
path_ENU = fcn_GPS_xyz2enu(path_XYZ, reference_LLA, figNum);
assert(max(abs(path_ENU - [0 0 0; -44915.4256, -30226.1806, -226.4526]), [], 'all') < 1e-3)
assert(~isempty(findall(groot, 'Type', 'figure', 'Number', figNum)))

%% DEMO case 10003: many points, with a plot
figNum = 10003;
path_XYZ = readmatrix('sample_path_XYZ_data.csv');
reference_LLA = [40.7934, -77.8600, 351.7392];
path_ENU = fcn_GPS_xyz2enu(path_XYZ, reference_LLA, figNum);
assert(isequal(size(path_ENU), size(path_XYZ)))
path_XYZ_back = fcn_GPS_enu2xyz(path_ENU, reference_LLA); % the way back must give the start
assert(max(abs(path_XYZ_back - path_XYZ), [], 'all') < 1e-6) % meters
assert(~isempty(findall(groot, 'Type', 'figure', 'Number', figNum)))

%% TEST case 20001: at latitude 0 and longitude 0, up is X, east is Y, north is Z
earth_radius = 6378137; % WGS84, at the equator (m)
path_ENU = fcn_GPS_xyz2enu([earth_radius+3, 1, 2; earth_radius, 0, 0; earth_radius-5, 40, -7], [0 0 0]);
assert(max(abs(path_ENU - [1 2 3; 0 0 0; 40 -7 -5]), [], 'all') < 1e-6)

%% TEST case 20002: bad inputs give an error that says why
reference_LLA = [40.7934, -77.8600, 351.7392];
fcn_INTERNAL_checkError(@() fcn_GPS_xyz2enu([1016990.6723, -4727731.8284, NaN], reference_LLA), 'must be a path type'); % NaN
fcn_INTERNAL_checkError(@() fcn_GPS_xyz2enu([1016990.6723, -4727731.8284, 'a'], reference_LLA), 'must be a path type'); % text
fcn_INTERNAL_checkError(@() fcn_GPS_xyz2enu([1016990.6723, -4727731.8284], reference_LLA), 'must be a path type');      % two columns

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

