%% Lab 7: Traditional vs AI Gaussian Filters
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab
%
% Teacher's code (Wiener vs pre-trained DnCNN on cameraman.tif).
% Additions: fixed random seed, saved figures, MSE, the traditional
% Mean / Median / Gaussian filters from the learning outcomes, a zoom on
% details, and a test at three noise levels.
% Requires: Image Processing Toolbox + Deep Learning Toolbox (DnCNN).

close all; clear; clc;
rng(0);

%% --- 1. Setup: Load an image and add Gaussian noise ---
originalImage = im2double(imread('cameraman.tif'));
noiseSigma = 0.04;
noisyImage = imnoise(originalImage, 'gaussian', 0, noiseSigma^2);

%% --- 2. Traditional filters ---
traditionalFiltered = wiener2(noisyImage, [5 5], noiseSigma^2);       % adaptive Wiener (teacher)
meanFiltered   = imfilter(noisyImage, fspecial('average', 3), 'replicate');
medianFiltered = medfilt2(noisyImage, [3 3], 'symmetric');
gaussFiltered  = imgaussfilt(noisyImage, 1);

%% --- 3. AI Filter (Pre-trained DnCNN) ---
net = denoisingNetwork('DnCNN');
tic; aiFiltered = denoiseImage(noisyImage, net); tAI = toc;
tic; wiener2(noisyImage, [5 5], noiseSigma^2); tW = toc;

figure('Name', 'Gaussian Noise Denoising Comparison', 'Position', [50 100 1400 380]);
subplot(1, 4, 1); imshow(originalImage); title('Original Image');
subplot(1, 4, 2); imshow(noisyImage); title(sprintf('Noisy Image (\\sigma = %.2f)', noiseSigma));
subplot(1, 4, 3); imshow(traditionalFiltered); title('Traditional (Wiener) Filter');
subplot(1, 4, 4); imshow(aiFiltered); title('AI (DnCNN) Filter');
exportgraphics(gcf, 'fig1_wiener_vs_dncnn.png');

figure('Position', [50 100 1400 380]);
montage({noisyImage, meanFiltered, medianFiltered, gaussFiltered, traditionalFiltered, aiFiltered}, 'Size', [1 6]);
title('Noisy | Mean 3x3 | Median 3x3 | Gaussian \sigma=1 | Wiener 5x5 | DnCNN');
exportgraphics(gcf, 'fig2_all_filters.png');

% Zoom on the face / camera (fine details)
r = 40:140; c = 90:200;
figure('Position', [50 100 1400 300]);
montage({originalImage(r,c), noisyImage(r,c), meanFiltered(r,c), medianFiltered(r,c), ...
         traditionalFiltered(r,c), aiFiltered(r,c)}, 'Size', [1 6]);
title('Zoom: Original | Noisy | Mean | Median | Wiener | DnCNN');
exportgraphics(gcf, 'fig3_zoom_details.png');

%% --- 4. Quantitative Evaluation (MSE, PSNR and SSIM) ---
names = {'Noisy Image', 'Mean 3x3', 'Median 3x3', 'Gaussian sigma=1', 'Traditional (Wiener)', 'AI (DnCNN)'};
imgs  = {noisyImage, meanFiltered, medianFiltered, gaussFiltered, traditionalFiltered, aiFiltered};
fprintf('\n--- Image Quality Metrics Comparison (sigma = %.2f) ---\n', noiseSigma);
fprintf('%-22s | %9s | %9s | %7s\n', 'Method', 'MSE', 'PSNR (dB)', 'SSIM');
fprintf('-----------------------|-----------|-----------|--------\n');
for k = 1:numel(names)
    fprintf('%-22s | %9.5f | %9.4f | %7.4f\n', names{k}, immse(imgs{k}, originalImage), ...
        psnr(imgs{k}, originalImage), ssim(imgs{k}, originalImage));
end
fprintf('Run time: Wiener %.1f ms | DnCNN %.1f ms\n', 1000*tW, 1000*tAI);

%% --- 5. Different noise levels ---
fprintf('\n--- PSNR / SSIM at different noise levels ---\n');
fprintf('%6s | %-17s | %-17s | %-17s\n', 'sigma', 'Noisy', 'Wiener', 'DnCNN');
for s = [0.02 0.04 0.08 0.15]
    rng(1);
    nI = imnoise(originalImage, 'gaussian', 0, s^2);
    wI = wiener2(nI, [5 5], s^2);
    aI = denoiseImage(nI, net);
    fprintf('%6.2f | %6.2f dB  %.3f | %6.2f dB  %.3f | %6.2f dB  %.3f\n', s, ...
        psnr(nI,originalImage), ssim(nI,originalImage), psnr(wI,originalImage), ssim(wI,originalImage), ...
        psnr(aI,originalImage), ssim(aI,originalImage));
end
