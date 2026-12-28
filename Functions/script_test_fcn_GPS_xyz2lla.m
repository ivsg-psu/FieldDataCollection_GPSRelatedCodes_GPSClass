% script_test_fcn_GPS_xyz2lla.m
% Tests fcn_GPS_xyz2lla
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%   2021_01_14:
%       -- wrote the code
%   2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
%       -- every case now checks its result with assert
%       -- the cases that must give an error no longer stop the script
% - Layout of IVSG template v1.10: section banners, figure numbers, titles
% - Tests of the two forms of the figure number, and of fast mode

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

%% DEMO case: basic call
figNum = 10001;
titleString = 'DEMO case: basic call';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

pathXYZ = [1016990.6723, -4727731.8284, 4145310.3562]; % X, Y, Z (m)
% The call, exactly as you would type it:
pathLLA = fcn_GPS_xyz2lla(pathXYZ);
fprintf(1, 'INPUT:  Point in ECEF coordinate system is ( %.4f, %.4f, %.4f ) \n', pathXYZ)
fprintf(1, 'OUTPUT: Point in Geodetic coordinate system is ( %.4f, %.4f, %.4f ) \n', pathLLA)

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(pathLLA));

% Check variable sizes and values
assert(max(abs(pathLLA(1:2) - [40.7934, -77.8600])) < 1e-8) % degrees
assert(abs(pathLLA(3) - 351.7392) < 1e-3)                  % meters

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% DEMO case: two points, with a plot
figNum = 10002;
titleString = 'DEMO case: two points, with a plot';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

pathXYZ = [1016990.6723, -4727731.8284, 4145310.3562;...
             977196.6307, -4756316.1339, 4122279.0630];
% The call, exactly as you would type it:
% (FigNum is the figure to plot into; leave it out for no plot)
pathLLA = fcn_GPS_xyz2lla(pathXYZ, FigNum=figNum);
expectedLLA = [40.7934, -77.8600, 351.7392;...
                40.52, -78.39, 355];

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(pathLLA));

% Check variable sizes and values
assert(max(abs(pathLLA(:,1:2) - expectedLLA(:,1:2)), [], 'all') < 1e-8) % degrees
assert(max(abs(pathLLA(:,3) - expectedLLA(:,3))) < 1e-3)                % meters

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

%% DEMO case: many points, with a plot
figNum = 10003;
titleString = 'DEMO case: many points, with a plot';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

pathXYZ = readmatrix('sample_path_XYZ_data.csv');
% The call, exactly as you would type it:
% (FigNum is the figure to plot into; leave it out for no plot)
pathLLA = fcn_GPS_xyz2lla(pathXYZ, FigNum=figNum);

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(pathLLA));

% Check variable sizes and values
assert(isequal(size(pathLLA), size(pathXYZ)))
pathXYZBack = fcn_GPS_lla2xyz(pathLLA); % the way back must give the start
assert(max(abs(pathXYZBack - pathXYZ), [], 'all') < 1e-5) % meters

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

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

%% TEST case: points whose answer is known from geometry
figNum = 20001;
titleString = 'TEST case: points whose answer is known from geometry';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

earthRadius       = 6378137;                           % WGS84, at the equator (m)
earthPolarRadius = earthRadius*(1 - 1/298.257223563); % WGS84, at the pole (m)
pathLLA = fcn_GPS_xyz2lla([earthRadius+100 0 0; 0 earthRadius 0; 0 0 earthPolarRadius+50]);
assert(max(abs(pathLLA - [0 0 100; 0 90 0; 90 0 50]), [], 'all') < 1e-6)

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: bad inputs give an error that says why
figNum = 20002;
titleString = 'TEST case: bad inputs give an error that says why';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

fcn_INTERNAL_checkError(@() fcn_GPS_xyz2lla([1016990.6723, -4727731.8284, NaN]), 'must be a path type'); % NaN
fcn_INTERNAL_checkError(@() fcn_GPS_xyz2lla([1016990.6723, -4727731.8284, 'a']), 'must be a path type'); % text
fcn_INTERNAL_checkError(@() fcn_GPS_xyz2lla([1016990.6723, -4727731.8284]), 'must be a path type');      % two columns
fcn_INTERNAL_checkError(@() fcn_GPS_xyz2lla([0 0 0]), 'center of the earth');

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: FigNum=figNum and the older form give the same result and plot
figNum = 20003;
titleString = 'TEST case: FigNum=figNum and the older form give the same result and plot';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

