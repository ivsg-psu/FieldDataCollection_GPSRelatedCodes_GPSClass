function pathResult = fcn_GPS_compareCSConversion(convertMode,pathInput,referenceLLA,GPSObject,varargin)
% fcn_GPS_compareCSConversion.m
%
% FORMAT:
%
%       pathResult = fcn_GPS_compareCSConversion(convertMode,pathInput,referenceLLA,GPSObject,(figNum))
%
% This function compares the coordinate system conversion algorithms:
% Algorithm 1: From GPS class
% Algorithm 2: From Standalone conversion code
% Algorithm 3: From MATLAB built-in code

% INPUTS:
% convertMode should be one of the following:
% enu2lla, enu2xyz, lla2enu, lla2xyz,xyz2enu,xyz2lla;
% Format: character. E.g: 'enu2lla'
% As specified by the convertMode, it does the conversion between the
% coordinate systems including: East-North-Up (ENU), Latitude-Longitude-Altitude (LLA), and Earth-Centered-Earth-Fixed (ECEF) systems.

% pathInput:  a path(s) as Nx3 vector defined in the input coordinate
% system
% (one point per ROW; 3 x N works too, with a warning; 3 x 3 is always read
% as one point per row)

% referenceLLA: the base station, [latitude longitude altitude], in degrees
% and meters

% GPSObject: an object of the class GPS

% (OPTIONAL INPUT)
% figNum: -1 for no figures and no files, only the output. Any other value,
% or none, draws and saves the figures (see Figures, below).

% Outputs:
% pathResult: a struct that contains the following fields:
% Ag1: conversion result from algorithm1
% Ag2: conversion result from algorithm2
% Ag3: conversion result from algorithm3
% diffAg12: the difference of the conversion between algorithm 1 and
% 2
% diffAg13: the difference of the conversion between algorithm 1 and
% 3
% diffAg23: the difference of the conversion between algorithm 2 and
% 3
% When the result is LLA, the first two columns of a difference are in
% degrees and the third is in meters.
%
% Figures: histograms of the differences, saved as PNG files in the current
% folder. When the result is LLA, one set shows latitude and longitude in
% degrees, and another shows all three columns in meters.

% DEPENDENCIES: fcn_GPS_setFigureFormat, the fcn_GPS_ conversions, and the
% MATLAB toolboxes that hold lla2ecef, lla2enu, enu2ecef and wgs84Ellipsoid

% Created by: Wushuang Bai

% REVISION HISTORY:
% 2023 02 09: first write of the code.
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_GPS_compareCSConversion
%   % * Renamed from fcn_compareCSConversion, which still works, with a
%   %   warning
%   % * Fixed bug where altitude differences, already in meters, were
%   %   multiplied by the meters in a degree, and shown among the degrees
%   % * Degrees of longitude are now scaled by the cosine of the latitude
%   % * Every plotting call names its figure or axes
%   % * Added the optional input figNum: -1 for no figures and no files
%   % * Added the standard debug flags and input checks (IVSG template)
%   % * Points are N x 3, one per row; 3 x N works, with a warning

% TO-DO:
% - (none)

%% Debugging and Input checks
flag_do_debug = 0; % Flag to print when the function starts and ends
flag_check_inputs = 1; % Flag to perform input checking
flag_do_plots = 1; % Flag to draw and save the figures

% The two flags can be set for the whole library from outside (set by
% script_demo_GPS)
MATLABFLAG_GPS_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_GPS_FLAG_CHECK_INPUTS");
MATLABFLAG_GPS_FLAG_DO_DEBUG = getenv("MATLABFLAG_GPS_FLAG_DO_DEBUG");
if ~isempty(MATLABFLAG_GPS_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_GPS_FLAG_DO_DEBUG)
    flag_do_debug = str2double(MATLABFLAG_GPS_FLAG_DO_DEBUG);
    flag_check_inputs = str2double(MATLABFLAG_GPS_FLAG_CHECK_INPUTS);
end
if ~isempty(varargin) && isequal(varargin{1},-1)
    flag_check_inputs = 0;
    flag_do_plots = 0;
end

if flag_do_debug
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

if flag_check_inputs
    narginchk(4,5);
    if ~any(strcmp(convertMode,{'enu2lla','enu2xyz','lla2enu','lla2xyz','xyz2enu','xyz2lla'}))
        error('GPS:compareCSConversion:badMode', ...
            'convertMode must be one of enu2lla, enu2xyz, lla2enu, lla2xyz, xyz2enu or xyz2lla.');
    end
end

% One point per row (3 x N is turned, with a warning)
pathInput = fcn_GPS_arrangePoints(pathInput, 'fcn_GPS_compareCSConversion');
% The points are checked here once, then not again for every point below
if flag_check_inputs && startsWith(convertMode,'lla')
    fcn_GPS_checkLimitsLLA(pathInput, 'fcn_GPS_compareCSConversion');
elseif flag_check_inputs && startsWith(convertMode,'xyz')
    fcn_GPS_checkColumnsXYZ(pathInput, 'fcn_GPS_compareCSConversion');
end
warningState = [warning('off','GPS:points:outsideLimits'); ...
    warning('off','GPS:points:maybeColumns'); ...
    warning('off','GPS:points:outputIsNx3')];
restoreWarning = onCleanup(@() warning(warningState));

gpsObj = GPSObject;
%% LLA TO XYZ
if strcmp(convertMode,'lla2xyz')
resultAg1 = zeros(size(pathInput));
for ii = 1:height(pathInput)
temp = pathInput(ii,:);
resultAg1(ii,:) = gpsObj.WGSLLA2XYZ(temp(1),temp(2),temp(3));
end
resultAg2 = fcn_GPS_lla2xyz(pathInput);
resultAg3 = lla2ecef(pathInput);
end
clear temp;

