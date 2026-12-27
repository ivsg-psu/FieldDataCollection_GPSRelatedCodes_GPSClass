function path_LLA = fcn_GPS_enu2lla(path_ENU, reference_LLA, varargin)
% fcn_GPS_enu2llaPath.m
% transforms a path(s) in ENU coordinate system to Geodetic coordinate
% system. This is written to test the GPS class.
%
% FORMAT:
%   path_LLA = fcn_GPS_enu2llaPath(path_ENU, reference_LLA, varargin)
%
% INPUTS:
%   path_ENU: a path(s) as Nx3 vector in ENU coordinate system
%       Give N x 3, ONE POINT PER ROW. 3 x N works too, with the warning
%       GPS:points:notNx3. EXACTLY THREE POINTS (3 x 3) are always read
%       as one point per row: their size cannot show a mistake.
%   reference_LLA: a reference point as 1x3 vector in Geodetic coordinate
%   system
%
% OUTPUTS:
%   path_LLA: a path(s) as Nx3 vector in Geodetic coordinate system
%
% EXAMPLES:
%   See the script: script_test_fcn_GPS_enu2lla.m for a full test suite.
%
% Dependencies:
%       fcn_GPS_checkInputsToFunctions
%       fcn_GPS_enu2xyz
%       fcn_GPS_xyz2lla
%
% This function was written on 2021_01_14 by Satya Prasad
% Questions or comments? szm888@psu.edu

% REVISION HISTORY:
%   2021_01_14:
%       - wrote the code
% 2021_01_25:
%       - Added function to check inputs
% 2021_01_28:
%       - For loop is removed as it is moved to fcn_GPS_xyz2lla.M
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - IVSG template v1.10: input checks and debugging can be switched from
%   % outside, with MATLABFLAG_GPS_FLAG_CHECK_INPUTS and
%   % MATLABFLAG_GPS_FLAG_DO_DEBUG. No change to inputs, outputs or results
% - Points are N x 3, one per row. 3 x N now works, with a warning; 3 x 3 is
%   % always one point per row

% TO-DO:
% - (none)

flag_do_debug = 0; % Flag to plot the results for debugging
flag_do_plots = 0; % Flag to plot the final results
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
    fprintf(1,'Starting function: %s, in file: %s\n', st(1).name, st(1).file);
end

%% check input arguments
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
if flag_check_inputs
    % Are there the right number of inputs?
    if 2 > nargin || 3 < nargin
        error('Incorrect number of input arguments')
    end
end

% One point per row (3 x N is turned, with a warning)
path_ENU = fcn_GPS_arrangePoints(path_ENU, 'fcn_GPS_enu2lla');
reference_LLA = fcn_GPS_arrangePoints(reference_LLA, 'fcn_GPS_enu2lla (base station)');

if flag_check_inputs
    fcn_GPS_checkInputsToFunctions(path_ENU, 'path_ENU')
    fcn_GPS_checkInputsToFunctions(reference_LLA, 'point_LLA')
end

%% Check for variable argument inputs (varargin)

% Does user want to show the plots?
if 3 == nargin
    figNum = varargin{1};
    figure(figNum);
    flag_do_plots = 1;
else
    if flag_do_debug
        fig = figure;
        figNum = fig.Number;
        flag_do_plots = 1;
    end
end

%% Convert from ENU to Geodetic coordinates
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _       
%  |  \/  |     (_)      
%  | \  / | __ _ _ _ __  
%  | |\/| |/ _` | | '_ \ 
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
point_XYZ = fcn_GPS_enu2xyz(path_ENU, reference_LLA); % ENU to ECEF transformation
path_LLA  = fcn_GPS_xyz2lla(point_XYZ); % ECEF to Geodetic transformation

%% Any debugging?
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
if flag_do_plots
    figure(figNum)
    clf
    tiledlayout(2,1)
    
    % Tile 1
    nexttile
    plot(path_ENU(:,1), path_ENU(:,2))
    grid on
    axis equal
    title('Path in ENU Coordinate System')
    xlabel('East (m)')
    ylabel('North (m)')
    
    % Tile 2
    nexttile
    geoplot(path_LLA(:,1), path_LLA(:,2))
    geobasemap colorterrain
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n', st(1).name, st(1).file);
end
end
