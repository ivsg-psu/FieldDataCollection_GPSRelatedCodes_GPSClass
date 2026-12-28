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
% - Layout of IVSG template v1.10: section banners, figure numbers, titles
% - Added the section "Functions follow", empty here
% - Tests that the old property names are errors, and what happens to an
%   % object from a file saved with them

% TO-DO:
% - (none)

%% Set up the workspace
close all

%% Code demos start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 1
%
% Each DEMO case is written to be copied: the call is on its own line,
% exactly as a person would type it, with a comment explaining each input.
% Anything only the test needs is marked "For automatic testing only".
% Checks that need captured output (evalc) or hidden setup go in the TEST
% cases below, never here.

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: LLA to ENU and back, one point
figNum = 10001;
titleString = 'DEMO case: LLA to ENU and back, one point';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

gpsObject = GPS(40.7934, -77.8600, 351.7392); % base station: latitude (deg), longitude (deg), altitude (m)
% The call, exactly as you would type it:
pointENU  = gpsObject.WGSLLA2ENU(40.7934, -77.8600, 361.7392); % a point 10 m above the base station
pointLLA  = gpsObject.ENU2WGSLLA(pointENU);


% For automatic testing only: check the results
% Check variable types
assert(isnumeric(pointENU));

% Check variable sizes and values
assert(isequal(size(pointENU), [1 3]))
assert(isequal(size(pointLLA), [1 3]))
assert(max(abs(pointENU - [0 0 10])) < 1e-6)                 % meters
assert(max(abs(pointLLA(1:2) - [40.7934, -77.8600])) < 1e-10) % degrees
assert(abs(pointLLA(3) - 361.7392) < 1e-6)                   % meters

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Check assertions for basic path operations and function testing
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                              _   _                 
%      /\                     | | (_)                
%     /  \   ___ ___  ___ _ __| |_ _  ___  _ __  ___ 
%    / /\ \ / __/ __|/ _ \ '__| __| |/ _ \| '_ \/ __|
%   / ____ \\__ \__ \  __/ |  | |_| | (_) | | | \__ \
%  /_/    \_\___/___/\___|_|   \__|_|\___/|_| |_|___/
%                                                    
%                                                    
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Assertions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: WGSLLA2XYZ, points whose answer is known from geometry
figNum = 20001;
titleString = 'TEST case: WGSLLA2XYZ, points whose answer is known from geometry';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

gpsObject = GPS(0, 0, 0);
earthRadius      = 6378137;                               % WGS84, at the equator (m)
earthPolarRadius = earthRadius*(1 - 1/298.257223563);     % WGS84, at the pole (m)
assert(max(abs(gpsObject.WGSLLA2XYZ( 0,  0, 0) - [earthRadius 0 0])) < 1e-6)
assert(max(abs(gpsObject.WGSLLA2XYZ( 0, 90, 0) - [0 earthRadius 0])) < 1e-6)
assert(max(abs(gpsObject.WGSLLA2XYZ(90,  0, 0) - [0 0 earthPolarRadius])) < 1e-6)
assert(isequal(size(gpsObject.WGSLLA2XYZ(90, 0, 0)), [1 3])) % one point is one row

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: WGSXYZ2LLA, points whose answer is known from geometry
figNum = 20002;
titleString = 'TEST case: WGSXYZ2LLA, points whose answer is known from geometry';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

gpsObject = GPS(0, 0, 0);
earthRadius      = 6378137;                               % WGS84, at the equator (m)
earthPolarRadius = earthRadius*(1 - 1/298.257223563);     % WGS84, at the pole (m)
assert(max(abs(gpsObject.WGSXYZ2LLA([earthRadius+100, 0, 0])      - [ 0  0 100])) < 1e-6)
assert(max(abs(gpsObject.WGSXYZ2LLA([0, earthRadius, 0])          - [ 0 90   0])) < 1e-6)
assert(max(abs(gpsObject.WGSXYZ2LLA([0, 0, earthPolarRadius+50])  - [90  0  50])) < 1e-6)
assert(isequal(size(gpsObject.WGSXYZ2LLA([earthRadius, 0, 0])), [1 3])) % one point is one row

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: at latitude 0 and longitude 0, up is X, east is Y, north is Z
figNum = 20003;
titleString = 'TEST case: at latitude 0 and longitude 0, up is X, east is Y, north is Z';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

gpsObject = GPS(0, 0, 0);
earthRadius = 6378137; % WGS84, at the equator (m)
assert(max(abs(gpsObject.WGSXYZ2ENU([earthRadius+3, 1, 2]) - [1 2 3])) < 1e-6)
assert(max(abs(gpsObject.ENU2WGSXYZ([1 2 3]) - [earthRadius+3 1 2])) < 1e-6)

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the class agrees with the standalone functions on the sample path
figNum = 20004;
titleString = 'TEST case: the class agrees with the standalone functions on the sample path';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

referenceLLA = [40.8623031194444, -77.8362636138889, 333.817];
gpsObject    = GPS(referenceLLA(1), referenceLLA(2), referenceLLA(3));
pathLLA      = readmatrix('sample_path_LLA_data.csv');
pathENU      = gpsObject.WGSLLA2ENU(pathLLA(:,1), pathLLA(:,2), pathLLA(:,3));
assert(isequal(size(pathENU), size(pathLLA)))
assert(max(abs(pathENU - fcn_GPS_lla2enu(pathLLA, referenceLLA)), [], 'all') < 1e-6)
pathLLABack  = gpsObject.ENU2WGSLLA(pathENU);
assert(max(abs(pathLLABack(:,1:2) - pathLLA(:,1:2)), [], 'all') < 1e-10) % degrees
assert(max(abs(pathLLABack(:,3)   - pathLLA(:,3))) < 1e-6)               % meters

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: a path given on its side (3 x N) is turned to N x 3
figNum = 20005;
titleString = 'TEST case: a path given on its side (3 x N) is turned to N x 3';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

