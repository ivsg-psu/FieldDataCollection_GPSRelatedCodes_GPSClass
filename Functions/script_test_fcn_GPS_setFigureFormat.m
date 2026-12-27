% script_test_fcn_GPS_setFigureFormat.m
% Tests fcn_GPS_setFigureFormat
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

%% DEMO case 10001: format one figure
figureHandle = figure(10001);
axesHandle   = axes('Parent',figureHandle);
plot(axesHandle, [0 1], [0 1]);
fcn_GPS_setFigureFormat(figureHandle);
figurePosition = get(figureHandle,'Position');
assert(isequal(figurePosition(3:4), [640 350])) % pixels
assert(strcmp(get(axesHandle,'FontName'), 'Times New Roman'))
assert(strcmp(get(axesHandle,'GridLineStyle'), '-'))
assert(strcmp(char(get(axesHandle,'XGrid')), 'on'))

%% TEST case 20001: only the figure that is named changes
figureToChange = figure(20001);
axes('Parent',figureToChange);
otherFigure    = figure(20002); % now the current figure
otherAxes      = axes('Parent',otherFigure);
fontBefore     = get(otherAxes,'FontName');
fcn_GPS_setFigureFormat(figureToChange);
assert(strcmp(get(otherAxes,'FontName'), fontBefore))
assert(strcmp(get(get(figureToChange,'CurrentAxes'),'FontName'), 'Times New Roman'))

%% TEST case 20002: something that is not a figure gives an error that says why
message = '';
try
    fcn_GPS_setFigureFormat('not a figure');
catch ME
    message = ME.message;
end
assert(contains(message, 'must be the handle of an open figure'))

%% Fast Mode Tests
% (none: there is no fast mode here)

%% BUG cases
% (none yet)

%% Fail conditions
if 1==0
    % (none here: wrong inputs are tested above, in TEST cases)
end

