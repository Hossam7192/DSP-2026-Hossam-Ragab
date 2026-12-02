%% Exercise 3 - Investigate Spectral Leakage
% Lecture 5 Fourier Assignment - Digital Signal Processing, Savonia
% Author: Hossam Ragab

clear; clc; close all;

d  = 4;                    % <-- Replace with the LAST digit of your student number (0-9)
f2 = 13.2 + 0.17*d;        % Frequency that does not fit the 1 Hz bin grid
fs = 200;

fprintf('d = %d, f2 = 13.2 + 0.17*%d = %.2f Hz\n\n', d, d, f2);

figure('Name', 'Leakage comparison', 'Position', [100 100 900 900]);

cases = {'1-second recording', 1, 1; ...
         '4-second recording', 4, 1; ...
         '1-second recording, zero-padded to 4N', 1, 4};

for i = 1:size(cases, 1)
    name = cases{i,1}; T = cases{i,2}; pad = cases{i,3};

    t = 0:1/fs:T-1/fs;
    x = 0.8*sin(2*pi*15*t) + 0.4*sin(2*pi*f2*t);

    N    = length(x);          % Real samples
    Nfft = pad*N;              % FFT length (zero-padding if pad > 1)
    Y    = fft(x, Nfft);
    P2   = abs(Y/N);           % Divide by the REAL number of samples
    P1   = P2(1:Nfft/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    f    = fs*(0:Nfft/2)/Nfft;

    subplot(3,1,i);
    plot(f, P1, '.-', 'MarkerSize', 10); hold on;
    xline(f2, 'r--', sprintf('f_2 = %.2f Hz', f2));
    xline(15, 'k--', '15 Hz');
    hold off;
    grid on;
    xlim([5 25]); ylim([0 0.9]);
    xlabel('Frequency (Hz)');
    ylabel('Amplitude');
    title(sprintf('%s: N = %d, FFT length = %d, bin spacing = %.3f Hz', ...
        name, N, Nfft, fs/Nfft));

    % Highest value within 0.5 Hz of f2
    near = abs(f - f2) <= 0.5;
    [pk, j] = max(P1 .* near);
    fprintf('%-40s df = %.3f Hz | peak near f2: %.3f at %.2f Hz (true 0.400 at %.2f Hz)\n', ...
        name, fs/Nfft, pk, f(j), f2);
end

exportgraphics(gcf, 'leakage-comparison.png');
