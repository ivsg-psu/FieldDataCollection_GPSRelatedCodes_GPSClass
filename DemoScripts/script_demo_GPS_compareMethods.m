%% script_demo_GPS_compareMethods
% Demo: do each of the six conversions in three ways, with the class GPS,
% with the standalone functions (fcn_GPS_...) and with MATLAB's own
% functions, and compare the answers with fcn_GPS_compareCSConversion.
%
% It needs the MATLAB toolboxes that hold MATLAB's own conversions
% (lla2ecef, wgs84Ellipsoid and others), among them the Aerospace Toolbox
% and the Mapping Toolbox.
%
% How to run: first run script_demo_GPS from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_GPS_compareMethods
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_GPS_compareMethods
%
% It shows its work as panels in one figure, played by fcn_GPS_demoPanels:
% the text at the top narrates each panel, and the buttons along the bottom
% go back and forward, pause, and change speed. It prints nothing to the
% Command Window. It ends when the reader presses Close (or q, or Escape)
% or closes the figure.
%
% This script was written on 2026_12_27 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script; it takes the place of
%   % script_test_fcn_compareCSConcersion
% - Gives the figure number as FigNum=-1

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 2; % how long each step shows while playing

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_GPS_compareCSConversion','file') || ~exist('fcn_GPS_demoPanels','file')
	error('Run script_demo_GPS first, from the repo root: it puts this repo''s folders on the path.');
end
if ~exist('lla2ecef','file') || ~exist('lla2enu','file') || ~exist('enu2ecef','file') || ~exist('wgs84Ellipsoid','file')
	error(['This demo compares with MATLAB''s own conversions, which come with toolboxes that are not installed here ' ...
		'(among them the Aerospace Toolbox and the Mapping Toolbox). The other demos do not need them.']);
end

%% The goal, and the panel to start at
% The menu sets demoMenuChoice just before it runs this script, so the
% figure carries the option's number. A reader (or an explanation file)
% may set demoStartPanel to open the demo at that panel.
if exist('demoMenuChoice','var')
	demoLabel = sprintf('Demo %s', demoMenuChoice);
	clear demoMenuChoice
else
	demoLabel = 'Demo';
end
goalText = sprintf('%s: compare three ways to do each conversion', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The same path in all three systems (Data/README_DATA.md), and the base
% station it was measured from
pathLLA = readmatrix('sample_path_LLA_data.csv'); % latitude (deg), longitude (deg), altitude (m)
pathENU = readmatrix('sample_path_ENU_data.csv'); % east, north, up (m)
pathXYZ = readmatrix('sample_path_XYZ_data.csv'); % X, Y, Z (m)
baseStationLLA = [40.7934, -77.8600, 351.7392];   % latitude (deg), longitude (deg), altitude (m)
gpsObject = GPS(baseStationLLA(1), baseStationLLA(2), baseStationLLA(3));

% Each conversion, what it starts from, and its name for the reader
conversions = {
	'lla2xyz', pathLLA, 'LLA to XYZ';
	'lla2enu', pathLLA, 'LLA to ENU';
	'enu2xyz', pathENU, 'ENU to XYZ';
	'enu2lla', pathENU, 'ENU to LLA';
	'xyz2enu', pathXYZ, 'XYZ to ENU';
	'xyz2lla', pathXYZ, 'XYZ to LLA'};
numConversions = size(conversions,1);

% The largest difference of each pair of ways, in nanometers. FigNum=-1
% asks for no figures and no files.
largestDifference = zeros(numConversions,3);
for ith_conversion = 1:numConversions
	comparison = fcn_GPS_compareCSConversion(conversions{ith_conversion,1}, conversions{ith_conversion,2}, ...
		baseStationLLA, gpsObject, FigNum=-1);
	theDifferences = {comparison.diffAg13, comparison.diffAg23, comparison.diffAg12};
	for ith_pair = 1:3
		thisDifference = theDifferences{ith_pair};
		if endsWith(conversions{ith_conversion,1}, 'lla')
			% Degrees to meters: 111111 m in a degree of latitude, fewer in
			% one of longitude; altitude is in meters already
			thisDifference(:,1) = thisDifference(:,1)*111111;
			thisDifference(:,2) = thisDifference(:,2)*111111*cosd(baseStationLLA(1));
		end
		largestDifference(ith_conversion,ith_pair) = 1e9*max(abs(thisDifference),[],'all');
	end
end

% What the drawing function needs, in one structure
sceneData.PathENU           = pathENU;
sceneData.LargestDifference = largestDifference;
sceneData.ConversionNames   = conversions(:,3);

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): the class, the standalone functions and MATLAB: do they give the same answer?'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): one path of %.0f points, known in all three coordinate systems', size(pathENU,1))}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: the largest difference between two ways, one conversion at a time'}, ...
	numConversions, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4 (summary): no two ways differ by more than %.1f nanometers (nm) on this path.', max(largestDifference,[],'all')); ...
	'Notice: one nm is a billionth of a meter; what is left is the rounding of numbers near 6 million m.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(4))];

%% Play the panels
fcn_GPS_demoPanels(panels, Goal=goalText, FigureTag='script_demo_GPS_compareMethods', StartPanel=startPanel);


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

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction)
% One panel, with the fields fcn_GPS_demoPanels reads
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws one stage (1 the goal, 2 the path, 3 the differences, as many
% conversions as the step says, 4 all of them) into cleared axes
stepLines = {};
grid(demoAxes,'on');

% Stage 2: the path
if stage <= 2
	axis(demoAxes,'equal');
	xlabel(demoAxes,'East (m)');
	ylabel(demoAxes,'North (m)');
	if 2 == stage
		plot(demoAxes, sceneData.PathENU(:,1), sceneData.PathENU(:,2), 'b-', 'LineWidth', 2, ...
			'DisplayName', 'The path, in meters from its base station');
		legend(demoAxes);
	end
	return
end

% Stages 3 and 4: one group of bars for each conversion
numConversions = length(sceneData.ConversionNames);
if 3 == stage
	numShown = stepIndex;
else
	numShown = numConversions;
end
shownDifferences = nan(numConversions,3);
shownDifferences(1:numShown,:) = sceneData.LargestDifference(1:numShown,:);
barHandles = bar(demoAxes, 1:numConversions, shownDifferences);
pairNames = {'Class and MATLAB','Standalone and MATLAB','Class and standalone'};
for ith_pair = 1:3
	set(barHandles(ith_pair), 'DisplayName', pairNames{ith_pair});
	text(demoAxes, barHandles(ith_pair).XEndPoints(1:numShown), shownDifferences(1:numShown,ith_pair)', ...
		compose('%.1f', shownDifferences(1:numShown,ith_pair)), ...
		'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 8);
end
xlim(demoAxes, [0.4 numConversions+0.6]);
ylim(demoAxes, [0 1.15*max(sceneData.LargestDifference,[],'all')]);
xticks(demoAxes, 1:numConversions);
xticklabels(demoAxes, sceneData.ConversionNames);
xlabel(demoAxes, 'Conversion');
ylabel(demoAxes, 'Largest difference (nm)');
legend(demoAxes);
if 3 == stage
	stepLines = {sprintf('%s: at most %.1f nm', sceneData.ConversionNames{stepIndex}, max(sceneData.LargestDifference(stepIndex,:)))};
end
end % Ends fcn_INTERNAL_drawScene