%% LLA TO ENU
if strcmp(convertMode,'lla2enu')
resultAg1 = gpsObj.WGSLLA2ENU(pathInput(:,1),pathInput(:,2),pathInput(:,3),referenceLLA(1),referenceLLA(2),referenceLLA(3));
resultAg2 = fcn_GPS_lla2enu(pathInput,referenceLLA);
resultAg3 = lla2enu(pathInput,referenceLLA,'ellipsoid');
end

%% ENU TO XYZ
if strcmp(convertMode,'enu2xyz')
resultAg1 = gpsObj.ENU2WGSXYZ(pathInput,referenceLLA(1),referenceLLA(2),referenceLLA(3));
resultAg2 = fcn_GPS_enu2xyz(pathInput,referenceLLA);
wgs84 = wgs84Ellipsoid('meter');
resultAg3 = zeros(size(pathInput));
for ii = 1:height(pathInput)
temp = pathInput(ii,:);
[resultAg3(ii,1),resultAg3(ii,2),resultAg3(ii,3)] = enu2ecef(temp(1),temp(2),temp(3),referenceLLA(1),referenceLLA(2),referenceLLA(3),wgs84);
clear temp;
end
end

%% ENU TO LLA
if strcmp(convertMode,'enu2lla')
resultAg1 = gpsObj.ENU2WGSLLA(pathInput,referenceLLA(1),referenceLLA(2),referenceLLA(3));
resultAg2 = fcn_GPS_enu2lla(pathInput,referenceLLA);
resultAg3 = enu2lla(pathInput,referenceLLA,'ellipsoid');
end



%% XYZ to ENU
if strcmp(convertMode,'xyz2enu')
resultAg1 = gpsObj.WGSXYZ2ENU(pathInput,referenceLLA(1),referenceLLA(2),referenceLLA(3));
resultAg2 = fcn_GPS_xyz2enu(pathInput,referenceLLA);
wgs84 = wgs84Ellipsoid;
for ii = 1:height(pathInput)
temp = pathInput(ii,:);
[resultAg3(ii,1),resultAg3(ii,2),resultAg3(ii,3)] = ecef2enu(temp(1),temp(2),temp(3),referenceLLA(1),referenceLLA(2),referenceLLA(3),wgs84);
clear temp;
end
end

%% XYZ to LLA
if strcmp(convertMode,'xyz2lla')
resultAg1 = zeros(size(pathInput));
for ii = 1:height(pathInput)
temp = pathInput(ii,:);
resultAg1(ii,:) = gpsObj.WGSXYZ2LLA(temp);
end
clear temp;
resultAg2 = fcn_GPS_xyz2lla(pathInput);
resultAg3 = ecef2lla(pathInput);
end


%% Put everything into an output struct

pathResult.Ag1 = resultAg1;
pathResult.Ag2 = resultAg2;
pathResult.Ag3 = resultAg3;
pathResult.diffAg13 = resultAg1 - resultAg3;
pathResult.diffAg23 = resultAg2 - resultAg3;
pathResult.diffAg12 = resultAg1 - resultAg2;

%% Generate figures
if flag_do_plots
% One figure for each pair of algorithms
names_of_pairs = {'GPS class and MATLAB built-in', 'Standalone and MATLAB built-in', 'GPS class and Standalone'};
diffs_of_pairs = {pathResult.diffAg13, pathResult.diffAg23, pathResult.diffAg12};
flag_result_is_LLA = strcmp(convertMode,'enu2lla') || strcmp(convertMode,'xyz2lla');

for ith_pair = 1:length(names_of_pairs)
    difference = diffs_of_pairs{ith_pair};
    label      = ['Difference between ' names_of_pairs{ith_pair}];
    file_name  = [convertMode '-' label];

    if flag_result_is_LLA
        % Latitude and longitude are in degrees; altitude is in meters, so
        % it is only in the second figure
        fcn_INTERNAL_saveHistogram(difference(:,1:2), [label ' [deg]'], file_name);
        fcn_INTERNAL_saveHistogram(fcn_INTERNAL_convertToMeters(difference, resultAg3(:,1)), ...
            [label ' [m]'], [file_name '-In meters equivalent']);
    else
        fcn_INTERNAL_saveHistogram(difference, [label ' [m]'], file_name);
    end
end
end % Ends if flag_do_plots

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends fcn_GPS_compareCSConversion

%% Functions follow
function difference_in_meters = fcn_INTERNAL_convertToMeters(difference_LLA, latitude)
% Turns differences in [degrees degrees meters] into meters
meters_per_degree    = 111111; % along a meridian: 10,000 km from equator to pole, over 90 degrees
difference_in_meters = [difference_LLA(:,1) * meters_per_degree, ...
                        difference_LLA(:,2) * meters_per_degree .* cosd(latitude), ... % shorter away from the equator
                        difference_LLA(:,3)];                                          % already in meters
end % Ends fcn_INTERNAL_convertToMeters

function fcn_INTERNAL_saveHistogram(values, label_with_unit, file_name)
% Draws one histogram and saves it as a PNG file in the current folder
figure_handle = figure();
axes_handle   = axes(figure_handle);
histogram(axes_handle, values);
xlabel(axes_handle, label_with_unit);
ylabel(axes_handle, 'Number of values');
fcn_GPS_setFigureFormat(figure_handle);
print(figure_handle, file_name, '-dpng');
end % Ends fcn_INTERNAL_saveHistogram
