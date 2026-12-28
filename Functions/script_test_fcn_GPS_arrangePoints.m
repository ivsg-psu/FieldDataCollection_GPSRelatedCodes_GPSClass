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
% - Layout of IVSG template v1.10: section banners, figure numbers, titles
% - Added the section "Functions follow", empty here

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

%% DEMO case: two points given one per column are turned, with a warning
figNum = 10001;
titleString = 'DEMO case: two points given one per column are turned, with a warning';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

pointsInColumns = [1 4; 2 5; 3 6];                                % 3 x 2: one point per column
% The call, exactly as you would type it:
points = fcn_GPS_arrangePoints(pointsInColumns, 'your function'); % the name is for the warning

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(points));

% Check variable sizes and values
assert(isequal(points, [1 2 3; 4 5 6]))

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

%% TEST case: 1 to 4 points, in rows and in columns
figNum = 20001;
titleString = 'TEST case: 1 to 4 points, in rows and in columns';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: all six conversions follow the rule, for 1 to 4 points
figNum = 20002;
titleString = 'TEST case: all six conversions follow the rule, for 1 to 4 points';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: a base station given as a column works, with the warning
figNum = 20003;
titleString = 'TEST case: a base station given as a column works, with the warning';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

lastwarn('','');
fromColumn = fcn_GPS_enu2lla([1 2 3], [40.7934; -77.8600; 351.7392]);
[~,warningID] = lastwarn;
assert(strcmp(warningID,'GPS:points:notNx3'))
assert(isequal(fromColumn, fcn_GPS_enu2lla([1 2 3], [40.7934, -77.8600, 351.7392])))

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the warning can be switched off
figNum = 20004;
titleString = 'TEST case: the warning can be switched off';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

previousState = warning('off','GPS:points:notNx3');
printed = evalc('fcn_GPS_arrangePoints([1; 2; 3],''test'');');
warning(previousState);
assert(~contains(printed,'Warning'))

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

%% BUG
% (none yet)

%% Fail conditions
if 1==0
    % (none here: a wrong size is left for the caller's own checks)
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
