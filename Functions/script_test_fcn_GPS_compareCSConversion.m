% script_test_fcn_GPS_compareCSConversion.m
% Tests fcn_GPS_compareCSConversion: that its figures show the right values,
% and that the three ways agree.
% It needs the MATLAB toolboxes that have enu2lla and ecef2lla.
%
% The function saves its figures in the current folder, so the cases with
% figures work in a new temporary folder and come back at the end.
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_GPS_compareCSConversion
%   % * Wrote the script, with a case for the bug where altitude, already in
%   %   meters, was multiplied by the meters in a degree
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

%% DEMO case: compare one conversion, without figures
figNum = 10001;
titleString = 'DEMO case: compare one conversion, without figures';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

pathENU      = [0 0 0; 100 200 3; -500 40 10; 7 8 9];        % east, north, up (m)
referenceLLA = [40.8623031194444, -77.8362636138889, 333.817]; % the base station (deg, deg, m)
gpsObject    = GPS(referenceLLA(1), referenceLLA(2), referenceLLA(3));
% The call, exactly as you would type it:
pathResult = fcn_GPS_compareCSConversion('enu2xyz', pathENU, referenceLLA, gpsObject, FigNum=-1); % -1: no figures

% For automatic testing only: check the results
% Check variable types
assert(isstruct(pathResult));

% Check variable sizes and values
assert(isequal(size(pathResult.Ag1), [4 3]))
assert(max(abs(pathResult.diffAg12), [], 'all') < 1e-6) % meters
assert(max(abs(pathResult.diffAg13), [], 'all') < 1e-6) % meters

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

%% TEST case: all six conversions agree on the sample path, and -1 makes no figure and no file
figNum = 20001;
titleString = 'TEST case: all six conversions agree on the sample path, and -1 makes no figure and no file';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

close all
referenceLLA = [40.8623031194444, -77.8362636138889, 333.817];
gpsObject    = GPS(referenceLLA(1), referenceLLA(2), referenceLLA(3));
filesBefore  = length(dir('*.png'));
for convertMode = {'lla2xyz','lla2enu','enu2xyz','enu2lla','xyz2enu','xyz2lla'}
    pathInput = readmatrix(sprintf('sample_path_%s_data.csv', upper(convertMode{1}(1:3))));
    pathResult = fcn_GPS_compareCSConversion(convertMode{1}, pathInput, referenceLLA, gpsObject, -1);
    for difference = {pathResult.diffAg12, pathResult.diffAg13, pathResult.diffAg23}
        if endsWith(convertMode{1}, 'lla')
            assert(max(abs(difference{1}(:,1:2)), [], 'all') < 1e-10) % degrees
            assert(max(abs(difference{1}(:,3))) < 1e-6)               % meters
        else
            assert(max(abs(difference{1}), [], 'all') < 1e-6)         % meters
        end
    end
end
assert(isempty(findall(groot, 'Type', 'figure')))
assert(length(dir('*.png')) == filesBefore)

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: a wrong mode gives an error that says why
figNum = 20002;
titleString = 'TEST case: a wrong mode gives an error that says why';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

message = '';
try
    fcn_GPS_compareCSConversion('lla2utm', [40 -77 300], [40 -77 300], GPS(40, -77, 300));
catch ME
    message = ME.message;
end
assert(contains(message, 'convertMode must be one of'))

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: FigNum=figNum and the older form give the same result and figures
figNum = 20003;
titleString = 'TEST case: FigNum=figNum and the older form give the same result and figures';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

close all
referenceLLA = [40.8623031194444, -77.8362636138889, 333.817];
gpsObject    = GPS(referenceLLA(1), referenceLLA(2), referenceLLA(3));
pathENU      = [0 0 0; 100 200 3; -500 40 10; 7 8 9];
expected = fcn_GPS_compareCSConversion('enu2xyz', pathENU, referenceLLA, gpsObject, FigNum=-1);

startingFolder  = pwd;
temporaryFolder = tempname;
mkdir(temporaryFolder);
cd(temporaryFolder);
returnToStart = onCleanup(@() cd(startingFolder));
% No figure number, both forms of one, and both forms of an empty one: each
% call draws and saves three figures
calls = {
    @() fcn_GPS_compareCSConversion('enu2xyz', pathENU, referenceLLA, gpsObject);
    @() fcn_GPS_compareCSConversion('enu2xyz', pathENU, referenceLLA, gpsObject, 5);
    @() fcn_GPS_compareCSConversion('enu2xyz', pathENU, referenceLLA, gpsObject, FigNum=5);
    @() fcn_GPS_compareCSConversion('enu2xyz', pathENU, referenceLLA, gpsObject, []);
    @() fcn_GPS_compareCSConversion('enu2xyz', pathENU, referenceLLA, gpsObject, FigNum=[])};
