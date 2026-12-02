%% Exercise 2 - Find Two Frequencies with the FFT
% Lecture 5 Fourier Assignment - Digital Signal Processing, Savonia
% Author: Hossam Ragab

clear; clc; close all;

fs = 200;                 % Sampling frequency [Hz]
T  = 1;                   % Recording length [s]
t  = 0:1/fs:T-1/fs;

x = 0.8*sin(2*pi*15*t) + 0.4*sin(2*pi*40*t);

%% Time domain
figure('Name', 'Time domain');
plot(t, x, 'LineWidth', 1);
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('Signal x(t) = 0.8 sin(2\pi 15t) + 0.4 sin(2\pi 40t)');
exportgraphics(gcf, 'two-frequency-time.png');

%% Single-sided amplitude spectrum
N  = length(x);
Y  = fft(x);
P2 = abs(Y/N);
P1 = P2(1:N/2+1);
P1(2:end-1) = 2*P1(2:end-1);
f  = fs*(0:N/2)/N;

figure('Name', 'Spectrum');
stem(f, P1, 'filled', 'MarkerSize', 3);
grid on;
xlabel('Frequency (Hz)');
ylabel('Amplitude');
title('Single-sided amplitude spectrum (f_s = 200 Hz, N = 200)');
exportgraphics(gcf, 'two-frequency-spectrum.png');

%% Peaks and bin spacing
[pk, idx] = maxk(P1, 2);
[fpk, order] = sort(f(idx));
pk = pk(order);
fprintf('N = %d samples, bin spacing df = fs/N = %d/%d = %.2f Hz\n', N, fs, N, fs/N);
for i = 1:2
    fprintf('Peak %d: f = %.2f Hz, amplitude = %.3f\n', i, fpk(i), pk(i));
end
