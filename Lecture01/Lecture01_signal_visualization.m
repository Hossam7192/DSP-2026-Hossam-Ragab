%% Assignment 01 - Signal Visualization with MATLAB
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam
%
% Tasks:
%  1) Sine wave: A = 1, f = 5 Hz, 1 second
%  2) Compare frequencies 2, 5, 10 Hz          -> frequency_comparison.png
%  3) Compare amplitudes 0.5, 1, 2 (same f)    -> amplitude_comparison.png
%  4) Clean vs noisy sine wave                 -> clean_vs_noisy_signal.png

clear; clc; close all;

%% Common settings
fs = 1000;              % Sampling frequency [Hz] (much higher than 10 Hz)
T  = 1;                 % Duration [s]
t  = 0:1/fs:T;          % Time vector from 0 to 1 s

%% Task 1: Sine wave (A = 1, f = 5 Hz, 1 s)
A = 1;
f = 5;
x = A * sin(2*pi*f*t);

figure("Name", "Task 1 - Sine wave");
plot(t, x, "LineWidth", 1.5);
title("Sine wave: A = 1, f = 5 Hz");
xlabel("Time [s]");
ylabel("Amplitude");
grid on;
exportgraphics(gcf, "sine_wave_5Hz.png");

%% Task 2: Compare different frequencies (2, 5, 10 Hz)
freqs = [2 5 10];

fig2 = figure("Name", "Task 2 - Frequency comparison");
for k = 1:numel(freqs)
    subplot(3, 1, k);
    plot(t, sin(2*pi*freqs(k)*t), "LineWidth", 1.5);
    title(sprintf("Sine wave, f = %d Hz (A = 1)", freqs(k)));
    xlabel("Time [s]");
    ylabel("Amplitude");
    ylim([-1.2 1.2]);
    grid on;
end
exportgraphics(fig2, "frequency_comparison.png");

%% Task 3: Compare different amplitudes (0.5, 1, 2), same frequency
amps = [0.5 1 2];
f3   = 5;               % Same frequency for all three signals

fig3 = figure("Name", "Task 3 - Amplitude comparison");
for k = 1:numel(amps)
    subplot(3, 1, k);
    plot(t, amps(k) * sin(2*pi*f3*t), "LineWidth", 1.5);
    title(sprintf("Sine wave, A = %.1f (f = %d Hz)", amps(k), f3));
    xlabel("Time [s]");
    ylabel("Amplitude");
    ylim([-2.2 2.2]);    % Same y-axis for all, so the sizes can be compared
    grid on;
end
exportgraphics(fig3, "amplitude_comparison.png");

%% Task 4: Add noise
rng(0);                                   % Fixed seed -> same noise every run
x_clean = sin(2*pi*5*t);                  % Clean 5 Hz sine wave
noise   = 0.3 * randn(size(t));           % Gaussian noise, std = 0.3
x_noisy = x_clean + noise;                % Noisy signal

fig4 = figure("Name", "Task 4 - Clean vs noisy");
subplot(2, 1, 1);
plot(t, x_clean, "LineWidth", 1.5);
title("Clean signal (5 Hz sine)");
xlabel("Time [s]");
ylabel("Amplitude");
ylim([-2 2]);
grid on;

subplot(2, 1, 2);
plot(t, x_noisy);
title("Noisy signal (5 Hz sine + Gaussian noise, \sigma = 0.3)");
xlabel("Time [s]");
ylabel("Amplitude");
ylim([-2 2]);
grid on;
exportgraphics(fig4, "clean_vs_noisy_signal.png");

%% Task 5: Figures are saved above with exportgraphics
fprintf("Saved: frequency_comparison.png, amplitude_comparison.png, clean_vs_noisy_signal.png\n");
