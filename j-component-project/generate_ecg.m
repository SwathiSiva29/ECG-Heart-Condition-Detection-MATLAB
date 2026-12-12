function [ecg_signal, fs, label] = generate_ecg(condition, duration_sec)
% generate_ecg.m - Generates synthetic ECG for 4 heart conditions

fs  = 360;
t   = 0 : 1/fs : duration_sec;
N   = length(t);
label = condition;

    function beat = make_beat(fs, hr, p_amp, qrs_amp, t_amp, qrs_width)
        beat_len = round(fs * 60 / hr);
        beat     = zeros(1, beat_len);
        time_b   = (0:beat_len-1) / fs;

        % P wave
        p_center = 0.10;
        beat = beat + p_amp * exp(-((time_b-p_center).^2)/(2*(0.025^2)));

        % Q wave
        q_center = 0.20;
        beat = beat - 0.1*abs(qrs_amp) * exp(-((time_b-q_center).^2)/(2*(0.008^2)));

        % R peak
        r_center = 0.22;
        beat = beat + qrs_amp * exp(-((time_b-r_center).^2)/(2*(qrs_width^2)));

        % S wave
        s_center = 0.25;
        beat = beat - 0.15*abs(qrs_amp) * exp(-((time_b-s_center).^2)/(2*(0.008^2)));

        % T wave
        t_center = 0.38;
        beat = beat + t_amp * exp(-((time_b-t_center).^2)/(2*(0.04^2)));
    end

    function sig = tile_beat(single_beat, total_samples, noise_level)
        reps = ceil(total_samples / length(single_beat)) + 1;
        sig  = repmat(single_beat, 1, reps);
        sig  = sig(1:total_samples);
        sig  = sig + noise_level * randn(1, total_samples);
    end

switch lower(condition)

    case 'normal'
        % 72 BPM regular rhythm
        hr   = 72;
        beat = make_beat(fs, hr, 0.15, 1.0, 0.35, 0.010);
        ecg_signal = tile_beat(beat, N, 0.02);

    case 'arrhythmia'
        % Irregular rhythm - different BPM for each beat
        hr_values = [65, 105, 58, 115, 72, 98, 60, 88];
        ecg_signal = [];
        for i = 1:length(hr_values)
            b = make_beat(fs, hr_values(i), 0.12, 0.9, 0.30, 0.010);
            ecg_signal = [ecg_signal, b];
        end
        reps = ceil(N / length(ecg_signal)) + 1;
        ecg_signal = repmat(ecg_signal, 1, reps);
        ecg_signal = ecg_signal(1:N);
        ecg_signal = ecg_signal + 0.03 * randn(1, N);

    case 'st_elevation'
        % 75 BPM with elevated ST segment
        hr   = 75;
        beat = make_beat(fs, hr, 0.12, 1.0, 0.60, 0.010);

        % Elevate ST segment (80ms to 150ms after R peak)
        beat_len  = length(beat);
        r_pos     = round(0.22 * fs);
        st_start  = min(r_pos + round(0.08*fs), beat_len);
        st_end    = min(r_pos + round(0.15*fs), beat_len);
        beat(st_start:st_end) = beat(st_start:st_end) + 0.35;

        ecg_signal = tile_beat(beat, N, 0.02);

    case 'bbb'
        % 68 BPM with wide notched QRS
        hr   = 68;
        beat = make_beat(fs, hr, 0.10, 1.0, 0.30, 0.040);

        % Add a strong wide notch to simulate BBB
        beat_len  = length(beat);

        % First notch — widens the R peak significantly
        notch1_start = min(round(0.215 * fs), beat_len);
        notch1_end   = min(round(0.255 * fs), beat_len);
        beat(notch1_start:notch1_end) = beat(notch1_start:notch1_end) + 0.50;

        % Second notch — creates the classic M-shape of BBB
        notch2_start = min(round(0.260 * fs), beat_len);
        notch2_end   = min(round(0.290 * fs), beat_len);
        beat(notch2_start:notch2_end) = beat(notch2_start:notch2_end) + 0.30;

        ecg_signal = tile_beat(beat, N, 0.02);
    otherwise
        error('Unknown condition: %s', condition);
end

end