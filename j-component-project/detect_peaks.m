function [r_peaks, rr_intervals, heart_rate] = detect_peaks(ecg_filtered, fs)
% detect_peaks.m
% Detects R-peaks in a filtered ECG signal using Pan-Tompkins method
%
% INPUTS:
%   ecg_filtered  - clean ECG signal from filter_ecg.m
%   fs            - sampling frequency (360 Hz)
%
% OUTPUTS:
%   r_peaks       - sample locations of each R-peak
%   rr_intervals  - time between consecutive R-peaks (in seconds)
%   heart_rate    - average heart rate in BPM

% ============================================================
% STEP 1: DIFFERENTIATE
% Taking the derivative emphasizes the steep slope of the R-peak
% The R-peak has the fastest rise — derivative makes it stand out
% ============================================================

ecg_diff = diff(ecg_filtered);        % difference between consecutive samples
ecg_diff = [ecg_diff, 0];            % pad to keep same length as input

% ============================================================
% STEP 2: SQUARE THE SIGNAL
% Squaring does two things:
%   1. Makes all values positive (no negative spikes)
%   2. Amplifies large values (R-peaks) much more than small ones
% ============================================================

ecg_squared = ecg_diff .^ 2;

% ============================================================
% STEP 3: MOVING WINDOW INTEGRATION
% Smooth the squared signal using a sliding average window
% Window size = 150ms worth of samples (standard Pan-Tompkins)
% This merges the Q, R, S components into one broad bump
% ============================================================

window_size = round(0.150 * fs);      % 150 milliseconds = ~54 samples at 360Hz
ecg_mwi     = movmean(ecg_squared, window_size);

% ============================================================
% STEP 4: ADAPTIVE THRESHOLDING
% Instead of a fixed threshold, we adapt based on signal level
% Threshold = 40% of the maximum value in the integrated signal
% Any peak above this threshold is considered an R-peak candidate
% ============================================================

threshold   = 0.4 * max(ecg_mwi);

% ============================================================
% STEP 5: FIND PEAKS ABOVE THRESHOLD
% findpeaks finds local maxima in the signal
% MinPeakHeight  = only consider peaks above our threshold
% MinPeakDistance = minimum 200ms between peaks (prevents double detection)
%                   A human heart cannot beat faster than 300 BPM
%                   so peaks must be at least 200ms apart
% ============================================================

min_distance = round(0.200 * fs);     % 200ms minimum between beats

[~, r_peaks] = findpeaks(ecg_mwi, ...
    'MinPeakHeight',   threshold, ...
    'MinPeakDistance', min_distance);

% ============================================================
% STEP 6: REFINE PEAK LOCATIONS
% The integrated signal is smoother than the original
% So the detected location might be slightly off
% We search within ±50ms around each detected peak
% and find the true maximum in the ORIGINAL filtered signal
% ============================================================

search_window = round(0.050 * fs);    % 50ms search window

for i = 1:length(r_peaks)
    % Define search range around detected peak
    left  = max(1, r_peaks(i) - search_window);
    right = min(length(ecg_filtered), r_peaks(i) + search_window);

    % Find the actual maximum in original signal within this range
    [~, local_max] = max(ecg_filtered(left:right));
    r_peaks(i) = left + local_max - 1;
end

% ============================================================
% STEP 7: CALCULATE RR INTERVALS AND HEART RATE
% RR interval = time between two consecutive R-peaks
% Heart rate  = 60 / average RR interval (converts to BPM)
% ============================================================

if length(r_peaks) >= 2
    % diff(r_peaks) gives distance in samples between peaks
    % dividing by fs converts samples to seconds
    rr_intervals = diff(r_peaks) / fs;
    heart_rate   = 60 / mean(rr_intervals);
else
    % Safety check if fewer than 2 peaks detected
    rr_intervals = 0;
    heart_rate   = 0;
    warning('Less than 2 peaks detected. Check signal quality.');
end

end