% script_test_GPS.m
% Tests the class GPS (GPS.m), without installing any library.
% Every case compares values with a known answer: a point whose answer is
% known from geometry, or the standalone fcn_GPS_ functions as a second
% source.
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_GPS
%   % * Wrote the script, with a case for the bug where ENU2WGSLLA turned
%   %   three correct points on their side, and one for the bug where
%   %   WGSXYZ2LLA never finished at satellite heights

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
assert(max(abs(gpsObject.WGSLLA2XYZ( 0,  0, 0) - [earthRadius 0 0])) < 1e-6)
assert(max(abs(gpsObject.WGSLLA2XYZ( 0, 90, 0) - [0 earthRadius 0])) < 1e-6)
assert(max(abs(gpsObject.WGSLLA2XYZ(90,  0, 0) - [0 0 earthPolarRadius])) < 1e-6)
assert(isequal(size(gpsObject.WGSLLA2XYZ(90, 0, 0)), [1 3])) % one point is one row

%% TEST case 20002: WGSXYZ2LLA, points whose answer is known from geometry
gpsObject = GPS(0, 0, 0);
earthRadius      = 6378137;                               % WGS84, at the equator (m)
earthPolarRadius = earthRadius*(1 - 1/298.257223563);     % WGS84, at the pole (m)
assert(max(abs(gpsObject.WGSXYZ2LLA([earthRadius+100, 0, 0])      - [ 0  0 100])) < 1e-6)
assert(max(abs(gpsObject.WGSXYZ2LLA([0, earthRadius, 0])          - [ 0 90   0])) < 1e-6)
assert(max(abs(gpsObject.WGSXYZ2LLA([0, 0, earthPolarRadius+50])  - [90  0  50])) < 1e-6)
assert(isequal(size(gpsObject.WGSXYZ2LLA([earthRadius, 0, 0])), [1 3])) % one point is one row

%% TEST case 20003: at latitude 0 and longitude 0, up is X, east is Y, north is Z
gpsObject = GPS(0, 0, 0);
earthRadius = 6378137; % WGS84, at the equator (m)
assert(max(abs(gpsObject.WGSXYZ2ENU([earthRadius+3, 1, 2]) - [1 2 3])) < 1e-6)
assert(max(abs(gpsObject.ENU2WGSXYZ([1 2 3]) - [earthRadius+3 1 2])) < 1e-6)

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

%% TEST case 20006: WGSXYZ2LLA always finishes, also where no exact answer exists
% So far away that a double cannot hold the position to a micrometer: each
% point must give the right direction, or an error that says why it cannot
gpsObject = GPS(0, 0, 0);
numAnswers = 0;
numErrors  = 0;
for ithPoint = 1:1000
    latitude = -89 + 178*ithPoint/1001;           % degrees
    distance = 10^(11 + mod(ithPoint, 7));        % meters
    try
        actualPoint = gpsObject.WGSXYZ2LLA(distance*[cosd(latitude), 0, sind(latitude)]);
        assert(abs(actualPoint(1) - latitude) < 1e-3, 'Wrong latitude: %g, not %g', actualPoint(1), latitude)
        numAnswers = numAnswers + 1;
    catch ME
        if ~strcmp(ME.identifier, 'GPS:WGSXYZ2LLA:didNotSettle')
            rethrow(ME)
        end
        numErrors = numErrors + 1;
    end
end
fprintf(1, 'Very far points: %d answers, %d errors that say why.\n', numAnswers, numErrors);

%% TEST case 20007: what one method gives, the next one takes, for 1 to 4 points
fourLLA   = [40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370; 40.83 -77.88 380];
gpsObject = GPS(40.7934, -77.8600, 351.7392);
gpsObject.WGSXYZ2ENU([6378137 0 0]); % so that the message about the new output layout is behind us
for numPoints = 1:4
    LLA = fourLLA(1:numPoints,:);
    lastwarn('','');
    ENU     = gpsObject.WGSLLA2ENU(LLA(:,1), LLA(:,2), LLA(:,3));
    XYZ     = gpsObject.ENU2WGSXYZ(ENU);
    ENUBack = gpsObject.WGSXYZ2ENU(XYZ);
    LLABack = [gpsObject.WGSXYZ2LLA(XYZ); gpsObject.ENU2WGSLLA(ENUBack)];
    [~,warningID] = lastwarn;
    assert(isempty(warningID))
    assert(max(abs(LLABack(:,1:2) - [LLA(:,1:2); LLA(:,1:2)]), [], 'all') < 1e-10) % degrees
    assert(max(abs(LLABack(:,3)   - [LLA(:,3);   LLA(:,3)])) < 1e-6)               % meters
