% script_test_fcn_compareCSConversion.m
% Tests fcn_compareCSConversion: that its figures show the right values.
% It needs the MATLAB toolboxes that have enu2lla and ecef2lla.
%
% The function saves its figures in the current folder, so this script works
% in a new temporary folder and comes back at the end.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_compareCSConversion
%   % * Wrote the script, with a case for the bug where altitude, already in
%   %   meters, was multiplied by the meters in a degree

% TO-DO:
% - (none)

%% Set up the workspace
close all

%% BUG case: altitude errors were multiplied by the meters in a degree
% A stand-in for the class adds a known error to a right answer:
% 1e-6 degrees of latitude (0.111 m) and 2 m of altitude.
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

result = fcn_compareCSConversion('enu2lla', path_ENU, reference_LLA, stand_in);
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
