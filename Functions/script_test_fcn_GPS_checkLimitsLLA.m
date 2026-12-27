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

%% TEST case 20001: altitude, a warning, from both sides of each limit
for altitudeAndWarns = [15000 15000.1 -500 -500.1; 0 1 0 1]
    lastwarn('','');
    fcn_GPS_checkLimitsLLA([40 -77 altitudeAndWarns(1)], 'test');
    [~,warningID] = lastwarn;
    assert(strcmp(warningID,'GPS:points:outsideLimits') == altitudeAndWarns(2), 'Altitude %g', altitudeAndWarns(1))
end

%% TEST case 20002: latitude and longitude, an error, from both sides of each limit
for good = {[90 0 0],[-90 0 0],[0 180 0],[0 -180 0]}
    lastwarn('','');
    fcn_GPS_checkLimitsLLA(good{1}, 'test');
    [~,warningID] = lastwarn;
    assert(isempty(warningID))
end
for bad = {[90.001 0 0],[-90.001 0 0],[0 180.001 0],[0 -180.001 0]}
    [message, errorID] = fcn_INTERNAL_errorOf(@() fcn_GPS_checkLimitsLLA(bad{1}, 'test'));
    assert(strcmp(errorID,'GPS:points:outOfRange'))
    assert(contains(message,'out of range'))
end

%% TEST case 20003: the messages say what to do
message = fcn_INTERNAL_errorOf(@() fcn_GPS_checkLimitsLLA([40 282.16 350], 'test'));
assert(contains(message,'subtract 360') && ~contains(message,'columns'))
message = fcn_INTERNAL_errorOf(@() fcn_GPS_checkLimitsLLA([40 361 350], 'test'));
assert(~contains(message,'subtract 360')) % not a longitude of 180 to 360
message = fcn_INTERNAL_errorOf(@() fcn_GPS_checkLimitsLLA([100 0 0], 'test'));
assert(contains(message,'latitude') && ~contains(message,'subtract 360'))
message = fcn_INTERNAL_errorOf(@() fcn_GPS_checkLimitsLLA([40.80 40.81 40.82; -77.85 -77.86 -77.87; 350 360 370], 'test'));
assert(contains(message,'columns'))
lastwarn('','');
fcn_GPS_checkLimitsLLA([40 -77 350; 40 -77 16000; 40 -77 350], 'test');
assert(contains(lastwarn,'columns'))

%% TEST case 20004: the conversions warn once, and their answer stays right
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

%% TEST case 20005: the conversions give the same help in their errors
threeLLA = [40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370];
message = fcn_INTERNAL_errorOf(@() fcn_GPS_lla2xyz(threeLLA'));
assert(contains(message,'out of range') && contains(message,'columns'))
message = fcn_INTERNAL_errorOf(@() fcn_GPS_lla2enu([40 282.16 350], [40 -77 300]));
assert(contains(message,'out of range') && contains(message,'subtract 360'))
message = fcn_INTERNAL_errorOf(@() fcn_GPS_enu2lla([1 2 3], [40 282.16 350]));
assert(contains(message,'out of range') && contains(message,'subtract 360'))

%% Fast Mode Tests
% (none: there is no fast mode here)

%% BUG cases
% (none yet)

%% Fail conditions
if 1==0
    % (none here: wrong inputs are tested above, in TEST cases)
end

%% Functions follow
function [message, errorID] = fcn_INTERNAL_errorOf(functionToCall)
% The message and the ID of the error a call gives, '' if it gives none
message = '';
errorID = '';
try
    functionToCall();
catch ME
    message = ME.message;
    errorID = ME.identifier;
end
end % Ends fcn_INTERNAL_errorOf
