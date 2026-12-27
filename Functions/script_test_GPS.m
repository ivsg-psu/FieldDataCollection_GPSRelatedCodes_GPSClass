% script_test_GPS.m
% Tests the class GPS (GPS.m), without installing any library.
% Every case compares values with a known answer: a point whose answer is
% known from geometry, or the standalone fcn_GPS_ functions as a second
% source.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_GPS
%   % * Wrote the script, with a case for the bug where ENU2WGSLLA turned
%   %   three correct points on their side

% TO-DO:
% - (none)

%% Set up the workspace
close all

%% Demo cases
% DEMO figures start with 1; the class does not plot, so no figure opens

%% DEMO case 10001: LLA to ENU and back, one point
gpsObject = GPS(40.7934, -77.8600, 351.7392); % base station: latitude (deg), longitude (deg), altitude (m)
pointENU  = gpsObject.WGSLLA2ENU(40.7934, -77.8600, 361.7392); % a point 10 m above the base station
pointLLA  = gpsObject.ENU2WGSLLA(pointENU);

assert(isequal(size(pointENU), [1 3]))
assert(isequal(size(pointLLA), [1 3]))
assert(max(abs(pointENU - [0 0 10])) < 1e-6)                 % meters
assert(max(abs(pointLLA(1:2) - [40.7934, -77.8600])) < 1e-10) % degrees
assert(abs(pointLLA(3) - 361.7392) < 1e-6)                   % meters

%% Test cases
% TEST cases start with 2

%% TEST case 20001: WGSLLA2XYZ, points whose answer is known from geometry
gpsObject = GPS(0, 0, 0);
earthRadius      = 6378137;                               % WGS84, at the equator (m)
earthPolarRadius = earthRadius*(1 - 1/298.257223563);     % WGS84, at the pole (m)
assert(max(abs(gpsObject.WGSLLA2XYZ( 0,  0, 0) - [earthRadius; 0; 0])) < 1e-6)
assert(max(abs(gpsObject.WGSLLA2XYZ( 0, 90, 0) - [0; earthRadius; 0])) < 1e-6)
assert(max(abs(gpsObject.WGSLLA2XYZ(90,  0, 0) - [0; 0; earthPolarRadius])) < 1e-6)

%% TEST case 20002: WGSXYZ2LLA, points whose answer is known from geometry
gpsObject = GPS(0, 0, 0);
assert(max(abs(gpsObject.WGSXYZ2LLA([earthRadius+100, 0, 0])      - [ 0;  0; 100])) < 1e-6)
assert(max(abs(gpsObject.WGSXYZ2LLA([0, earthRadius, 0])          - [ 0; 90;   0])) < 1e-6)
assert(max(abs(gpsObject.WGSXYZ2LLA([0, 0, earthPolarRadius+50])  - [90;  0;  50])) < 1e-6)

%% TEST case 20003: at latitude 0 and longitude 0, up is X, east is Y, north is Z
gpsObject = GPS(0, 0, 0);
assert(max(abs(gpsObject.WGSXYZ2ENU([earthRadius+3, 1, 2]) - [1; 2; 3])) < 1e-6)
assert(max(abs(gpsObject.ENU2WGSXYZ([1 2 3]) - [earthRadius+3; 1; 2])) < 1e-6)

%% TEST case 20004: the class agrees with the standalone functions on the sample path
referenceLLA = [40.8623031194444, -77.8362636138889, 333.817];
gpsObject    = GPS(referenceLLA(1), referenceLLA(2), referenceLLA(3));
pathLLA      = readmatrix('sample_path_LLA_data.csv');
pathENU      = gpsObject.WGSLLA2ENU(pathLLA(:,1), pathLLA(:,2), pathLLA(:,3));
assert(isequal(size(pathENU), size(pathLLA)))
assert(max(abs(pathENU - fcn_GPS_lla2enu(pathLLA, referenceLLA)), [], 'all') < 1e-6)
pathLLABack  = gpsObject.ENU2WGSLLA(pathENU);
assert(max(abs(pathLLABack(:,1:2) - pathLLA(:,1:2)), [], 'all') < 1e-10) % degrees
assert(max(abs(pathLLABack(:,3)   - pathLLA(:,3))) < 1e-6)               % meters

%% TEST case 20005: a path given on its side (3 x N) is turned to N x 3
pathENU     = [0 0 0; 100 200 3; -500 40 10; 7 8 9];
gpsObject   = GPS(40.7934, -77.8600, 351.7392);
expectedLLA = gpsObject.ENU2WGSLLA(pathENU);
actualLLA   = gpsObject.ENU2WGSLLA(pathENU');
assert(isequal(size(actualLLA), [4 3]))
assert(isequal(actualLLA, expectedLLA))
assert(isequal(gpsObject.ENU2WGSLLA(pathENU(2,:)'), expectedLLA(2,:))) % one point as a column

%% BUG cases

%% BUG case: ENU2WGSLLA turned exactly three correct points on their side
% Three points in one call must give the same answer as one point at a time.
% 3 x 3 input fits both shapes; the documented one, one point per row, wins.
pathENU     = [0 0 0; 100 200 3; -500 40 10]; % three points, one per row
gpsObject   = GPS(40.7934, -77.8600, 351.7392);
expectedLLA = [gpsObject.ENU2WGSLLA(pathENU(1,:)); ...
               gpsObject.ENU2WGSLLA(pathENU(2,:)); ...
               gpsObject.ENU2WGSLLA(pathENU(3,:))];
actualLLA   = gpsObject.ENU2WGSLLA(pathENU);
largestErrorDegrees = max(abs(actualLLA(:,1:2) - expectedLLA(:,1:2)), [], 'all');
fprintf(1, 'Three points in one call: largest difference from one at a time is %.3g degrees.\n', largestErrorDegrees);
assert(isequal(actualLLA, expectedLLA))
