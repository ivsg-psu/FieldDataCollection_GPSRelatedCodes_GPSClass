% script_test_fcn_GPS_checkInputsToFunctions.m
% Tests fcn_GPS_checkInputsToFunctions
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

%% DEMO case: a good path gives no error
figNum = 10001;
titleString = 'DEMO case: a good path gives no error';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

pathLLA = [40.7934, -77.8600, 351.7392; 40.52, -78.39, 355]; % latitude (deg), longitude (deg), altitude (m)
% The call, exactly as you would type it:
fcn_GPS_checkInputsToFunctions(pathLLA, 'path_LLA');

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

%% TEST case: good inputs of every type give no error
figNum = 20001;
titleString = 'TEST case: good inputs of every type give no error';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

pathExample  = [1 2 3; 4 5 6];
pointExample = [1 2 3];
for typeName = {'path_LLA','path_ECEF','path_ENU'}
    fcn_GPS_checkInputsToFunctions(pathExample, typeName{1});
end
for typeName = {'point_LLA','point_ECEF','point_ENU'}
    fcn_GPS_checkInputsToFunctions(pointExample, typeName{1});
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: bad inputs of every type give an error that says why
figNum = 20002;
titleString = 'TEST case: bad inputs of every type give an error that says why';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

for typeName = {'path_LLA','path_ECEF','path_ENU'}
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([1 2], typeName{1}), 'must be a path type');        % two columns
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([1 2 NaN], typeName{1}), 'must be a path type');    % NaN
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions('abc', typeName{1}), 'must be a path type');        % text
end
for typeName = {'point_LLA','point_ECEF','point_ENU'}
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([1 2 3; 4 5 6], typeName{1}), 'must be a point type'); % two points
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([1 2 NaN], typeName{1}), 'must be a point type');      % NaN
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: latitude and longitude outside their limits
figNum = 20003;
titleString = 'TEST case: latitude and longitude outside their limits';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

for typeName = {'path_LLA','point_LLA'}
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([ 91    0 0], typeName{1}), 'out of range');
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([-91    0 0], typeName{1}), 'out of range');
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([  0  181 0], typeName{1}), 'out of range');
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([  0 -181 0], typeName{1}), 'out of range');
    fcn_GPS_checkInputsToFunctions([90 180 0], typeName{1}); % the limits themselves are fine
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

function fcn_INTERNAL_checkError(functionToCall, expectedWords)
% Passes only if the call gives an error whose message has the expected words
message = '';
try
    functionToCall();
catch ME
    message = ME.message;
end
assert(contains(message, expectedWords), 'Expected an error with "%s", got "%s"', expectedWords, message);
end % Ends fcn_INTERNAL_checkError