pathXYZ = [1018182 -4727017 4145214; 1018190 -4727010 4145220];
resultNoFigure = fcn_GPS_xyz2lla(pathXYZ);
resultOlderForm = fcn_GPS_xyz2lla(pathXYZ, figNum);
numPlotsOlderForm = numel(findall(figHandle,'Type','line'));
clf(figHandle);
resultWithName = fcn_GPS_xyz2lla(pathXYZ, FigNum=figNum);
numPlotsWithName = numel(findall(figHandle,'Type','line'));
assert(isequal(resultOlderForm, resultNoFigure))
assert(isequal(resultWithName, resultNoFigure))
assert(numPlotsOlderForm == 2) % before and after
assert(numPlotsWithName == 2)

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

%% TEST case: the older form with [] opens a new figure, FigNum=[] opens none
figNum = 20004;
titleString = 'TEST case: the older form with [] opens a new figure, FigNum=[] opens none';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

close all
pathXYZ = [1018182 -4727017 4145214; 1018190 -4727010 4145220];
fcn_GPS_xyz2lla(pathXYZ, []);
assert(isscalar(findall(groot,'Type','figure')))
close all
fcn_GPS_xyz2lla(pathXYZ, FigNum=[]);
assert(isempty(findall(groot,'Type','figure')))

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the figure number given in both forms at once is an error
figNum = 20005;
titleString = 'TEST case: the figure number given in both forms at once is an error';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

pathXYZ = [1018182 -4727017 4145214; 1018190 -4727010 4145220];
fcn_INTERNAL_checkError(@() fcn_GPS_xyz2lla(pathXYZ, 5, FigNum=5), 'Give the figure number once');
fcn_INTERNAL_checkError(@() fcn_GPS_xyz2lla(pathXYZ, [], FigNum=-1), 'Give the figure number once');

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

%% Basic example - NO FIGURE
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
figure(figNum); close(figNum);

pathXYZ = [1018182 -4727017 4145214; 1018190 -4727010 4145220];
expected = fcn_GPS_xyz2lla(pathXYZ);
actual = fcn_GPS_xyz2lla(pathXYZ, FigNum=[]);
assert(isequal(actual, expected))

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

pathXYZ = [1018182 -4727017 4145214; 1018190 -4727010 4145220];
expected = fcn_GPS_xyz2lla(pathXYZ);
assert(isequal(fcn_GPS_xyz2lla(pathXYZ, FigNum=-1), expected))
assert(isequal(fcn_GPS_xyz2lla(pathXYZ, -1), expected)) % the older form

% Fast mode skips the input checks: NaN is an error without it
assert(all(isnan(fcn_GPS_xyz2lla([NaN NaN NaN], FigNum=-1)), 'all'))
fcn_INTERNAL_checkError(@() fcn_GPS_xyz2lla([NaN NaN NaN]), 'must be a path type');

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of normal mode and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum); close(figNum);

Niterations = 100;
pathXYZ = [1018182 -4727017 4145214; 1018190 -4727010 4145220];
tic;
for ith_test = 1:Niterations
    fcn_GPS_xyz2lla(pathXYZ, FigNum=[]);
end
slow_method = toc;
tic;
for ith_test = 1:Niterations
    fcn_GPS_xyz2lla(pathXYZ, FigNum=-1);
end
fast_method = toc;
fprintf(1,'Average time per call (ms): normal %.3f, fast mode %.3f\n', ...
    1000*slow_method/Niterations, 1000*fast_method/Niterations);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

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

%% BUG case: some points very far away never finished
figNum = 90001;
titleString = 'BUG case: some points very far away never finished';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Each point gives the right direction, or an error that says why it cannot
numAnswers = 0;
numErrors  = 0;
for ith_point = 1:200
    latitude = -89 + 178*ith_point/201;     % degrees
    distance = 10^(11 + mod(ith_point, 7)); % meters
    try
        pathLLA = fcn_GPS_xyz2lla(distance*[cosd(latitude), 0, sind(latitude)]);
        assert(abs(pathLLA(1) - latitude) < 1e-3)
        numAnswers = numAnswers + 1;
    catch ME
        if ~strcmp(ME.identifier, 'GPS:xyz2lla:didNotSettle')
            rethrow(ME)
        end
        numErrors = numErrors + 1;
    end
end
fprintf(1, 'Very far points: %d answers, %d errors that say why.\n', numAnswers, numErrors);
assert(numErrors > 0)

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
