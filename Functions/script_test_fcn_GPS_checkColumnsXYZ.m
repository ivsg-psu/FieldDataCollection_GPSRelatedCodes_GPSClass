% script_test_fcn_GPS_checkColumnsXYZ.m
% Tests fcn_GPS_checkColumnsXYZ, and that the conversions which take XYZ
% points use it. (The same check in the class: script_test_GPS.)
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

%% DEMO case: three XYZ points given one per column bring a warning
figNum = 10001;
titleString = 'DEMO case: three XYZ points given one per column bring a warning';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

pointsLLA = [40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370]; % latitude (deg), longitude (deg), altitude (m)
% The call, exactly as you would type it:
pointsXYZ = fcn_GPS_lla2xyz(pointsLLA);                             % X, Y, Z (m), one point per row
fcn_GPS_checkColumnsXYZ(pointsXYZ', 'your function');               % one per column; the name is for the warning
[~,warningID] = lastwarn;

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(pointsXYZ));

% Check variable sizes and values
assert(strcmp(warningID,'GPS:points:maybeColumns'))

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

%% TEST case: all over the Earth, columns warn and rows do not
figNum = 20001;
titleString = 'TEST case: all over the Earth, columns warn and rows do not';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

for latitude = [-89 -60 -20 0 20 40 60 89]
    for longitude = [-170 -100 -77 0 10 80 120 179]
        for altitude = [-500 0 15000]
            inRows = fcn_GPS_lla2xyz(ones(3,1)*[latitude longitude altitude] + [0 0 0; 0.001 0.001 0; -0.001 0.002 0]);
            lastwarn('','');
            fcn_GPS_checkColumnsXYZ(inRows, 'test');
            [~,warningID] = lastwarn;
            assert(isempty(warningID), 'Rows warned at latitude %g, longitude %g', latitude, longitude)
            printed = evalc('fcn_GPS_checkColumnsXYZ(inRows'', ''test'');');
            [~,warningID] = lastwarn;
            assert(strcmp(warningID,'GPS:points:maybeColumns'), 'Columns did not warn at latitude %g, longitude %g', latitude, longitude)
        end
    end
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: what the check misses, as its header says
figNum = 20002;
titleString = 'TEST case: what the check misses, as its header says';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: other sizes are left alone
figNum = 20003;
titleString = 'TEST case: other sizes are left alone';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

lastwarn('','');
fcn_GPS_checkColumnsXYZ([6378137 0 0], 'test');
fcn_GPS_checkColumnsXYZ([6378137 0 0; 0 6378137 0], 'test');
[~,warningID] = lastwarn;
assert(isempty(warningID))

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the two conversions that take XYZ use the check
figNum = 20004;
titleString = 'TEST case: the two conversions that take XYZ use the check';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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
    % (none here: this function gives warnings, never errors)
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
