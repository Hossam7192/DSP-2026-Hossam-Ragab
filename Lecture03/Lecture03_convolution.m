%% Lecture 03 - Discrete-Time Signal Operations and Convolution
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab

clear;
close all;
clc;

% Use the same random noise each time
rng(1);

%% Create a clean discrete-time signal
n     = 0:100;
clean = sin(0.1*pi*n);          % Period = 2*pi/(0.1*pi) = 20 samples

%% Add noise
noise    = 0.4*randn(size(n));
measured = clean + noise;

%% Display the clean and noisy signals
figure;
plot(n, clean, 'b', 'LineWidth', 1.5);
hold on;
plot(n, measured, 'Color', [0.6 0.6 0.6]);
grid on;
xlabel('Sample index n');
ylabel('Amplitude');
title('Clean and Noisy Signals');
legend('Clean Signal', 'Noisy Signal');

%% Task 1: Amplitude scaling
scaled = 2*measured;            % Every sample is multiplied by 2

figure;
plot(n, measured, 'Color', [0.5 0.5 0.5], 'LineWidth', 1);
hold on;
plot(n, scaled, 'r', 'LineWidth', 1.2);
grid on;
xlabel('Sample index n');
ylabel('Amplitude');
title('Task 1: Amplitude Scaling (scaled = 2 \cdot measured)');
legend('Noisy signal x[n]', 'Scaled signal 2x[n]');
exportgraphics(gcf, 'signal_operations.png');

%% Task 2: Signal delay
delay   = 5;
delayed = [zeros(1, delay), measured];   % y[n] = x[n - 5]: 5 zeros in front

n_measured = 0:length(measured)-1;
n_delayed  = 0:length(delayed)-1;

figure;
stem(n_measured, measured, 'Color', [0.5 0.5 0.5], 'MarkerSize', 3);
hold on;
stem(n_delayed, delayed, 'm', 'MarkerSize', 3);
grid on;
xlim([0 40]);                             % Zoom in so the shift is easy to see
xlabel('Sample index n');
ylabel('Amplitude');
title('Task 2: Signal Delay by 5 Samples (y[n] = x[n-5])');
legend('Noisy signal x[n]', 'Delayed signal x[n-5]');
exportgraphics(gcf, 'signal_delay.png');

%% Task 3: Five-point moving-average filter
h5        = ones(1,5)/5;                  % Impulse response h[n]
filtered5 = conv(measured, h5, 'same');   % Same length as the input

figure;
plot(n, clean, 'b', 'LineWidth', 1.5);
hold on;
plot(n, measured, 'Color', [0.7 0.7 0.7]);
plot(n, filtered5, 'r', 'LineWidth', 1.5);
grid on;
xlabel('Sample index n');
ylabel('Amplitude');
title('Task 3: Noise Filtering with a 5-Point Moving Average');
legend('Clean signal', 'Noisy signal', '5-point filtered');
exportgraphics(gcf, 'noise_filtering.png');

%% Task 4: Compare two filter lengths
h15        = ones(1,15)/15;
filtered15 = conv(measured, h15, 'same');

figure;
plot(n, clean, 'b', 'LineWidth', 1.5);
hold on;
plot(n, measured, ':', 'Color', [0.6 0.6 0.6]);
plot(n, filtered5, 'r-', 'LineWidth', 1.5);
plot(n, filtered15, 'k--', 'LineWidth', 1.8);
grid on;
xlabel('Sample index n');
ylabel('Amplitude');
title('Task 4: 5-Point vs 15-Point Moving-Average Filter');
legend('Clean signal', 'Noisy signal', '5-point filtered', '15-point filtered');
exportgraphics(gcf, 'filter_comparison.png');

%% Numbers to support the README answers
% Error compared with the clean signal (lower = closer to the clean signal)
inner = 8:94;   % Ignore the edges, where 'same' convolution uses zero padding
rmse = @(x) sqrt(mean((x(inner) - clean(inner)).^2));
fprintf('RMS error vs clean signal (samples 8-94):\n');
fprintf('  Noisy signal      : %.3f\n', rmse(measured));
fprintf('  5-point filtered  : %.3f\n', rmse(filtered5));
fprintf('  15-point filtered : %.3f\n', rmse(filtered15));

% Gain of each filter at the signal frequency w = 0.1*pi
w = 0.1*pi;
g5  = abs(sum(h5  .* exp(-1j*w*(0:4))));
g15 = abs(sum(h15 .* exp(-1j*w*(0:14))));
fprintf('\nGain at the signal frequency (1 = no change):\n');
fprintf('  5-point filter  : %.2f\n', g5);
fprintf('  15-point filter : %.2f\n', g15);
fprintf('\nPeak amplitude (samples 8-94): clean = %.2f, 5-pt = %.2f, 15-pt = %.2f\n', ...
    max(abs(clean(inner))), max(abs(filtered5(inner))), max(abs(filtered15(inner))));
