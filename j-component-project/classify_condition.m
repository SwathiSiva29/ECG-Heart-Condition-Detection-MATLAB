function [condition, confidence, details] = classify_condition(features)
% classify_condition.m - Classifies ECG into 4 heart conditions
%
% INPUT:
%   features - 1x8 array from extract_features.m
% OUTPUTS:
%   condition  - diagnosed condition string
%   confidence - confidence percentage
%   details    - clinical explanation

% Unpack features
mean_rr        = features(1);
sdnn           = features(2);
rmssd          = features(3);
mean_hr        = features(4);
qrs_width      = features(5);
st_elevation   = features(6);
peak_amplitude = features(7);
regularity     = features(8);

% ============================================================
% SCORES
% ============================================================
score_normal       = 0;
score_arrhythmia   = 0;
score_st_elevation = 0;
score_bbb          = 0;

% ============================================================
% RULE SET 1: NORMAL
% ============================================================

% Heart rate in range
if mean_hr >= 50 && mean_hr <= 160
    score_normal = score_normal + 20;
end

% Regularity above 0.30
if regularity >= 0.30
    score_normal = score_normal + 20;
end

% Narrow QRS — ONLY give points if truly narrow
if qrs_width >= 0.06 && qrs_width <= 0.09
    score_normal = score_normal + 30;
elseif qrs_width > 0.09
    % Penalize normal score for wide QRS
    score_normal = score_normal - 20;
end

% ST near baseline
if abs(st_elevation) <= 0.10
    score_normal = score_normal + 30;
end

% ============================================================
% RULE SET 2: ARRHYTHMIA
% ============================================================

% Extremely high SDNN
if sdnn > 0.20
    score_arrhythmia = score_arrhythmia + 40;
end

% Extremely high RMSSD
if rmssd > 0.25
    score_arrhythmia = score_arrhythmia + 40;
end

% Low regularity
if regularity < 0.50
    score_arrhythmia = score_arrhythmia + 20;
end

% ============================================================
% RULE SET 3: ST ELEVATION
% ============================================================

% Moderate ST elevation
if st_elevation > 0.08
    score_st_elevation = score_st_elevation + 40;
end

% Strong ST elevation
if st_elevation > 0.15
    score_st_elevation = score_st_elevation + 40;
end

% Reasonable regularity
if regularity >= 0.25
    score_st_elevation = score_st_elevation + 20;
end

% ============================================================
% RULE SET 4: BUNDLE BRANCH BLOCK
% ============================================================

% Wide QRS > 0.09s (strong indicator)
if qrs_width > 0.09
    score_bbb = score_bbb + 60;
end

% Very wide QRS > 0.12s
if qrs_width > 0.12
    score_bbb = score_bbb + 40;
end

% Regular rhythm expected in BBB
if regularity >= 0.70
    score_bbb = score_bbb + 30;
end

% Normal ST level in BBB
if abs(st_elevation) <= 0.10
    score_bbb = score_bbb + 20;
end
% ============================================================
% RULE SET 2: ARRHYTHMIA
% Very high SDNN and RMSSD are the strongest indicators
% ============================================================

% Extremely high SDNN (> 0.20)
if sdnn > 0.20
    score_arrhythmia = score_arrhythmia + 40;
end

% Extremely high RMSSD (> 0.25)
if rmssd > 0.25
    score_arrhythmia = score_arrhythmia + 40;
end

% Low regularity
if regularity < 0.50
    score_arrhythmia = score_arrhythmia + 20;
end

% ============================================================
% RULE SET 3: ST ELEVATION
% Key: ST elevation value must be clearly positive
% ============================================================

% Moderate ST elevation
if st_elevation > 0.08
    score_st_elevation = score_st_elevation + 40;
end

% Strong ST elevation
if st_elevation > 0.15
    score_st_elevation = score_st_elevation + 40;
end

% Reasonable regularity
if regularity >= 0.25
    score_st_elevation = score_st_elevation + 20;
end

% ============================================================
% RULE SET 4: BUNDLE BRANCH BLOCK
% ============================================================

% Wide QRS (> 0.10s)
if qrs_width > 0.10
    score_bbb = score_bbb + 50;
end

% Very wide QRS
if qrs_width > 0.14
    score_bbb = score_bbb + 40;
end

% Some regularity expected
if regularity >= 0.25
    score_bbb = score_bbb + 10;
end

% ============================================================
% DECISION
% ============================================================

scores = [score_normal, score_arrhythmia, ...
          score_st_elevation, score_bbb];

labels = {'Normal', 'Arrhythmia', ...
          'ST Elevation (STEMI)', 'Bundle Branch Block'};

[max_score, idx] = max(scores);
condition        = labels{idx};

% Confidence
sorted_scores = sort(scores, 'descend');
gap           = sorted_scores(1) - sorted_scores(2);
confidence    = min(100, max_score * 0.5 + gap * 1.0);
confidence    = round(confidence);

% Details
details = sprintf([...
    'Diagnosis  : %s\n' ...
    'Confidence : %d%%\n' ...
    '-----------------------------\n' ...
    'Heart Rate : %.1f BPM\n' ...
    'Regularity : %.2f (1=perfect)\n' ...
    'QRS Width  : %.3f s\n' ...
    'ST Level   : %.3f mV\n' ...
    'SDNN       : %.4f s\n' ...
    'RMSSD      : %.4f s\n' ...
    '-----------------------------\n' ...
    'Scores: Normal=%d Arrhy=%d ST=%d BBB=%d'], ...
    condition, confidence, ...
    mean_hr, regularity, qrs_width, st_elevation, ...
    sdnn, rmssd, ...
    score_normal, score_arrhythmia, ...
    score_st_elevation, score_bbb);

end