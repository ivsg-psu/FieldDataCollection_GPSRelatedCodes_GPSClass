% script_test_fcn_GPS_checkLimitsLLA.m
% Tests fcn_GPS_checkLimitsLLA, and that the conversions which take LLA
% points use it. (The same limits for the class: script_test_GPS.)
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Wrote the script
% - Layout of IVSG template v1.10: section banners, figure numbers, titles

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

%% DEMO case: a point at 20 km altitude brings a warning, not an error
figNum = 10001;
titleString = 'DEMO case: a point at 20 km altitude brings a warning, not an error';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

pointsLLA = [40.86 -77.83 350; 40.87 -77.84 20000]; % latitude (deg), longitude (deg), altitude (m)
% The call, exactly as you would type it:
fcn_GPS_checkLimitsLLA(pointsLLA, 'your function'); % the name is for the warning
[~,warningID] = lastwarn;

% For automatic testing only: check the results
assert(strcmp(warningID,'GPS:points:outsideLimits'))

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

%% TEST case: altitude, a warning, from both sides of each limit
figNum = 20001;
titleString = 'TEST case: altitude, a warning, from both sides of each limit';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

for altitudeAndWarns = [15000 15000.1 -500 -500.1; 0 1 0 1]
    lastwarn('','');
    fcn_GPS_checkLimitsLLA([40 -77 altitudeAndWarns(1)], 'test');
    [~,warningID] = lastwarn;
    assert(strcmp(warningID,'GPS:points:outsideLimits') == altitudeAndWarns(2), 'Altitude %g', altitudeAndWarns(1))
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: latitude and longitude, an error, from both sides of each limit
figNum = 20002;
titleString = 'TEST case: latitude and longitude, an error, from both sides of each limit';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the messages say what to do
figNum = 20003;
titleString = 'TEST case: the messages say what to do';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the conversions warn once, and their answer stays right
figNum = 20004;
titleString = 'TEST case: the conversions warn once, and their answer stays right';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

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

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the conversions give the same help in their errors
figNum = 20005;
titleString = 'TEST case: the conversions give the same help in their errors';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

threeLLA = [40.80 -77.85 350; 40.81 -77.86 360; 40.82 -77.87 370];
message = fcn_INTERNAL_errorOf(@() fcn_GPS_lla2xyz(threeLLA'));
assert(contains(message,'out of range') && contains(message,'columns'))
message = fcn_INTERNAL_errorOf(@() fcn_GPS_lla2enu([40 282.16 350], [40 -77 300]));
assert(contains(message,'out of range') && contains(message,'subtract 360'))
message = fcn_INTERNAL_errorOf(@() fcn_GPS_enu2lla([1 2 3], [40 282.16 350]));
assert(contains(message,'out of range') && contains(message,'subtract 360'))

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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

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
