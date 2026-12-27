% script_test_fcn_GPS_arrangePoints.m
% Tests fcn_GPS_arrangePoints, and the rule it stands for in all the
% fcn_GPS_ conversions: points are N x 3, one per row; 3 x N still works,
% with a warning; 3 x 3 is always read as one point per row. (The same rule
% for the class: script_test_GPS.)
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

%% DEMO case 10001: two points given one per column are turned, with a warning
pointsInColumns = [1 4; 2 5; 3 6];                                % 3 x 2: one point per column
points = fcn_GPS_arrangePoints(pointsInColumns, 'your function'); % the name is for the warning
assert(isequal(points, [1 2 3; 4 5 6]))

%% TEST case 20001: 1 to 4 points, in rows and in columns
fourPoints = [1 2 3; 4 5 6; 7 8 9; 10 11 12];
for numPoints = 1:4
    inRows = fourPoints(1:numPoints,:);
    lastwarn('','');
    assert(isequal(fcn_GPS_arrangePoints(inRows,'test'), inRows))
    [~,warningID] = lastwarn;
    assert(isempty(warningID)) % N x 3 never warns

    lastwarn('','');
    arranged = fcn_GPS_arrangePoints(inRows','test');
    [warningText,warningID] = lastwarn;
    if 3==numPoints
        assert(isequal(arranged, inRows')) % read as it stands: one point per row
        assert(isempty(warningID))
    else
        assert(isequal(arranged, inRows))
        assert(strcmp(warningID,'GPS:points:notNx3'))
        assert(contains(warningText,'one point per row'))
    end
end

%% TEST case 20002: all six conversions follow the rule, for 1 to 4 points
referenceLLA = [40.7934, -77.8600, 351.7392];
fourLLA = [40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370; 40.83 -77.88 380];
fourXYZ = fcn_GPS_lla2xyz(fourLLA);
fourENU = fcn_GPS_lla2enu(fourLLA, referenceLLA);
conversions = {
    @(points) fcn_GPS_lla2xyz(points),               fourLLA, fourXYZ;
    @(points) fcn_GPS_lla2enu(points, referenceLLA), fourLLA, fourENU;
    @(points) fcn_GPS_xyz2lla(points),               fourXYZ, fourLLA;
    @(points) fcn_GPS_xyz2enu(points, referenceLLA), fourXYZ, fourENU;
    @(points) fcn_GPS_enu2xyz(points, referenceLLA), fourENU, fourXYZ;
    @(points) fcn_GPS_enu2lla(points, referenceLLA), fourENU, fourLLA};
for ithConversion = 1:size(conversions,1)
    convert = conversions{ithConversion,1};
    for numPoints = 1:4
        inRows   = conversions{ithConversion,2}(1:numPoints,:);
        expected = conversions{ithConversion,3}(1:numPoints,:);
        lastwarn('','');
        actual = convert(inRows);
        [~,warningID] = lastwarn;
        assert(isempty(warningID), 'Conversion %d, %d points in rows: warning %s', ithConversion, numPoints, warningID)
        assert(isequal(size(actual), [numPoints 3]))
        assert(max(abs(actual - expected),[],'all') < 1e-6)
        if 3~=numPoints
            lastwarn('','');
            assert(isequal(convert(inRows'), actual)) % the output is N x 3 for both
            [~,warningID] = lastwarn;
            assert(strcmp(warningID,'GPS:points:notNx3'))
        end
    end
end

%% TEST case 20003: a base station given as a column works, with the warning
lastwarn('','');
fromColumn = fcn_GPS_enu2lla([1 2 3], [40.7934; -77.8600; 351.7392]);
[~,warningID] = lastwarn;
assert(strcmp(warningID,'GPS:points:notNx3'))
assert(isequal(fromColumn, fcn_GPS_enu2lla([1 2 3], [40.7934, -77.8600, 351.7392])))

%% TEST case 20004: the warning can be switched off
previousState = warning('off','GPS:points:notNx3');
printed = evalc('fcn_GPS_arrangePoints([1; 2; 3],''test'');');
warning(previousState);
assert(~contains(printed,'Warning'))

%% Fast Mode Tests
% (none: there is no fast mode here)

%% BUG cases
% (none yet)

%% Fail conditions
if 1==0
    % (none here: a wrong size is left for the caller's own checks)
end
