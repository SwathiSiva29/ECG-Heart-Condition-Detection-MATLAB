function features = extract_features(ecg_filtered, r_peaks, rr_intervals, fs)
% extract_features.m
% Extracts 8 clinical features from a filtered ECG signal
%
% INPUTS:
%   ecg_filtered  - clean ECG signal
%   r_peaks       - sample locations of R-peaks
%   rr_intervals  - time between R-peaks in seconds
%   fs            - sampling frequency (360 Hz)
%
% OUTPUT:
%   features - a 1x8 array of extracted numbers
%              [mean_rr, sdnn, rmssd, mean_hr, qrs_width,
%               st_elevation, peak_amplitude, regularity]

% ============================================================
% FEATURE 1: MEAN RR INTERVAL (seconds)
% Average time between heartbeats
% Normal range: 0.6 to 1.2 seconds (50-100 BPM)
% ============================================================

if length(rr_intervals) >= 1
    mean_rr = mean(rr_intervals);
else
    mean_rr = 0.8;    % default normal value
end

% ============================================================
% FEATURE 2: SDNN (seconds)
% Standard Deviation of NN intervals
% Measures overall heart rate variability
% Low SDNN = rigid rhythm = possible disease
% High SDNN = very irregular = possible arrhythmia
% Normal range: 0.02 to 0.10 seconds
% ============================================================

if length(rr_intervals) >= 2
    sdnn = std(rr_intervals);
else
    sdnn = 0.05;
end

% ============================================================
% FEATURE 3: RMSSD (seconds)
% Root Mean Square of Successive Differences
% Measures beat-to-beat variability
% Very sensitive to arrhythmia
% ============================================================

if length(rr_intervals) >= 2
    successive_diff = diff(rr_intervals);         % difference between consecutive RR intervals
    rmssd = sqrt(mean(successive_diff .^ 2));     % root mean square of those differences
else
    rmssd = 0.03;
end

% ============================================================
% FEATURE 4: MEAN HEART RATE (BPM)
% Simple average heart rate
% Normal: 60-100 BPM
% Tachycardia: > 100 BPM
% Bradycardia: < 60 BPM
% ============================================================

if mean_rr > 0
    mean_hr = 60 / mean_rr;
else
    mean_hr = 75;
end

% ============================================================
% FEATURE 5: QRS WIDTH (seconds)
% Width of the QRS complex (the main spike group)
% Normal QRS width: < 0.12 seconds (120ms)
% Wide QRS (> 0.12s) = Bundle Branch Block
% We measure it at 50% of peak height for each beat
% ============================================================

qrs_widths = zeros(1, length(r_peaks));
search_win = round(0.10 * fs);        % search 100ms around each R-peak

for i = 1:length(r_peaks)
    % Get window around this R-peak
    left  = max(1, r_peaks(i) - search_win);
    right = min(length(ecg_filtered), r_peaks(i) + search_win);
    beat_segment = ecg_filtered(left:right);

    % Find 50% threshold of this beat's peak
    peak_val  = max(beat_segment);
    threshold = 0.3 * peak_val;

    % Find where signal crosses threshold (QRS boundaries)
    above_threshold = beat_segment > threshold;
    crossings = find(diff(above_threshold) ~= 0);

    if length(crossings) >= 2
        % Width = distance between first and last crossing
        qrs_widths(i) = (crossings(end) - crossings(1)) / fs;
    else
        qrs_widths(i) = 0.08;    % default normal QRS width
    end
end

qrs_width = mean(qrs_widths);

% ============================================================
% FEATURE 6: ST ELEVATION (mV)
% The ST segment is between the S wave and T wave
% Elevated ST = sign of heart attack (STEMI)
% We measure the average signal level 80-120ms after each R-peak
% Normal ST level is close to 0 (baseline)
% ============================================================

st_levels = zeros(1, length(r_peaks));
st_start  = round(0.080 * fs);       % 80ms after R-peak
st_end    = round(0.120 * fs);       % 120ms after R-peak

for i = 1:length(r_peaks)
    seg_start = r_peaks(i) + st_start;
    seg_end   = r_peaks(i) + st_end;

    % Make sure we don't go beyond signal length
    if seg_end <= length(ecg_filtered)
        st_levels(i) = mean(ecg_filtered(seg_start:seg_end));
    else
        st_levels(i) = 0;
    end
end

st_elevation = mean(st_levels);

% ============================================================
% FEATURE 7: PEAK AMPLITUDE
% Average height of R-peaks in the normalized signal
% Gives us information about signal strength and morphology
% ============================================================

peak_amplitude = mean(ecg_filtered(r_peaks));

% ============================================================
% FEATURE 8: BEAT REGULARITY (0 to 1)
% How regular/consistent the heartbeat rhythm is
% 1.0 = perfectly regular (metronome-like)
% 0.0 = completely irregular
% Calculated as: 1 - (coefficient of variation of RR intervals)
% Coefficient of variation = std/mean (normalized variability)
% ============================================================

if length(rr_intervals) >= 2 && mean_rr > 0
    cv = std(rr_intervals) / mean_rr;    % coefficient of variation
    regularity = max(0, 1 - cv);         % flip so higher = more regular
else
    regularity = 1.0;
end

% ============================================================
% PACK ALL FEATURES INTO ONE ARRAY
% Order: [mean_rr, sdnn, rmssd, mean_hr, qrs_width,
%         st_elevation, peak_amplitude, regularity]
% ============================================================

features = [mean_rr, sdnn, rmssd, mean_hr, qrs_width, ...
            st_elevation, peak_amplitude, regularity];

end