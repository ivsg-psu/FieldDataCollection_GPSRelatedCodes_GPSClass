% script_test_fcn_GPS_lla2xyz.m
% Tests fcn_GPS_lla2xyz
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

%% DEMO case 10001: basic call
path_LLA = [40.7934, -77.8600, 351.7392]; % latitude (deg), longitude (deg), altitude (m)
path_XYZ = fcn_GPS_lla2xyz(path_LLA);
fprintf(1, 'INPUT:  Point in Geodetic coordinate system is ( %.4f, %.4f, %.4f ) \n', path_LLA)
fprintf(1, 'OUTPUT: Point in ECEF coordinate system is ( %.4f, %.4f, %.4f ) \n', path_XYZ)
assert(max(abs(path_XYZ - [1016990.6723, -4727731.8284, 4145310.3562])) < 1e-3)

%% DEMO case 10002: two points, with a plot
figNum = 10002;
path_LLA = [40.7934, -77.8600, 351.7392;...
            40.52, -78.39, 355];
path_XYZ = fcn_GPS_lla2xyz(path_LLA, figNum);
expected_XYZ = [1016990.6723, -4727731.8284, 4145310.3562;...
                977196.6307, -4756316.1339, 4122279.0630];
assert(max(abs(path_XYZ - expected_XYZ), [], 'all') < 1e-3)
assert(~isempty(findall(groot, 'Type', 'figure', 'Number', figNum)))

%% DEMO case 10003: many points, with a plot
figNum = 10003;
path_LLA = readmatrix('sample_path_LLA_data.csv');
path_XYZ = fcn_GPS_lla2xyz(path_LLA, figNum);
assert(isequal(size(path_XYZ), size(path_LLA)))
path_LLA_back = fcn_GPS_xyz2lla(path_XYZ); % the way back must give the start
assert(max(abs(path_LLA_back(:,1:2) - path_LLA(:,1:2)), [], 'all') < 1e-10) % degrees
assert(max(abs(path_LLA_back(:,3) - path_LLA(:,3))) < 1e-6)                 % meters
assert(~isempty(findall(groot, 'Type', 'figure', 'Number', figNum)))

%% TEST case 20001: points whose answer is known from geometry
earth_radius       = 6378137;                           % WGS84, at the equator (m)
earth_polar_radius = earth_radius*(1 - 1/298.257223563); % WGS84, at the pole (m)
path_XYZ = fcn_GPS_lla2xyz([0 0 0; 0 90 0; 90 0 0; 0 0 100]);
expected_XYZ = [earth_radius 0 0; 0 earth_radius 0; 0 0 earth_polar_radius; earth_radius+100 0 0];
assert(max(abs(path_XYZ - expected_XYZ), [], 'all') < 1e-6)

%% TEST case 20002: bad inputs give an error that says why
fcn_INTERNAL_checkError(@() fcn_GPS_lla2xyz([40.7934, -77.8600, NaN]), 'must be a path type');       % NaN
fcn_INTERNAL_checkError(@() fcn_GPS_lla2xyz([40.7934, -77.8600, 'a']), 'must be a path type');       % text
fcn_INTERNAL_checkError(@() fcn_GPS_lla2xyz([40.7934, -77.8600]), 'must be a path type');            % two columns
fcn_INTERNAL_checkError(@() fcn_GPS_lla2xyz([100.7934, -77.8600, 351.7392]), 'out of range');        % latitude
fcn_INTERNAL_checkError(@() fcn_GPS_lla2xyz([40.7934, -187.8600, 351.7392]), 'out of range');        % longitude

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

