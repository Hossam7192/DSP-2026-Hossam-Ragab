%% Lab 1: Image as a 2D Signal (Sampling, Quantization, Histograms, Enhancement)
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab
%
% Teacher's lab code. Additions: every figure is saved as PNG (for GitHub)
% and a few numbers are printed to support the reflections in README.md.

close all; clear; clc;

%% 0) Load and inspect an image
if exist('peppers.png','file')
    I_rgb = imread('peppers.png');
else
    I_rgb = repmat(imread('cameraman.tif'),1,1,3); % fallback
end
figure; imshow(I_rgb); title('Original RGB');
exportgraphics(gcf, 'fig0a_original_rgb.png');

% Convert to grayscale (luminance)
if size(I_rgb,3) == 3
    I = rgb2gray(I_rgb);
else
    I = I_rgb;
end
figure; imshow(I); title('Grayscale');
exportgraphics(gcf, 'fig0b_grayscale.png');

% Basic info
fprintf('Class: %s | Range: [%g, %g] | Size: %d x %d\n', class(I), ...
    double(min(I(:))), double(max(I(:))), size(I,1), size(I,2));

%% 1) Quantization and dynamic range
I8 = I;                                   % 8-bit (0..255)
I6 = uint8(floor(double(I)/4)*4);         % ~6 bits (step 4)
I4 = uint8(floor(double(I)/16)*16);       % ~4 bits (step 16)
figure; montage({I8,I6,I4},'Size',[1 3]);
title('Quantization: 8-bit vs ~6-bit vs ~4-bit');
exportgraphics(gcf, 'fig1_quantization.png');

fprintf('Distinct gray levels: 8-bit %d | ~6-bit %d | ~4-bit %d\n', ...
    numel(unique(I8)), numel(unique(I6)), numel(unique(I4)));
fprintf('Mean abs error vs 8-bit: ~6-bit %.2f | ~4-bit %.2f gray levels\n', ...
    mean(abs(double(I6(:))-double(I8(:)))), mean(abs(double(I4(:))-double(I8(:)))));

%% 2) Histogram and contrast stretching
figure;
subplot(1,2,1); imhist(I); title('Histogram (original)');
I_norm    = mat2gray(I);                       % scales to [0,1]
I_stretch = imadjust(I,[0.2 0.8],[0 1]);       % stretch mid-range
subplot(1,2,2); imhist(I_stretch); title('Histogram (stretched)');
exportgraphics(gcf, 'fig2a_histograms.png');

figure; montage({I, im2uint8(I_norm), im2uint8(I_stretch)},'Size',[1 3]);
title('Original | Normalized | Contrast-stretched');
exportgraphics(gcf, 'fig2b_contrast_stretching.png');

fprintf('Std of gray values (contrast): original %.1f | stretched %.1f\n', ...
    std(double(I(:))), std(double(I_stretch(:))));
fprintf('Pixels clipped to 0 or 255 after stretching: %.1f %%\n', ...
    100*mean(I_stretch(:) == 0 | I_stretch(:) == 255));

%% 3) Gamma correction (nonlinear amplitude scaling)
I_gamma_low  = imadjust(I,[],[],0.6);   % gamma < 1 brightens
I_gamma_high = imadjust(I,[],[],1.6);   % gamma > 1 darkens
figure; montage({I,I_gamma_low,I_gamma_high},'Size',[1 3]);
title('Gamma: original | gamma=0.6 | gamma=1.6');
exportgraphics(gcf, 'fig3_gamma.png');

fprintf('Mean brightness: original %.1f | gamma 0.6: %.1f | gamma 1.6: %.1f\n', ...
    mean(double(I(:))), mean(double(I_gamma_low(:))), mean(double(I_gamma_high(:))));

%% 4) Sampling and aliasing (downsample then upsample)
scale   = 0.1;                                   % 10% of size
I_small = imresize(I, scale, 'nearest');         % naive sampling
I_back  = imresize(I_small, size(I), 'nearest');
figure; montage({I, I_small, I_back}, 'Size', [1 3]);
title('Original | Aggressively downsampled | Upscaled back (aliasing artifacts)');
exportgraphics(gcf, 'fig4_sampling_aliasing.png');

fprintf('Downsampled size: %d x %d (from %d x %d)\n', size(I_small,1), size(I_small,2), size(I,1), size(I,2));

%% 5) OPTIONAL: Moire demo with a synthetic high-frequency pattern
[x, y] = meshgrid(1:512, 1:512);
rings  = uint8(127.5 + 127.5*cos(2*pi*((x-256).^2 + (y-256).^2)/4000));   % zone plate
r_small_naive = imresize(rings, 0.25, 'nearest');                 % no anti-aliasing
r_small_aa    = imresize(rings, 0.25, 'bilinear', 'Antialiasing', true);
figure; montage({rings, imresize(r_small_naive,[512 512],'nearest'), ...
                 imresize(r_small_aa,[512 512],'nearest')}, 'Size', [1 3]);
title('Zone plate | 25% nearest (moire) | 25% with anti-aliasing filter');
exportgraphics(gcf, 'fig5_moire.png');
