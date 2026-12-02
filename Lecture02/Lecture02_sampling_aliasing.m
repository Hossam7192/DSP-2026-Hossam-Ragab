%% Lecture 02 - Sampling and Aliasing Investigation
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam
%
% Original signal: 10 Hz sine wave, 1 second.
% Sampling frequencies tested: 15, 20, 25, 50 and 100 Hz.

clear; clc; close all;

%% Task 1 - "Continuous" original signal
f0     = 10;                 % Signal frequency [Hz]
T      = 1;                  % Duration [s]
fs_c   = 10000;              % Very high rate -> looks continuous
t_c    = 0:1/fs_c:T;         % Fine time vector
x_c    = sin(2*pi*f0*t_c);   % "Continuous" signal

figure("Name", "Original signal");
plot(t_c, x_c, "b", "LineWidth", 1.5);
title("Original signal: 10 Hz sine wave (approx. continuous, f_s = 10 kHz)");
xlabel("Time [s]");
ylabel("Amplitude");
legend("x(t) = sin(2\pi\cdot10\cdott)", "Location", "northeast");
ylim([-1.3 1.3]);
grid on;
exportgraphics(gcf, "original_signal.png");

%% Task 2 - Sample with different sampling frequencies
fs_list = [15 20 25 50 100];

% Overview figure with 5 subplots
figAll = figure("Name", "All sampling frequencies", "Position", [100 100 900 1100]);

for k = 1:numel(fs_list)
    fs = fs_list(k);
    Ts = 1/fs;                       % Sampling period
    n  = 0:floor(T*fs);              % Sample index
    t_s = n*Ts;                      % Sample times
    x_s = sin(2*pi*f0*t_s);          % Sampled values

    % Apparent (alias) frequency: distance to the nearest multiple of fs
    f_alias = abs(f0 - fs*round(f0/fs));

    % --- Separate figure for each fs (required file names) ---
    fig = figure("Name", sprintf("Sampling at %d Hz", fs));
    plotSampling(t_c, x_c, t_s, x_s, fs, Ts, f_alias);
    exportgraphics(fig, sprintf("sampling_%dHz.png", fs));

    % --- Same plot as a subplot in the overview figure ---
    figure(figAll);
    subplot(numel(fs_list), 1, k);
    plotSampling(t_c, x_c, t_s, x_s, fs, Ts, f_alias);

    fprintf("fs = %3d Hz | Ts = %.4f s | samples/period = %4.1f | apparent f = %4.1f Hz\n", ...
            fs, Ts, fs/f0, f_alias);
end
exportgraphics(figAll, "sampling_all.png");

%% Task 3 - Nyquist analysis
fs_min = 2*f0;
fprintf("\nNyquist: fs_min = 2 * fmax = 2 * %d Hz = %d Hz\n", f0, fs_min);
fprintf("fs > %d Hz (strictly) is needed: 25, 50 and 100 Hz satisfy it.\n", fs_min);

%% Local function: one sampling plot
function plotSampling(t_c, x_c, t_s, x_s, fs, Ts, f_alias)
    plot(t_c, x_c, "b", "LineWidth", 1); hold on;
    stem(t_s, x_s, "r", "filled", "MarkerSize", 4);
    plot(t_s, x_s, "r--", "LineWidth", 1);   % What the samples "look like"
    hold off;
    title(sprintf("f_s = %d Hz (T_s = %.3f s, %.1f samples/period, apparent f = %.0f Hz)", ...
          fs, Ts, fs/10, f_alias));
    xlabel("Time [s]");
    ylabel("Amplitude");
    legend("Original 10 Hz signal", "Samples", "Line through samples", ...
           "Location", "eastoutside");
    ylim([-1.3 1.3]);
    grid on;
end
