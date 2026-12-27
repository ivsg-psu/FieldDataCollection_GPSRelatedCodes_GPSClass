% script_test_fcn_GPS_checkLimitsLLA.m
% Tests fcn_GPS_checkLimitsLLA, and that the conversions which take LLA
% points use it. (The same limits for the class: script_test_GPS.)
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Wrote the script

% TO-DO:
% - (none)

%% Set up the workspace
close all

%% DEMO case 10001: a point at 20 km altitude brings a warning, not an error
pointsLLA = [40.86 -77.83 350; 40.87 -77.84 20000]; % latitude (deg), longitude (deg), altitude (m)
fcn_GPS_checkLimitsLLA(pointsLLA, 'your function'); % the name is for the warning
[~,warningID] = lastwarn;
assert(strcmp(warningID,'GPS:points:outsideLimits'))

%% TEST case 20001: each limit from both sides
% latitude, longitude, altitude, and whether it must warn
cases = {
     90       0      0    false;   90.001    0       0    true;
    -90       0      0    false;  -90.001    0       0    true;
      0     180      0    false;    0      180.001   0    true;
      0    -180      0    false;    0     -180.001   0    true;
      0       0  15000    false;    0        0   15000.1  true;
      0       0   -500    false;    0        0    -500.1  true};
for ithCase = 1:size(cases,1)
    lastwarn('','');
    fcn_GPS_checkLimitsLLA([cases{ithCase,1:3}], 'test');
    [~,warningID] = lastwarn;
    assert(strcmp(warningID,'GPS:points:outsideLimits') == cases{ithCase,4}, 'Case %d', ithCase)
end

%% TEST case 20002: the warning says which value, and, for 3 x 3, that the points may be in columns
lastwarn('','');
fcn_GPS_checkLimitsLLA([40 -77 350; 40 -77 16000], 'test');
warningText = lastwarn;
assert(contains(warningText,'altitude') && ~contains(warningText,'latitude') && ~contains(warningText,'columns'))
lastwarn('','');
fcn_GPS_checkLimitsLLA([40 -77 350; 40 -77 16000; 40 -77 350], 'test');
assert(contains(lastwarn,'columns'))

%% TEST case 20003: the conversions warn once, and their answer stays right
referenceLLA = [40 -77 300];
highPoint    = [40 -77 20000e3]; % the height of a GPS satellite (m)
for convert = {@(points) fcn_GPS_lla2xyz(points), @(points) fcn_GPS_lla2enu(points, referenceLLA)}
    lastwarn('','');
    printed = evalc('result = convert{1}(highPoint);');
    [~,warningID] = lastwarn;
    assert(strcmp(warningID,'GPS:points:outsideLimits'))
    assert(isscalar(strfind(printed,'Warning')))
end
assert(max(abs(result - [0 0 20000e3-300])) < 1e-5) % straight up from the base station

% From ENU or XYZ to LLA there is no limit: nothing to warn about
lastwarn('','');
backLLA = fcn_GPS_xyz2lla(fcn_GPS_enu2xyz([0 0 20000e3-300], referenceLLA));
[~,warningID] = lastwarn;
assert(isempty(warningID))
assert(abs(backLLA(3) - 20000e3) < 1e-5)

%% TEST case 20004: three LLA points in columns stop with an error that says so
threeLLA = [40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370];
message = '';
try
    fcn_GPS_lla2xyz(threeLLA');
catch ME
    message = ME.message;
end
assert(contains(message,'out of range') && contains(message,'columns'))

%% Fast Mode Tests
% (none: there is no fast mode here)

%% BUG cases
% (none yet)

%% Fail conditions
if 1==0
    % (none here: this function gives warnings, never errors)
end
