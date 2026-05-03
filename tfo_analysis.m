%% EEC 284 Assignment 3 Problem 2
% TFO Signal Analysis
% Author: Terisa Le
% Instructions:
%   - Complete all "TODO" sections
%   - Do not modify function signatures
%   - Submit this file with all functions completed and working

clc; clear;

%% File Path and Macros
filename = 'tfo_dataset.csv';  % TODO: Replace with your actual file path
Fs = 8000;  % Sampling frequency in Hz
SSD = [ 1.5, 3, 4.5, 7, 10 ];   % Source-to-Detector Distances

%% Load Data from D4
T = readtable(filename);
detector_data = [T.ch4Volts]';
D4 = detector_data;

%% Estimate Carrier Frequencies from D4
[f1, f2] = estimate_carrier_frequencies(detector_data, Fs);
fprintf('Estimated carrier frequencies: f1 = %.2f Hz, f2 = %.2f Hz\n', f1, f2);

%% Demodulate with I/Q Method
WL1_D4_demod = iq_demodulate(D4, f1, Fs);
WL2_D4_demod = iq_demodulate(D4, f2, Fs);

%% Down-Sample WL1 and WL2 by 100x for performance
WL1_D4_down=downsample(WL1_D4_demod',100)';
WL2_D4_down=downsample(WL2_D4_demod',100)';

%% Plot spectrogram for channel 4 wavelength λ2
plot_spectrogram(WL2_D4_down, Fs/100, 60, 0.5);





%% ----------------------------- Local Functions ----------------------------

function [f1, f2] = estimate_carrier_frequencies(signal, Fs)
    % TODO: Use FFT to find two dominant carrier frequencies
    % Inputs:
    %   signal - 1D signal from any detector
    %   Fs - sampling rate in Hz
    % Output:
    %   f1 - estimated carrier frequency 1
    %   f2 - estimated carrier frequency 2

    s_length = length(signal);
 
    %magnitude spectrum
    MS = abs(fft(signal, s_length));
    MS = MS(1:floor(s_length/2) + 1);
    freq = (0:floor(s_length/2)) * (Fs/s_length);
    MS(1:find(freq>=100, 1, 'first')) = 0;
 
    % get first dominant peak
    [~, peak1] = max(MS);
    f1_candidate = freq(peak1);
 
    % get rid of +-50 Hz signals around the first peak = isolate the second
    MS2 = MS;
    MS2(max(1, peak1 - (50/(Fs/s_length))):min(length(MS), peak1 + (50/(Fs/s_length)))) = 0;
 
    % get second dominant peak
    [~, peak2] = max(MS2);
    f2_candidate = freq(peak2);
 
    f1 = min(f1_candidate, f2_candidate);
    f2 = max(f1_candidate, f2_candidate);


end

function demod = iq_demodulate(signal, fc, Fs)
    % TODO: Perform I/Q demodulation of input signal
    % Inputs:
    %   signal - 1D signal to demodulate
    %   fc - carrier frequency to demodulate
    %   Fs - sampling rate
    % Output:
    %   demod - demodulated signal envelope via sqrt(I^2 + Q^2)
    s_length = length(signal);
    time = (0: s_length-1)/Fs;
    I = signal.*cos(2*pi*fc*time);
    Q = signal.*sin(2*pi*fc*time);
    filtered_I = lowpass_filter(I, 15, Fs);
    filtered_Q = lowpass_filter(Q, 15, Fs);

    demod = sqrt(filtered_I.^2 + filtered_Q.^2);


end

function filtered = lowpass_filter(data, cutoff, Fs)
    % TODO: Apply low-pass filtering for I/Q demodulation
    % Inputs:
    %   data   - 1D signal to demodulate
    %   cutoff - Cutoff frequency for low-pass in Hz (use 15Hz here)
    %   Fs     - Sampling rate in Hz
    % Output:
    %   filtered - Filtered version of input
    
    filtered = lowpass(data, cutoff, Fs);

end

function plot_spectrogram(signal, Fs, window_sec, overlap)
    % TODO: Plot spectrogram of input 1D signal
    % Requirements:
    %   - Frequency on x-axis, time on y-axis
    %   - Spectrum type: 'power'
    %   - X-axis limit: [0, 5] Hz
    % Inputs:
    %   signal        - A 1D signal
    %   Fs          - Sampling frequency (e.g., 80 Hz after downsampling)
    %   window_sec  - Window size in seconds (e.g., 60)
    %   overlap     - Fractional overlap (e.g., 0.5)
 
    window_length = window_sec * Fs;      %also # of samples
    overlap_samples = window_length*overlap;   
    [sig, freq, time] = spectrogram(signal, window_length, overlap_samples, window_length, Fs, 'power');
 
    freq_plot = freq(freq <= 5);
    signal_in_dB = 10 * log10(abs(sig(freq <= 5, :)));
 
    figure;
    imagesc(freq_plot, time , signal_in_dB');         
    axis xy;
 
    colorbar;
    xlabel('Frequency (Hz)');
    ylabel('Time (sec)');
    title('Power (dB) Spectrogram');
    xlim([0, 5]);

end