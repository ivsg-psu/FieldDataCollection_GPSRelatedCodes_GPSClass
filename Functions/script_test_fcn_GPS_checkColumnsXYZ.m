% script_test_fcn_GPS_checkColumnsXYZ.m
% Tests fcn_GPS_checkColumnsXYZ, and that the conversions which take XYZ
% points use it. (The same check in the class: script_test_GPS.)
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

%% DEMO case 10001: three XYZ points given one per column bring a warning
pointsLLA = [40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370]; % latitude (deg), longitude (deg), altitude (m)
pointsXYZ = fcn_GPS_lla2xyz(pointsLLA);                             % X, Y, Z (m), one point per row
fcn_GPS_checkColumnsXYZ(pointsXYZ', 'your function');               % one per column; the name is for the warning
[~,warningID] = lastwarn;
assert(strcmp(warningID,'GPS:points:maybeColumns'))

%% TEST case 20001: all over the Earth, columns warn and rows do not
for latitude = [-89 -60 -20 0 20 40 60 89]
    for longitude = [-170 -100 -77 0 10 80 120 179]
        for altitude = [-500 0 15000]
            inRows = fcn_GPS_lla2xyz(ones(3,1)*[latitude longitude altitude] + [0 0 0; 0.001 0.001 0; -0.001 0.002 0]);
            lastwarn('','');
            fcn_GPS_checkColumnsXYZ(inRows, 'test');
            [~,warningID] = lastwarn;
            assert(isempty(warningID), 'Rows warned at latitude %g, longitude %g', latitude, longitude)
            printed = evalc('fcn_GPS_checkColumnsXYZ(inRows'', ''test'');'); %#ok<NASGU>
            [~,warningID] = lastwarn;
            assert(strcmp(warningID,'GPS:points:maybeColumns'), 'Columns did not warn at latitude %g, longitude %g', latitude, longitude)
        end
    end
end

%% TEST case 20002: what the check misses, as its header says
% 1: where |X|, |Y| and |Z| are nearly equal, rows and columns look alike
inRows = fcn_GPS_lla2xyz([35.446 135.000 100; 35.447 135.001 100; 35.445 134.999 100]); % in Japan
lastwarn('','');
fcn_GPS_checkColumnsXYZ(inRows', 'test');
[~,warningID] = lastwarn;
assert(isempty(warningID))
% but 50 km away it works again
inRows = fcn_GPS_lla2xyz([35.446 135.550 100; 35.447 135.551 100; 35.445 135.549 100]);
fcn_GPS_checkColumnsXYZ(inRows', 'test');
[~,warningID] = lastwarn;
assert(strcmp(warningID,'GPS:points:maybeColumns'))
% 2: points far above the ground
lastwarn('','');
satellites = [26600e3 0 0; 0 26600e3 1e6; 1e6 0 26600e3];
fcn_GPS_checkColumnsXYZ(satellites', 'test');
[~,warningID] = lastwarn;
assert(isempty(warningID))

%% TEST case 20003: other sizes are left alone
lastwarn('','');
fcn_GPS_checkColumnsXYZ([6378137 0 0], 'test');
fcn_GPS_checkColumnsXYZ([6378137 0 0; 0 6378137 0], 'test');
[~,warningID] = lastwarn;
assert(isempty(warningID))

%% TEST case 20004: the two conversions that take XYZ use the check
pointsXYZ = fcn_GPS_lla2xyz([40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370]);
for convert = {@(points) fcn_GPS_xyz2lla(points), @(points) fcn_GPS_xyz2enu(points, [40.7934, -77.8600, 351.7392])}
    lastwarn('','');
    convert{1}(pointsXYZ);
    [~,warningID] = lastwarn;
    assert(isempty(warningID))
    convert{1}(pointsXYZ');
    [~,warningID] = lastwarn;
    assert(strcmp(warningID,'GPS:points:maybeColumns'))
end

%% Fast Mode Tests
% (none: there is no fast mode here)

%% BUG cases
% (none yet)

%% Fail conditions
if 1==0
    % (none here: this function gives warnings, never errors)
end
