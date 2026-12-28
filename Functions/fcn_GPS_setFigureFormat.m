function fcn_GPS_setFigureFormat(figureHandle)
% fcn_GPS_setFigureFormat
% Gives a figure the size, font and grid of the figures in the README.
%
% FORMAT:
%
%       fcn_GPS_setFigureFormat((figureHandle))
%
% INPUTS:
%
%     (OPTIONAL INPUTS)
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
%
% This function was written on 2023_02_09 by Wushuang Bai
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2023_02_09 by Wushuang Bai
% - wrote the code, as fcn_setFigureFormat (date from
%   % fcn_GPS_compareCSConversion, which used it first)
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Renamed from fcn_setFigureFormat
% - Added the optional input figureHandle, so it cannot change another
%   % figure
% - Added the standard debug flags and input checks (IVSG template)
% - Added the section titles of the template that were missing

% TO-DO:
% - (none)


% Declare the inputs
arguments
    figureHandle = [] % The figure to format; [] for the current one
end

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

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if isempty(figureHandle)
    figureHandle = gcf;
end
if flag_check_inputs
    if ~isscalar(figureHandle) || ~isgraphics(figureHandle,'figure')
        error('GPS:setFigureFormat:badFigure', 'figureHandle must be the handle of an open figure.');
    end
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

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

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% (no plot of its own: the result is the look of the figure it was given)

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function
