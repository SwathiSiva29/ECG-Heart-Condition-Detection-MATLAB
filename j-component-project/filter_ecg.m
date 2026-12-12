function [ecg_filtered, ecg_baseline, ecg_highfreq] = filter_ecg(ecg_raw, fs)
% filter_ecg.m - Removes noise from raw ECG signal

% STEP 1: Remove baseline wander (high-pass filter)
hp_cutoff    = 0.5;
hp_norm      = hp_cutoff / (fs/2);
[b_hp, a_hp] = butter(2, hp_norm, 'high');
ecg_baseline = filtfilt(b_hp, a_hp, ecg_raw);

% STEP 2: Remove high frequency noise (low-pass filter)
lp_cutoff    = 40;
lp_norm      = lp_cutoff / (fs/2);
[b_lp, a_lp] = butter(4, lp_norm, 'low');
ecg_highfreq = filtfilt(b_lp, a_lp, ecg_baseline);

% STEP 3: Remove 50Hz powerline interference (notch filter)
notch_freq   = 50;
notch_bw     = 1;
notch_norm   = notch_freq / (fs/2);
bw_norm      = notch_bw / (fs/2);
[b_notch, a_notch] = iirnotch(notch_norm, bw_norm);
ecg_filtered = filtfilt(b_notch, a_notch, ecg_highfreq);

% STEP 4: Normalize
ecg_filtered = ecg_filtered / max(abs(ecg_filtered));

end