%% Exercise 1 - Build a Square Wave from Harmonics
% Lecture 5 Fourier Assignment - Digital Signal Processing, Savonia
% Author: Hossam Ragab

clear; clc; close all;

t = linspace(-1, 1, 4000);
H_list = [1 3 9 25];             % Highest harmonic used

figure('Name', 'Square wave comparison', 'Position', [100 100 900 800]);
for i = 1:numel(H_list)
    H = H_list(i);
    x = zeros(size(t));
    for k = 1:2:H                % Only odd harmonics: 1, 3, 5, ...
        x = x + (4/pi) * sin(2*pi*k*t) / k;
    end

    subplot(numel(H_list), 1, i);
    plot(t, x, 'LineWidth', 1.2); hold on;
    plot(t, sign(sin(2*pi*t)), 'k--');   % Ideal square wave for reference
    hold off;
    grid on;
    xlabel('Time (s)');
    ylabel('Amplitude');
    title(sprintf('Square wave approximation, H = %d (%d odd harmonics)', H, (H+1)/2));
    legend('Approximation', 'Ideal square wave', 'Location', 'eastoutside');
    ylim([-1.5 1.5]);

    % Overshoot near the jumps (Gibbs phenomenon)
    fprintf('H = %2d: max = %.3f  (overshoot = %.1f %% of the jump from -1 to +1)\n', ...
        H, max(x), (max(x) - 1) / 2 * 100);
end

exportgraphics(gcf, 'square-wave-comparison.png');
