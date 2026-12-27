% script_test_fcn_GPS_compareCSConversion.m
% Tests fcn_GPS_compareCSConversion: that its figures show the right values,
% and that the three ways agree.
% It needs the MATLAB toolboxes that have enu2lla and ecef2lla.
%
% The function saves its figures in the current folder, so the cases with
% figures work in a new temporary folder and come back at the end.
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_GPS_compareCSConversion
%   % * Wrote the script, with a case for the bug where altitude, already in
%   %   meters, was multiplied by the meters in a degree

% TO-DO:
% - (none)

%% Set up the workspace
close all

%% DEMO case 10001: compare one conversion, without figures
path_ENU      = [0 0 0; 100 200 3; -500 40 10; 7 8 9];        % east, north, up (m)
reference_LLA = [40.8623031194444, -77.8362636138889, 333.817]; % the base station (deg, deg, m)
gps_object    = GPS(reference_LLA(1), reference_LLA(2), reference_LLA(3));
pathResult = fcn_GPS_compareCSConversion('enu2xyz', path_ENU, reference_LLA, gps_object, -1); % -1: no figures
assert(isequal(size(pathResult.Ag1), [4 3]))
assert(max(abs(pathResult.diffAg12), [], 'all') < 1e-6) % meters
assert(max(abs(pathResult.diffAg13), [], 'all') < 1e-6) % meters

%% TEST case 20001: all six conversions agree on the sample path, and -1 makes no figure and no file
close all
reference_LLA = [40.8623031194444, -77.8362636138889, 333.817];
gps_object    = GPS(reference_LLA(1), reference_LLA(2), reference_LLA(3));
files_before  = length(dir('*.png'));
for convert_mode = {'lla2xyz','lla2enu','enu2xyz','enu2lla','xyz2enu','xyz2lla'}
    path_input = readmatrix(sprintf('sample_path_%s_data.csv', upper(convert_mode{1}(1:3))));
    pathResult = fcn_GPS_compareCSConversion(convert_mode{1}, path_input, reference_LLA, gps_object, -1);
    for difference = {pathResult.diffAg12, pathResult.diffAg13, pathResult.diffAg23}
        if endsWith(convert_mode{1}, 'lla')
            assert(max(abs(difference{1}(:,1:2)), [], 'all') < 1e-10) % degrees
            assert(max(abs(difference{1}(:,3))) < 1e-6)               % meters
        else
            assert(max(abs(difference{1}), [], 'all') < 1e-6)         % meters
        end
    end
end
assert(isempty(findall(groot, 'Type', 'figure')))
assert(length(dir('*.png')) == files_before)

%% TEST case 20002: a wrong mode gives an error that says why
message = '';
try
    fcn_GPS_compareCSConversion('lla2utm', [40 -77 300], [40 -77 300], GPS(40, -77, 300));
catch ME
    message = ME.message;
end
assert(contains(message, 'convertMode must be one of'))

%% Fast Mode Tests
% -1 (no figures, no files) is tested in DEMO case 10001 and TEST case 20001

%% BUG case 90001: altitude errors were multiplied by the meters in a degree
% A stand-in for the class adds a known error to a right answer:
% 1e-6 degrees of latitude (0.111 m) and 2 m of altitude.
close all
reference_LLA = [40.8623031194444, -77.8362636138889, 333.817];
path_ENU      = [0 0 0; 100 200 3; -500 40 10; 7 8 9];
known_error   = [1e-6 0 2]; % degrees, degrees, meters
stand_in.ENU2WGSLLA = @(ENU, latitude, longitude, altitude) ...
    fcn_GPS_enu2lla(ENU, [latitude longitude altitude]) + known_error;

starting_folder  = pwd;
temporary_folder = tempname;
mkdir(temporary_folder);
cd(temporary_folder);
return_to_start = onCleanup(@() cd(starting_folder));

result = fcn_GPS_compareCSConversion('enu2lla', path_ENU, reference_LLA, stand_in);
assert(length(dir('*.png')) == 6) % three pairs, in degrees and in meters
clear return_to_start % goes back to the starting folder

largest_in_degrees = fcn_INTERNAL_largestShown('GPS class and MATLAB', '[deg]');
largest_in_meters  = fcn_INTERNAL_largestShown('GPS class and MATLAB', '[m]');
fprintf(1, 'Largest value in the figure in degrees: %.3g, in the figure in meters: %.6g\n', largest_in_degrees, largest_in_meters);
assert(abs(largest_in_degrees - 1e-6) < 1e-9) % no altitude among the degrees
assert(abs(largest_in_meters - 2) < 1e-6)     % the 2 m of altitude stay 2 m

% The results in the output keep their shape and units
assert(isequal(size(result.diffAg13), [4 3]))
assert(max(abs(result.diffAg13 - known_error), [], 'all') < 1e-6)
close all

%% Fail conditions
if 1==0
    % (none here: wrong inputs are tested above, in TEST cases)
end

%% Functions follow
function largest_value = fcn_INTERNAL_largestShown(words_in_label, unit_in_label)
% Finds the histogram whose x label has these words and unit
largest_value = NaN;
all_histograms = findall(groot, 'Type', 'histogram');
for ith_histogram = 1:length(all_histograms)
    parent_axes = ancestor(all_histograms(ith_histogram), 'axes');
    label_text  = parent_axes.XLabel.String;
    if contains(label_text, words_in_label) && contains(label_text, unit_in_label)
        largest_value = max(abs(all_histograms(ith_histogram).Data), [], 'all');
    end
end
end % Ends fcn_INTERNAL_largestShown

