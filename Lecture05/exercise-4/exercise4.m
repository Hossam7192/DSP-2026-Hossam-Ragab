%% Exercise 4 - Compare the DTFT and DFT
% Lecture 5 Fourier Assignment - Digital Signal Processing, Savonia
% Author: Hossam Ragab

clear; clc; close all;

x = [1 1 1 1];
n = 0:length(x)-1;

%% DTFT at 1000 frequencies between -pi and pi
w = linspace(-pi, pi, 1000);
X = x * exp(-1j * (n.' * w));

%% DFT with 4 and 64 points
X4  = fft(x, 4);
X64 = fft(x, 64);

% DFT bin k is at w = 2*pi*k/N. Shift so the bins lie in [-pi, pi)
w4  = 2*pi*(0:3)/4;    w4(w4 >= pi)   = w4(w4 >= pi)   - 2*pi;
w64 = 2*pi*(0:63)/64;  w64(w64 >= pi) = w64(w64 >= pi) - 2*pi;

figure('Name', 'DTFT vs DFT', 'Position', [100 100 900 500]);
plot(w, abs(X), 'b', 'LineWidth', 1.5); hold on;
stem(w64, abs(X64), 'g', 'MarkerSize', 3);
stem(w4, abs(X4), 'r', 'filled', 'LineWidth', 1.5, 'MarkerSize', 8);
xline([-pi/2 pi/2], 'k:');
hold off;
grid on;
xlim([-pi pi]);
xticks(-pi:pi/2:pi);
xticklabels({'-\pi', '-\pi/2', '0', '\pi/2', '\pi'});
xlabel('Angular frequency (rad/sample)');
ylabel('Magnitude');
title('x[n] = [1 1 1 1]: DTFT vs fft(x,4) and fft(x,64)');
legend('DTFT |X(e^{j\omega})|', '|fft(x,64)|', '|fft(x,4)|', 'Location', 'northeast');
exportgraphics(gcf, 'dtft-dft-comparison.png');

%% Print values
disp('|fft(x,4)| = '); disp(abs(X4));
fprintf('Number of points: fft(x,4) -> %d, fft(x,64) -> %d\n', numel(X4), numel(X64));
% DTFT magnitude at a few special frequencies
for wt = [0 pi/2 pi]
    fprintf('|X(e^jw)| at w = %.3f rad/sample: %.4f\n', wt, abs(sum(x .* exp(-1j*wt*n))));
end
