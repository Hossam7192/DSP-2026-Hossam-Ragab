%% Lecture 04 - MATLAB Assignment on Z-Transform and Sample Delays
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab
%
% Based on the teacher's code. Figures are saved as PNG for GitHub.

clear; clc; close all;

%% Part 1: A signal and its Z-transform
% x[0] = 1, x[1] = 2, x[2] = 1  ->  X(z) = 1 + 2z^-1 + z^-2
x = [1 2 1];
n = 0:length(x)-1;

% Delay the signal by one sample
xDelayed = [0 x];
nDelayed = 0:length(xDelayed)-1;

figure;
subplot(2,1,1);
stem(n, x, 'filled');
title('Original Signal x[n]   (X(z) = 1 + 2z^{-1} + z^{-2})');
xlabel('Sample n'); ylabel('Amplitude');
xlim([-0.5 4.5]); ylim([0 2.5]);
grid on;

subplot(2,1,2);
stem(nDelayed, xDelayed, 'filled');
title('One-Sample Delay x[n-1]   (z^{-1}X(z) = z^{-1} + 2z^{-2} + z^{-3})');
xlabel('Sample n'); ylabel('Amplitude');
xlim([-0.5 4.5]); ylim([0 2.5]);
grid on;
exportgraphics(gcf, 'part1_original_and_delayed.png');

%% Part 2: A system with one sample delay
% y[n] = 0.5x[n] + 0.5x[n-1]  ->  H(z) = 0.5 + 0.5z^-1
b = [0.5 0.5];
a = 1;

% Add one zero to show the final output sample
xInput  = [x 0];
y       = filter(b, a, xInput);
nOutput = 0:length(y)-1;

figure;
subplot(2,1,1);
stem(nOutput, xInput, 'filled');
title('Input x[n]');
xlabel('Sample n'); ylabel('Amplitude');
ylim([0 2.5]);
grid on;

subplot(2,1,2);
stem(nOutput, y, 'filled');
title('Output y[n],  H(z) = 0.5 + 0.5z^{-1}');
xlabel('Sample n'); ylabel('Amplitude');
ylim([0 2.5]);
grid on;
exportgraphics(gcf, 'part2_output_b05_05.png');

disp('Output samples, H(z) = 0.5 + 0.5z^-1:');
disp(y);

%% Task 6: Change the system to H(z) = 0.8 + 0.2z^-1
b2 = [0.8 0.2];
y2 = filter(b2, a, xInput);

figure;
subplot(2,1,1);
stem(nOutput, xInput, 'filled');
title('Input x[n]');
xlabel('Sample n'); ylabel('Amplitude');
ylim([0 2.5]);
grid on;

subplot(2,1,2);
stem(nOutput, y, 'filled'); hold on;
stem(nOutput + 0.1, y2, 'filled', 'r');     % small shift so both are visible
hold off;
title('Output y[n]: H(z) = 0.5 + 0.5z^{-1} vs H(z) = 0.8 + 0.2z^{-1}');
xlabel('Sample n'); ylabel('Amplitude');
legend('b = [0.5 0.5]', 'b = [0.8 0.2]', 'Location', 'northeast');
ylim([0 2.5]);
grid on;
exportgraphics(gcf, 'task6_output_b08_02.png');

disp('Output samples, H(z) = 0.8 + 0.2z^-1:');
disp(y2);