pathENU     = [0 0 0; 100 200 3; -500 40 10; 7 8 9];
gpsObject   = GPS(40.7934, -77.8600, 351.7392);
expectedLLA = gpsObject.ENU2WGSLLA(pathENU);
actualLLA   = gpsObject.ENU2WGSLLA(pathENU');
assert(isequal(size(actualLLA), [4 3]))
assert(isequal(actualLLA, expectedLLA))
assert(isequal(gpsObject.ENU2WGSLLA(pathENU(2,:)'), expectedLLA(2,:))) % one point as a column

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: WGSXYZ2LLA always finishes, also where no exact answer exists
figNum = 20006;
titleString = 'TEST case: WGSXYZ2LLA always finishes, also where no exact answer exists';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: what one method gives, the next one takes, for 1 to 4 points
figNum = 20007;
titleString = 'TEST case: what one method gives, the next one takes, for 1 to 4 points';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: every method follows the layout rule, for 1 to 4 points
figNum = 20008;
titleString = 'TEST case: every method follows the layout rule, for 1 to 4 points';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: WGSLLA2ENU, whose points come as three lists
figNum = 20009;
titleString = 'TEST case: WGSLLA2ENU, whose points come as three lists';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: LLA limits, from both sides, and one warning per call
figNum = 20010;
titleString = 'TEST case: LLA limits, from both sides, and one warning per call';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: latitudes and longitudes out of range stop with an error, everywhere
figNum = 20011;
titleString = 'TEST case: latitudes and longitudes out of range stop with an error, everywhere';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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
gpsObject.referenceLongitude = 282.16;
message = '';
try
    gpsObject.ENU2WGSLLA([1 2 3]);
catch ME
    message = ME.message;
end
assert(contains(message,'subtract 360'))

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the message about the new output layout comes once per session
figNum = 20013;
titleString = 'TEST case: the message about the new output layout comes once per session';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: three XYZ points in columns bring a warning
figNum = 20014;
titleString = 'TEST case: three XYZ points in columns bring a warning';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: a base station outside the limits brings a warning
figNum = 20012;
titleString = 'TEST case: a base station outside the limits brings a warning';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the old property names are errors that name the property
figNum = 20015;
titleString = 'TEST case: the old property names are errors that name the property';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Reading and setting, one object and an object in a list
for oldName = {'reference_latitude','reference_longitude','reference_altitude','A_EARTH','NAV_E2'}
    for ithUse = 1:4
        gpsObject = GPS(40, -77, 300);
        twoObjects = [GPS(40, -77, 300), GPS(41, -78, 310)];
        message = '';
        try
            switch ithUse
                case 1, value = gpsObject.(oldName{1});
                case 2, gpsObject.(oldName{1}) = 5;
                case 3, value = twoObjects(2).(oldName{1});
                case 4, twoObjects(2).(oldName{1}) = 5;
            end
        catch ME
            message = ME.message;
        end
        assert(contains(message, oldName{1}), 'Use %d of %s was accepted', ithUse, oldName{1})
    end
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: an object keeps its base station when it is saved and loaded
figNum = 20016;
titleString = 'TEST case: an object keeps its base station when it is saved and loaded';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

gpsObject = GPS(10, 20, 30);
fileName  = [tempname '.mat'];
save(fileName, 'gpsObject');
lastwarn('','');
loaded = load(fileName);
[~,warningID] = lastwarn;
delete(fileName); % the temporary file made above
assert(isempty(warningID))
assert(isequal(loaded.gpsObject.ENU2WGSLLA([1 2 3]), gpsObject.ENU2WGSLLA([1 2 3])))
assert(isequal([loaded.gpsObject.referenceLatitude, loaded.gpsObject.referenceLongitude, loaded.gpsObject.referenceAltitude], [10 20 30]))

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: an object from a file with the old names warns, and gives NaN
figNum = 20017;
titleString = 'TEST case: an object from a file with the old names warns, and gives NaN';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% The file was saved with the class as it was before the names changed, with
% base station (10, 20, 30). Without loadobj it came back, silently, with the
% default base station
lastwarn('','');
loaded = load('sample_GPSObject_oldPropertyNames.mat');
[~,warningID] = lastwarn;
assert(strcmp(warningID,'GPS:loadobj:oldNames'))
assert(isnan(loaded.gpsObject.referenceLatitude))
assert(all(isnan(loaded.gpsObject.ENU2WGSLLA([1 2 3]))))
assert(all(isnan(loaded.gpsObject.ENU2WGSXYZ([1 2 3]))))
assert(all(isnan(loaded.gpsObject.WGSLLA2ENU(40, -77, 300))))
assert(all(isnan(loaded.gpsObject.WGSXYZ2ENU([6378137 0 0]))))

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Fast Mode Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 8

close all;
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

% (none: there is no fast mode here)

%% BUG cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% All bug case figures start with the number 9

% close all;

%% BUG case: ENU2WGSLLA turned exactly three correct points on their side
figNum = 90001;
titleString = 'BUG case: ENU2WGSLLA turned exactly three correct points on their side';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% BUG case: WGSXYZ2LLA never finished at satellite heights
figNum = 90002;
titleString = 'BUG case: WGSXYZ2LLA never finished at satellite heights';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Fail conditions
if 1==0
    % (none here: wrong inputs are tested above, in TEST cases)
end


%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% (none)