end
onePoint = gpsObject.WGSXYZ2LLA(gpsObject.WGSLLA2XYZ(40.80, -77.85, 350));
assert(max(abs(onePoint - fourLLA(1,:))) < 1e-6)

%% TEST case 20008: every method follows the layout rule, for 1 to 4 points
% Points are N x 3, one per row. 3 x N still works, with a warning. 3 x 3 is
% always read as one point per row.
gpsObject = GPS(40.7934, -77.8600, 351.7392);
fourLLA = [40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370; 40.83 -77.88 380];
fourXYZ = fcn_GPS_lla2xyz(fourLLA);
fourENU = fcn_GPS_lla2enu(fourLLA, [40.7934, -77.8600, 351.7392]);
gpsObject.WGSXYZ2ENU(fourXYZ(1,:)); % so that the message about the new output layout is behind us
% The method, its input, and the right answer
methodsToTest = {
    @(points) gpsObject.ENU2WGSLLA(points), fourENU, fourLLA;
    @(points) gpsObject.ENU2WGSXYZ(points), fourENU, fourXYZ;
    @(points) gpsObject.WGSXYZ2ENU(points), fourXYZ, fourENU;
    @(points) gpsObject.WGSXYZ2LLA(points), fourXYZ, fourLLA};
for ithMethod = 1:size(methodsToTest,1)
    convert = methodsToTest{ithMethod,1};
    for numPoints = 1:4
        inRows   = methodsToTest{ithMethod,2}(1:numPoints,:);
        expected = methodsToTest{ithMethod,3}(1:numPoints,:);
        lastwarn('','');
        actual = convert(inRows);
        [~,warningID] = lastwarn;
        assert(isempty(warningID), 'Method %d, %d points in rows: warning %s', ithMethod, numPoints, warningID)
        assert(isequal(size(actual), size(expected)))
        assert(max(abs(actual - expected),[],'all') < 1e-6, 'Method %d, %d points: wrong answer', ithMethod, numPoints)
        if 3~=numPoints
            lastwarn('','');
            assert(isequal(convert(inRows'), actual)) % the same answer, in the same layout
            [~,warningID] = lastwarn;
            assert(strcmp(warningID,'GPS:points:notNx3'))
        end
    end
end

%% TEST case 20009: WGSLLA2ENU, whose points come as three lists
gpsObject = GPS(40.7934, -77.8600, 351.7392);
fourLLA = [40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370; 40.83 -77.88 380];
for numPoints = 1:4
    LLA = fourLLA(1:numPoints,:);
    lastwarn('','');
    actual = gpsObject.WGSLLA2ENU(LLA(:,1), LLA(:,2), LLA(:,3)); % columns: one point per row
    [~,warningID] = lastwarn;
    assert(isempty(warningID))
    assert(max(abs(actual - fcn_GPS_lla2enu(LLA, [40.7934, -77.8600, 351.7392])),[],'all') < 1e-6)
    if numPoints>1
        lastwarn('','');
        assert(isequal(gpsObject.WGSLLA2ENU(LLA(:,1)', LLA(:,2)', LLA(:,3)'), actual))
        [~,warningID] = lastwarn;
        assert(strcmp(warningID,'GPS:points:notNx3'))
    end
end

%% TEST case 20010: LLA limits, from both sides, and one warning per call
gpsObject = GPS(40, -77, 300);
inside  = [90 0 0; -90 0 0; 0 180 0; 0 -180 0; 0 0 15000; 0 0 -500];
outside = [0 0 15000.1; 0 0 -500.1]; % altitude only: latitude and longitude are errors
for ithPoint = 1:size(inside,1)
    lastwarn('','');
    gpsObject.WGSLLA2XYZ(inside(ithPoint,1), inside(ithPoint,2), inside(ithPoint,3));
    gpsObject.WGSLLA2ENU(inside(ithPoint,1), inside(ithPoint,2), inside(ithPoint,3));
    [~,warningID] = lastwarn;
    assert(isempty(warningID), 'Point %d is inside the limits', ithPoint)
end
for ithPoint = 1:size(outside,1)
    lastwarn('','');
    gpsObject.WGSLLA2XYZ(outside(ithPoint,1), outside(ithPoint,2), outside(ithPoint,3));
    [~,warningID] = lastwarn;
    assert(strcmp(warningID,'GPS:points:outsideLimits'), 'Point %d is outside the limits', ithPoint)
end
printed = evalc('gpsObject.WGSLLA2ENU([40;40;40], [-77;-77;-77], [16000;17000;18000]);');
assert(isscalar(strfind(printed,'Warning'))) % one for the call, not one for each point

%% TEST case 20011: latitudes and longitudes out of range stop with an error, everywhere
gpsObject = GPS(40, -77, 300);
XYZ = fcn_GPS_lla2xyz([40 -77 300]);
for badPoint = {[90.001 0], [-90.001 0], [0 180.001], [0 -180.001], [40 282.16]}
    latitude  = badPoint{1}(1);
    longitude = badPoint{1}(2);
    calls = {
        @() gpsObject.WGSLLA2XYZ(latitude, longitude, 0);             % a point
        @() gpsObject.WGSLLA2ENU(latitude, longitude, 0);
        @() GPS(latitude, longitude, 0);                              % a base station
        @() gpsObject.WGSLLA2ENU(40, -77, 0, latitude, longitude, 0);
        @() gpsObject.WGSXYZ2ENU(XYZ, latitude, longitude, 0);
        @() gpsObject.ENU2WGSXYZ([1 2 3], latitude, longitude, 0);
        @() gpsObject.ENU2WGSLLA([1 2 3], latitude, longitude, 0)};
    for ithCall = 1:length(calls)
        message = '';
        try
            calls{ithCall}();
        catch ME
            message = ME.message;
        end
        assert(contains(message,'out of range'), 'Call %d accepted latitude %g, longitude %g', ithCall, latitude, longitude)
        assert(contains(message,'subtract 360') == (longitude > 180))
    end
end
% A base station changed in the object itself is checked at the next use
gpsObject.reference_longitude = 282.16;
message = '';
try
    gpsObject.ENU2WGSLLA([1 2 3]);
catch ME
    message = ME.message;
end
assert(contains(message,'subtract 360'))

%% TEST case 20013: the message about the new output layout comes once per session
gpsObject = GPS(40.7934, -77.8600, 351.7392);
GPS.tellOutputIsNx3('reset'); % as in a new MATLAB session
printed = evalc('for ith = 1:5, gpsObject.WGSXYZ2ENU([6378137 0 0]); gpsObject.ENU2WGSXYZ([1 2 3]); end');
assert(isscalar(strfind(printed,'Warning')))
[warningText,warningID] = lastwarn;
assert(strcmp(warningID,'GPS:points:outputIsNx3'))
assert(contains(warningText,'warning(''off'',''GPS:points:outputIsNx3'')'))
% Switched off, it says nothing, and does not count as said
GPS.tellOutputIsNx3('reset');
previousState = warning('off','GPS:points:outputIsNx3');
printed = evalc('gpsObject.WGSXYZ2ENU([6378137 0 0]);');
warning(previousState);
assert(~contains(printed,'Warning'))
printed = evalc('gpsObject.ENU2WGSXYZ([1 2 3]);');
assert(isscalar(strfind(printed,'Warning')))

%% TEST case 20014: three XYZ points in columns bring a warning
gpsObject = GPS(40.7934, -77.8600, 351.7392);
XYZ = fcn_GPS_lla2xyz([40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370]);
gpsObject.WGSXYZ2ENU(XYZ); % so that the message about the new output layout is behind us
for convert = {@(points) gpsObject.WGSXYZ2LLA(points), @(points) gpsObject.WGSXYZ2ENU(points)}
    lastwarn('','');
    convert{1}(XYZ);
    [~,warningID] = lastwarn;
    assert(isempty(warningID))
    convert{1}(XYZ');
    [~,warningID] = lastwarn;
    assert(strcmp(warningID,'GPS:points:maybeColumns'))
end

%% TEST case 20012: a base station outside the limits brings a warning
lastwarn('','');
gpsObject = GPS(40, -77, 20000);
[~,warningID] = lastwarn;
assert(strcmp(warningID,'GPS:points:outsideLimits'))
lastwarn('','');
gpsObject.ENU2WGSLLA([1 2 3]); % said once, when the object was made
[~,warningID] = lastwarn;
assert(isempty(warningID))
gpsObject.ENU2WGSLLA([1 2 3], 40, -77, 20000);
[~,warningID] = lastwarn;
assert(strcmp(warningID,'GPS:points:outsideLimits'))

%% Fast Mode Tests
% (none: there is no fast mode here)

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

%% BUG case: WGSXYZ2LLA never finished at satellite heights
% Up to the distance of the moon, at low, middle and high latitudes
gpsObject = GPS(0, 0, 0);
for heightInKm = [10 400 20000 36000 400000]
    for latitude = [0 1 40 75 90 -1 -40]
        expectedPoint = [latitude -77 heightInKm*1000];
        actualPoint   = gpsObject.WGSXYZ2LLA(fcn_GPS_lla2xyz([latitude, -77, heightInKm*1000]));
        assert(max(abs(actualPoint(1:2) - expectedPoint(1:2))) < 1e-9) % degrees
        assert(abs(actualPoint(3) - expectedPoint(3)) < 1e-5)          % meters
    end
end

%% Fail conditions
if 1==0
    % (none here: wrong inputs are tested above, in TEST cases)
end

