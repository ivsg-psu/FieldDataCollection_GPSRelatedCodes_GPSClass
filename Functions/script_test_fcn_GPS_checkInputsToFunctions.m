% script_test_fcn_GPS_checkInputsToFunctions.m
% Tests fcn_GPS_checkInputsToFunctions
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

%% DEMO case 10001: a good path gives no error
path_LLA = [40.7934, -77.8600, 351.7392; 40.52, -78.39, 355]; % latitude (deg), longitude (deg), altitude (m)
fcn_GPS_checkInputsToFunctions(path_LLA, 'path_LLA');

%% TEST case 20001: good inputs of every type give no error
path_example  = [1 2 3; 4 5 6];
point_example = [1 2 3];
for type_name = {'path_LLA','path_ECEF','path_ENU'}
    fcn_GPS_checkInputsToFunctions(path_example, type_name{1});
end
for type_name = {'point_LLA','point_ECEF','point_ENU'}
    fcn_GPS_checkInputsToFunctions(point_example, type_name{1});
end

%% TEST case 20002: bad inputs of every type give an error that says why
for type_name = {'path_LLA','path_ECEF','path_ENU'}
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([1 2], type_name{1}), 'must be a path type');        % two columns
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([1 2 NaN], type_name{1}), 'must be a path type');    % NaN
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions('abc', type_name{1}), 'must be a path type');        % text
end
for type_name = {'point_LLA','point_ECEF','point_ENU'}
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([1 2 3; 4 5 6], type_name{1}), 'must be a point type'); % two points
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([1 2 NaN], type_name{1}), 'must be a point type');      % NaN
end

%% TEST case 20003: latitude and longitude outside their limits
for type_name = {'path_LLA','point_LLA'}
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([ 91    0 0], type_name{1}), 'out of range');
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([-91    0 0], type_name{1}), 'out of range');
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([  0  181 0], type_name{1}), 'out of range');
    fcn_INTERNAL_checkError(@() fcn_GPS_checkInputsToFunctions([  0 -181 0], type_name{1}), 'out of range');
    fcn_GPS_checkInputsToFunctions([90 180 0], type_name{1}); % the limits themselves are fine
end

%% Fast Mode Tests
% (none: there is no fast mode here)

%% BUG cases
% (none yet)

%% Fail conditions
if 1==0
    % (none here: wrong inputs are tested above, in TEST cases)
end

%% Functions follow
function fcn_INTERNAL_checkError(function_to_call, expected_words)
% Passes only if the call gives an error whose message has the expected words
message = '';
try
    function_to_call();
catch ME
    message = ME.message;
end
assert(contains(message, expected_words), 'Expected an error with "%s", got "%s"', expected_words, message);
end % Ends fcn_INTERNAL_checkError

