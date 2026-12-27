function fcn_GPS_setFigureFormat(varargin)
% fcn_GPS_setFigureFormat
% Gives a figure the size, font and grid of the figures in the README.
%
% FORMAT:
%
%       fcn_GPS_setFigureFormat((figureHandle))
%
% INPUTS:
%
%      (OPTIONAL INPUT)
%
%      figureHandle: the figure to format. Default is the current figure.
%
% OUTPUTS:
%
%      (none)
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script: script_test_fcn_GPS_setFigureFormat

% REVISION HISTORY:
%
% 2023_02_09 by Wushuang Bai
% - wrote the code, as fcn_setFigureFormat (date from
%   % fcn_GPS_compareCSConversion, which used it first)
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Renamed from fcn_setFigureFormat, which still works, with a warning
% - Added the optional input figureHandle, so it cannot change another
%   % figure
% - Added the standard debug flags and input checks (IVSG template)

% TO-DO:
% - (none)

%% Debugging and Input checks
flag_do_debug = 0; % Flag to print when the function starts and ends
flag_check_inputs = 1; % Flag to perform input checking

% The two flags can be set for the whole library from outside (set by
% script_demo_GPS)
MATLABFLAG_GPS_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_GPS_FLAG_CHECK_INPUTS");
MATLABFLAG_GPS_FLAG_DO_DEBUG = getenv("MATLABFLAG_GPS_FLAG_DO_DEBUG");
if ~isempty(MATLABFLAG_GPS_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_GPS_FLAG_DO_DEBUG)
    flag_do_debug = str2double(MATLABFLAG_GPS_FLAG_DO_DEBUG);
    flag_check_inputs = str2double(MATLABFLAG_GPS_FLAG_CHECK_INPUTS);
end

if flag_do_debug
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

if isempty(varargin)
    figureHandle = gcf;
else
    figureHandle = varargin{1};
end
if flag_check_inputs
    narginchk(0,1);
    if ~isscalar(figureHandle) || ~isgraphics(figureHandle,'figure')
        error('GPS:setFigureFormat:badFigure', 'figureHandle must be the handle of an open figure.');
    end
end

%% Main code
% The figure's place and size, in pixels: from the left, from the bottom,
% width, height
set(figureHandle,'Position',[100,400,640,350],'Color','w');

% The axes: the figure's current ones (made if there are none)
axesHandle = get(figureHandle,'CurrentAxes');
if isempty(axesHandle)
    axesHandle = axes('Parent',figureHandle);
end
set(axesHandle, 'FontName', 'Times New Roman', 'FontSize', 12, 'LineWidth', 1.5, ...
    'GridLineStyle', '-', 'GridColor', 'k', 'GridAlpha', 0.2);
grid(axesHandle,'on');
box(axesHandle,'on');

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends fcn_GPS_setFigureFormat
