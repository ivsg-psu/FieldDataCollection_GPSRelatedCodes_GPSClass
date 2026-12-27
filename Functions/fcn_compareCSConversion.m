function pathResult = fcn_compareCSConversion(convertMode,pathInput,referenceLLA,GPSObject)
% fcn_compareCSConversion.m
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

% Created by: Wushuang Bai
% Revision history:
% 2023 02 09: first write of the code.
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_compareCSConversion
%   % * Fixed bug where altitude differences, already in meters, were
%   %   multiplied by the meters in a degree, and shown among the degrees
%   % * Degrees of longitude are now scaled by the cosine of the latitude
%   % * Every plotting call names its figure or axes

gpsObj = GPSObject;
%% LLA TO XYZ
if strcmp(convertMode,'lla2xyz')
resultAg1 = zeros(size(pathInput));
for ii = 1:height(pathInput)
temp = pathInput(ii,:);
resultAg1(ii,:) = gpsObj.WGSLLA2XYZ(temp(1),temp(2),temp(3))';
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
resultAg1 = gpsObj.ENU2WGSXYZ(pathInput,referenceLLA(1),referenceLLA(2),referenceLLA(3))';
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
resultAg1 = gpsObj.WGSXYZ2ENU(pathInput,referenceLLA(1),referenceLLA(2),referenceLLA(3))';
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
resultAg1(ii,:) = gpsObj.WGSXYZ2LLA(temp)';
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

end % Ends fcn_compareCSConversion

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
set(groot, 'CurrentFigure', figure_handle); % fcn_setFigureFormat works on the current figure
fcn_setFigureFormat;
print(figure_handle, file_name, '-dpng');
end % Ends fcn_INTERNAL_saveHistogram