for ith_call = 1:length(calls)
    actual = calls{ith_call}();
    assert(isequal(actual, expected))
    assert(length(findall(groot,'Type','figure')) == 3)
    assert(length(dir('*.png')) == 3)
    close all
    delete('*.png'); % only in the temporary folder made above
end
clear returnToStart % goes back to the starting folder

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the figure number given in both forms at once is an error
figNum = 20004;
titleString = 'TEST case: the figure number given in both forms at once is an error';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

message = '';
try
    fcn_GPS_compareCSConversion('enu2xyz', [1 2 3], [40 -77 300], GPS(40, -77, 300), -1, FigNum=-1);
catch ME
    message = ME.message;
end
assert(contains(message, 'Give the figure number once'))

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

% (FigNum=[] draws the figures here, as no figure number does: TEST case 20003)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

close all
referenceLLA = [40.8623031194444, -77.8362636138889, 333.817];
gpsObject    = GPS(referenceLLA(1), referenceLLA(2), referenceLLA(3));
pathENU      = [0 0 0; 100 200 3; -500 40 10; 7 8 9];
filesBefore  = length(dir('*.png'));
withName  = fcn_GPS_compareCSConversion('enu2xyz', pathENU, referenceLLA, gpsObject, FigNum=-1);
olderForm = fcn_GPS_compareCSConversion('enu2xyz', pathENU, referenceLLA, gpsObject, -1);
assert(isequal(withName, olderForm))
assert(isempty(findall(groot, 'Type', 'figure')))
assert(length(dir('*.png')) == filesBefore)

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of normal mode and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum); close(figNum);

% (normal mode draws and saves figures, so it is not timed; fast mode only)
Niterations  = 20;
referenceLLA = [40.8623031194444, -77.8362636138889, 333.817];
gpsObject    = GPS(referenceLLA(1), referenceLLA(2), referenceLLA(3));
pathENU      = [0 0 0; 100 200 3; -500 40 10; 7 8 9];
tic;
for ith_test = 1:Niterations
    fcn_GPS_compareCSConversion('enu2xyz', pathENU, referenceLLA, gpsObject, FigNum=-1);
end
fast_method = toc;
fprintf(1,'Average time per call (ms): fast mode %.3f\n', 1000*fast_method/Niterations);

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

%% BUG case: altitude errors were multiplied by the meters in a degree
figNum = 90001;
titleString = 'BUG case: altitude errors were multiplied by the meters in a degree';
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% A stand-in for the class adds a known error to a right answer:
% 1e-6 degrees of latitude (0.111 m) and 2 m of altitude.
close all
referenceLLA = [40.8623031194444, -77.8362636138889, 333.817];
pathENU      = [0 0 0; 100 200 3; -500 40 10; 7 8 9];
knownError   = [1e-6 0 2]; % degrees, degrees, meters
standIn.ENU2WGSLLA = @(ENU, latitude, longitude, altitude) ...
    fcn_GPS_enu2lla(ENU, [latitude longitude altitude]) + knownError;

startingFolder  = pwd;
temporaryFolder = tempname;
mkdir(temporaryFolder);
cd(temporaryFolder);
returnToStart = onCleanup(@() cd(startingFolder));

result = fcn_GPS_compareCSConversion('enu2lla', pathENU, referenceLLA, standIn);
assert(length(dir('*.png')) == 6) % three pairs, in degrees and in meters
clear returnToStart % goes back to the starting folder

largestInDegrees = fcn_INTERNAL_largestShown('GPS class and MATLAB', '[deg]');
largestInMeters  = fcn_INTERNAL_largestShown('GPS class and MATLAB', '[m]');
fprintf(1, 'Largest value in the figure in degrees: %.3g, in the figure in meters: %.6g\n', largestInDegrees, largestInMeters);
assert(abs(largestInDegrees - 1e-6) < 1e-9) % no altitude among the degrees
assert(abs(largestInMeters - 2) < 1e-6)     % the 2 m of altitude stay 2 m

% The results in the output keep their shape and units
assert(isequal(size(result.diffAg13), [4 3]))
assert(max(abs(result.diffAg13 - knownError), [], 'all') < 1e-6)
close all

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

function largestValue = fcn_INTERNAL_largestShown(wordsInLabel, unitInLabel)
% Finds the histogram whose x label has these words and unit
largestValue = NaN;
allHistograms = findall(groot, 'Type', 'histogram');
for ith_histogram = 1:length(allHistograms)
    parentAxes = ancestor(allHistograms(ith_histogram), 'axes');
    labelText  = parentAxes.XLabel.String;
    if contains(labelText, wordsInLabel) && contains(labelText, unitInLabel)
        largestValue = max(abs(allHistograms(ith_histogram).Data), [], 'all');
    end
end
end % Ends fcn_INTERNAL_largestShown
