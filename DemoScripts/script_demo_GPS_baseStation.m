%% script_demo_GPS_baseStation
% Demo: the same path, measured in meters from two base stations. East,
% north and up only mean something together with their base station.
%
% How to run: first run script_demo_GPS from the repo root (it puts this
% repo's folders on the path), then either choose this demo from its menu,
% or type:
%       script_demo_GPS_baseStation
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_GPS_baseStation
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
% - First write of the script

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 2; % how long each step shows while playing

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_GPS_lla2enu','file') || ~exist('fcn_GPS_demoPanels','file')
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
goalText = sprintf('%s: see the same path from two base stations', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The corners of a loop at the Penn State test track: latitude (deg),
% longitude (deg), altitude (m), one point per row
pathLLA = [
	40.8639848 -77.8373327 333.817
	40.8629715 -77.8372399 333.817
	40.8622869 -77.8364333 333.817
	40.8620918 -77.8352775 333.817
	40.8623080 -77.8344470 333.817
	40.8643601 -77.8309086 333.817
	40.8650686 -77.8304746 333.817
	40.8656319 -77.8308192 333.817
	40.8658577 -77.8318450 333.817
	40.8649030 -77.8361734 333.817
	40.8639848 -77.8373327 333.817];

% The two base stations the test track has had: the first, near the
% fueling station, and the one in use since 2023_03_17, on the garage
stationA = [40.8623031194444, -77.8362636138889, 333.817];
stationB = [40.86368573,      -77.83592832,      344.189];

pathFromA = fcn_GPS_lla2enu(pathLLA, stationA);
pathFromB = fcn_GPS_lla2enu(pathLLA, stationB);
stationBFromA = fcn_GPS_lla2enu(stationB, stationA); % where B is, seen from A
shiftOfEachPoint = pathFromA - pathFromB;            % one row per point
largestSpread = max(max(shiftOfEachPoint) - min(shiftOfEachPoint)); % how much the shift varies (m)

% What the drawing function needs, in one structure
sceneData.PathFromA     = pathFromA;
sceneData.PathFromB     = pathFromB;
sceneData.StationBFromA = stationBFromA;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): why can one point have two different east and north values?'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({'Panel 2 (setup): the test track has had two base stations, A (the first) and B (since 2023)'}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: the path in meters from station A: A is at 0 m east, 0 m north'}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: the same path in meters from station B, drawn on the same axes: it seems to move'}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: every point moves alike: %.1f m west, %.1f m south, %.1f m down', ...
	stationBFromA(1), stationBFromA(2), stationBFromA(3)); ...
	'That is the step from station A to station B, the other way around'}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({'Panel 6 (summary): the track did not move, the zero point did. Always say which base station.'; ...
	sprintf('Notice: the shift is the same for all points to within %.0f mm, since "up" at A and at B differ a little.', ceil(1000*largestSpread)); ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_GPS_demoPanels(panels, Goal=goalText, FigureTag='script_demo_GPS_baseStation', StartPanel=startPanel);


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
% Draws the scene up to a stage (1 the goal, 2 the two stations, 3 the path
% from A, 4 the path from B, 5 the shift) into cleared axes
stepLines = {};
grid(demoAxes,'on');
axis(demoAxes,'equal');
xlim(demoAxes,[-250 650]);
ylim(demoAxes,[-250 450]);
xlabel(demoAxes,'East of the base station (m)');
ylabel(demoAxes,'North of the base station (m)');

% Stage 2: the two stations, as seen from A
if 2 == stage
	plot(demoAxes, 0, 0, 'bs', 'MarkerFaceColor', 'b', 'MarkerSize', 10, 'DisplayName', 'Station A (0 m, 0 m)');
	plot(demoAxes, sceneData.StationBFromA(1), sceneData.StationBFromA(2), 'rs', 'MarkerFaceColor', 'r', 'MarkerSize', 10, ...
		'DisplayName', sprintf('Station B, %.1f m east and %.1f m north of A', sceneData.StationBFromA(1:2)));
end

% Stage 3: the path from A
if stage >= 3
	plot(demoAxes, sceneData.PathFromA(:,1), sceneData.PathFromA(:,2), 'b.-', 'LineWidth', 2, 'MarkerSize', 16, ...
		'DisplayName', 'The path, from station A');
end

% Stage 4: the same path from B, and the one zero point both now share
if stage >= 4
	plot(demoAxes, sceneData.PathFromB(:,1), sceneData.PathFromB(:,2), 'r.-', 'LineWidth', 2, 'MarkerSize', 16, ...
		'DisplayName', 'The same path, from station B');
end
if stage >= 3
	plot(demoAxes, 0, 0, 'ks', 'MarkerFaceColor', 'k', 'MarkerSize', 10, 'DisplayName', 'The base station in use (0 m, 0 m)');
end

% Stage 5: an arrow from each point as A sees it to the same point as B does
if stage >= 5
	shiftXY = sceneData.PathFromB(:,1:2) - sceneData.PathFromA(:,1:2);
	quiver(demoAxes, sceneData.PathFromA(:,1), sceneData.PathFromA(:,2), shiftXY(:,1), shiftXY(:,2), 'off', ...
		'Color', [0.3 0.3 0.3], 'LineWidth', 1, 'MaxHeadSize', 0.1, ...
		'DisplayName', sprintf('The shift, %.1f m', norm(sceneData.StationBFromA(1:2))));
end

if stage >= 2
	legend(demoAxes);
end
end % Ends fcn_INTERNAL_drawScene
