% script_test_fcn_setFigureFormat.m
% Tests fcn_setFigureFormat, the old name of fcn_GPS_setFigureFormat
% (deprecated: to be removed in a later release)
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Wrote the script
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved to Functions/DEPRECATED

% TO-DO:
% - (none)

%% Set up the workspace
close all

%% TEST case 20001: the old name formats the current figure, and warns with the fix
figureHandle = figure(20001);
axesHandle   = axes('Parent',figureHandle);
lastwarn('');
fcn_setFigureFormat;
[warningText, warningID] = lastwarn;
assert(strcmp(get(axesHandle,'FontName'), 'Times New Roman'))
assert(strcmp(warningID, 'GPS:oldName:setFigureFormat'))
assert(contains(warningText, 'write fcn_GPS_setFigureFormat in its place'))

%% Fast Mode Tests
% (none: there is no fast mode here)

%% BUG cases
% (none yet)

%% Fail conditions
if 1==0
    % (none here: wrong inputs are tested above, in TEST cases)
end

