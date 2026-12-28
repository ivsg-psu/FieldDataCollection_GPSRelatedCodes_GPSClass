%% script_demo_GPS_pathThereAndBack
% Demo: turn a path from latitude and longitude (degrees) into east and
% north (meters) with the class GPS, and back again.
%
% How to run: first run script_demo_GPS from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_GPS_pathThereAndBack
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_GPS_pathThereAndBack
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
% - First write of the script, from the example in script_test_GPSclass

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 2; % how long each step shows while playing

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('GPS','class') || ~exist('fcn_GPS_demoPanels','file')
	error('Run script_demo_GPS first, from the repo root: it puts this repo''s folders on the path.');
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
goalText = sprintf('%s: turn a path from degrees into meters, and back', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% A loop at the Penn State test track: latitude (deg), longitude (deg),
% altitude (m), one point per row
pathLLA = [
	40.8639848 -77.8373327 333.817
	40.8637407 -77.8373880 333.817
	40.8635103 -77.8373987 333.817
	40.8632458 -77.8373515 333.817
	40.8629715 -77.8372399 333.817
	40.8627762 -77.8370981 333.817
	40.8625936 -77.8369189 333.817
	40.8624133 -77.8366770 333.817
	40.8622869 -77.8364333 333.817
	40.8621837 -77.8361424 333.817
	40.8620877 -77.8356460 333.817
	40.8620918 -77.8352775 333.817
	40.8621584 -77.8348565 333.817
	40.8623080 -77.8344470 333.817
	40.8643601 -77.8309086 333.817
	40.8645474 -77.8306965 333.817
	40.8647630 -77.8305377 333.817
	40.8650686 -77.8304746 333.817
	40.8653463 -77.8305793 333.817
	40.8656319 -77.8308192 333.817
	40.8658095 -77.8311969 333.817
	40.8658577 -77.8314367 333.817
	40.8658577 -77.8318450 333.817
	40.8649030 -77.8361734 333.817
	40.8647703 -77.8365108 333.817
	40.8645847 -77.8367995 333.817
	40.8643185 -77.8371321 333.817];

% The base station, where east, north and up are all zero
baseStationLLA = [40.86368573, -77.83592832, 344.189];
gpsObject = GPS(baseStationLLA(1), baseStationLLA(2), baseStationLLA(3));

% There, and back
pathENU     = gpsObject.WGSLLA2ENU(pathLLA(:,1), pathLLA(:,2), pathLLA(:,3));
pathLLABack = gpsObject.ENU2WGSLLA(pathENU);
largestErrorDegrees = max(abs(pathLLABack(:,1:2) - pathLLA(:,1:2)), [], 'all');
largestErrorMeters  = max(abs(pathLLABack(:,3) - pathLLA(:,3)));

% What the drawing function needs, in one structure
sceneData.PathLLA        = pathLLA;
sceneData.PathENU        = pathENU;
sceneData.PathLLABack    = pathLLABack;
sceneData.BaseStationLLA = baseStationLLA;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): GPS gives a position in degrees; to measure or to draw, we want meters'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): %.0f points around the test track, in degrees, and a base station', size(pathLLA,1))}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: WGSLLA2ENU gives each point in meters east and north of the base station'}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: ENU2WGSLLA takes the meters back to degrees: each circle lands on its point'}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5 (summary): there and back changes no point by more than %.1g degrees and %.1g m.', ...
	largestErrorDegrees, largestErrorMeters); ...
	'Notice: the track looks stretched in degrees, since here a degree of longitude is shorter than one of latitude.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(3))];

%% Play the panels
fcn_GPS_demoPanels(panels, Goal=goalText, FigureTag='script_demo_GPS_pathThereAndBack', StartPanel=startPanel);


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
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, ~)
% Draws one stage (1 the goal, 2 the path in degrees, 3 the path in
% meters, 4 the way back, in degrees) into cleared axes
stepLines = {};
grid(demoAxes,'on');

if 3 == stage
	% In meters: one meter east is as long as one meter north
	plot(demoAxes, sceneData.PathENU(:,1), sceneData.PathENU(:,2), 'b.-', 'LineWidth', 2, 'MarkerSize', 16, ...
		'DisplayName', 'The path, in meters');
	plot(demoAxes, 0, 0, 'rs', 'MarkerFaceColor', 'r', 'MarkerSize', 9, 'DisplayName', 'Base station (0 m, 0 m)');
	axis(demoAxes,'equal');
	xlim(demoAxes,[-250 550]);
	ylim(demoAxes,[-250 350]);
	xlabel(demoAxes,'East (m)');
	ylabel(demoAxes,'North (m)');
	legend(demoAxes);
	return
end

% In degrees
xlim(demoAxes,[-77.8385 -77.8295]);
ylim(demoAxes,[40.8615 40.8665]);
xtickformat(demoAxes,'%.3f');
ytickformat(demoAxes,'%.3f');
xlabel(demoAxes,'Longitude (degrees)');
ylabel(demoAxes,'Latitude (degrees)');
if stage >= 2
	plot(demoAxes, sceneData.PathLLA(:,2), sceneData.PathLLA(:,1), 'k.-', 'LineWidth', 1, 'MarkerSize', 16, ...
		'DisplayName', 'The path, in degrees');
	plot(demoAxes, sceneData.BaseStationLLA(2), sceneData.BaseStationLLA(1), 'rs', 'MarkerFaceColor', 'r', ...
		'MarkerSize', 9, 'DisplayName', 'Base station');
end
if stage >= 4
	plot(demoAxes, sceneData.PathLLABack(:,2), sceneData.PathLLABack(:,1), 'bo', 'LineWidth', 1.5, 'MarkerSize', 10, ...
		'DisplayName', 'There and back');
end
if stage >= 2
	legend(demoAxes);
end
end % Ends fcn_INTERNAL_drawScene
