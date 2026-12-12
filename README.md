# ECG Signal Analysis and Heart Condition Detection System

## Project Overview

This project is a MATLAB-based ECG (Electrocardiogram) Signal Analysis and Heart Condition Detection System. It processes ECG signals, removes unwanted noise, detects R-peaks, extracts important cardiac features, and classifies ECG signals into different heart conditions.

The system uses digital signal processing techniques and rule-based classification to analyze ECG patterns and provide a visual representation of the analysis results through a graphical user interface (GUI).

## Key Features

- **ECG Signal Generation:** Generates synthetic ECG signals representing different heart conditions.
- **Noise Removal:** Uses high-pass, low-pass, and notch filters to remove baseline wander, high-frequency noise, and 50 Hz power-line interference.
- **R-Peak Detection:** Implements the Pan-Tompkins algorithm to detect R-peaks in ECG signals.
- **Feature Extraction:** Extracts eight important ECG features:
  - Mean RR Interval
  - SDNN
  - RMSSD
  - Mean Heart Rate
  - QRS Width
  - ST Elevation
  - Peak Amplitude
  - Beat Regularity
- **Heart Condition Classification:** Classifies ECG signals into four categories:
  - Normal
  - Arrhythmia
  - ST Elevation (STEMI)
  - Bundle Branch Block (BBB)
- **Graphical User Interface:** Displays ECG waveforms, detected R-peaks, extracted features, classification results, and confidence scores.

## Technologies Used

- MATLAB
- Digital Signal Processing (DSP)
- ECG Signal Processing
- Pan-Tompkins Algorithm
- Signal Filtering
- Feature Extraction
- Rule-Based Classification
- MATLAB GUI

## Project Structure

```text
j-component-project/
│
├── ecg_gui.m
├── generate_ecg.m
├── filter_ecg.m
├── detect_peaks.m
├── extract_features.m
└── classify_condition.m
```

## How It Works

1. Generate an ECG signal for a selected condition.
2. Apply digital filters to remove noise.
3. Detect R-peaks using the Pan-Tompkins algorithm.
4. Calculate important ECG features.
5. Classify the signal using predefined clinical feature thresholds.
6. Display the ECG waveform, feature analysis, and classification result in the GUI.

## How to Run

1. Install MATLAB.
2. Download or clone this repository.
3. Open the project folder in MATLAB.
4. Run `ecg_gui.m`.
5. Select an ECG condition from the dropdown menu.
6. Click the ANALYZE button to view the results.

## Project Objective

The main objective is to demonstrate how digital signal processing and feature-based classification techniques can be used for ECG signal analysis and automated heart condition detection.

## Disclaimer

This project is developed for educational and academic demonstration purposes. It uses synthetically generated ECG signals and rule-based classification. It is not a clinically validated diagnostic system and should not be used for medical diagnosis or treatment decisions.
