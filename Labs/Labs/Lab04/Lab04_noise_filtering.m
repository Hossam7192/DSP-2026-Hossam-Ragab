%% Lab 4: Noise and Filtering
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab
%
% Teacher's lab code. Additions: fixed random seed, figures saved as PNG,
% a full MSE/SNR/PSNR table for every noise x filter, and an adaptive
% filter (wiener2) for reflection 3.

close all; clear; clc;
rng(0);                                            % same noise every run
I = im2double(rgb2gray(imread('peppers.png')));

%% 1) Add different noise types
I_gauss = imnoise(I,'gaussian',0,0.01);
I_sp    = imnoise(I,'salt & pepper',0.05);
figure; montage({I, I_gauss, I_sp},'Size',[1 3]);
title('Original | Gaussian noise | Salt & pepper noise');
exportgraphics(gcf, 'fig1_noise_types.png');

%% 2) Compute simple quality metrics
MSE_gauss = immse(I_gauss, I);
MSE_sp    = immse(I_sp, I);
fprintf('MSE Gaussian: %.4f | MSE S&P: %.4f\n', MSE_gauss, MSE_sp);
snr_db = @(X) 10*log10(sum(I(:).^2) / sum((X(:)-I(:)).^2));   % SNR vs clean
fprintf('SNR Gaussian: %.2f dB | SNR S&P: %.2f dB\n', snr_db(I_gauss), snr_db(I_sp));

%% 3) Linear filtering (mean, Gaussian)
h_avg         = fspecial('average',3);
I_avg_gauss   = imfilter(I_gauss,h_avg,'replicate');
I_avg_sp      = imfilter(I_sp,h_avg,'replicate');
h_gauss       = fspecial('gaussian',[3 3],0.7);
I_gauss_gauss = imfilter(I_gauss,h_gauss,'replicate');
I_gauss_sp    = imfilter(I_sp,h_gauss,'replicate');

%% 4) Non-linear filtering (median)
I_med_gauss = medfilt2(I_gauss,[3 3]);
I_med_sp    = medfilt2(I_sp,[3 3]);
figure; montage({I_avg_sp, I_med_sp, I_avg_gauss, I_med_gauss},'Size',[2 2]);
title('Top: Avg vs Median (S&P) | Bottom: Avg vs Median (Gaussian)');
exportgraphics(gcf, 'fig4a_avg_vs_median.png');

% Zoom on a detail for a closer look (incl. Gaussian filter)
rr = 150:250; cc = 200:330;
figure; montage({I(rr,cc), I_sp(rr,cc), I_avg_sp(rr,cc), I_gauss_sp(rr,cc), I_med_sp(rr,cc), ...
                 I_gauss(rr,cc), I_avg_gauss(rr,cc), I_gauss_gauss(rr,cc), I_med_gauss(rr,cc), I(rr,cc)}, ...
                 'Size', [2 5]);
title({'Top: original | S&P | avg | Gaussian | median', ...
       'Bottom: Gaussian noise | avg | Gaussian | median | original'});
exportgraphics(gcf, 'fig4b_zoom_all_filters.png');

%% 5) Compare metrics after filtering
fprintf('After filtering, MSE S&P avg=%.4f, med=%.4f\n', ...
    immse(I_avg_sp,I), immse(I_med_sp,I));

% Adaptive (Wiener) filter for comparison
I_wien_gauss = wiener2(I_gauss,[5 5]);
I_wien_sp    = wiener2(I_sp,[5 5]);

names = {'Noisy (no filter)', 'Mean 3x3', 'Gaussian 3x3', 'Median 3x3', 'Adaptive Wiener 5x5'};
G = {I_gauss, I_avg_gauss, I_gauss_gauss, I_med_gauss, I_wien_gauss};
P = {I_sp,    I_avg_sp,    I_gauss_sp,    I_med_sp,    I_wien_sp};
fprintf('\n%-22s | %-27s | %-27s\n', '', 'Gaussian noise', 'Salt & pepper noise');
fprintf('%-22s | %8s %8s %8s | %8s %8s %8s\n', 'Filter', 'MSE', 'SNR dB', 'PSNR', 'MSE', 'SNR dB', 'PSNR');
for k = 1:numel(names)
    fprintf('%-22s | %8.4f %8.2f %8.2f | %8.4f %8.2f %8.2f\n', names{k}, ...
        immse(G{k},I), snr_db(G{k}), psnr(G{k},I), immse(P{k},I), snr_db(P{k}), psnr(P{k},I));
end

% Edge sharpness: mean gradient on the clean image's strongest edges
E = edge(I, 'canny');
fprintf('\nMean gradient on true edges (higher = sharper edges), Gaussian-noise case:\n');
fprintf('  original %.3f | mean %.3f | Gaussian %.3f | median %.3f | Wiener %.3f\n', ...
    edgeGrad(I,E), edgeGrad(I_avg_gauss,E), edgeGrad(I_gauss_gauss,E), ...
    edgeGrad(I_med_gauss,E), edgeGrad(I_wien_gauss,E));

figure; montage({I_gauss, I_avg_gauss, I_wien_gauss}, 'Size', [1 3]);
title('Gaussian noise | Mean 3x3 | Adaptive Wiener 5x5');
exportgraphics(gcf, 'fig5_adaptive_wiener.png');

%% Local function
function g = edgeGrad(X, E)
    Gm = imgradient(X);
    g  = mean(Gm(E));
end
