%% Lab 3: Frequency-Domain Filtering with fft2
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab
%
% Teacher's lab code. Additions: figures are saved as PNG, a zoom on the
% ringing, numbers for the comparison, and a spatial Gaussian with the
% MATCHING sigma for section 5.

close all; clear; clc;
if exist('peppers.png','file')
    I0 = imread('peppers.png');
else
    I0 = repmat(imread('cameraman.tif'),1,1,3);
end
I = im2double(rgb2gray(I0));
[M,N] = size(I);

%% 1) Magnitude spectrum (log-scale)
F      = fft2(I);
Fshift = fftshift(F);
S      = log(1 + abs(Fshift));
figure;
subplot(1,3,1); imshow(I,[]); title('Image');
subplot(1,3,2); imshow(log(1+abs(F)),[]); title('Log-magnitude (no fftshift)');
subplot(1,3,3); imshow(S,[]); title('Log-magnitude spectrum (centered)');
exportgraphics(gcf, 'fig1_spectrum.png');
fprintf('Image %d x %d | DC value F(1,1) = %.1f = sum of all pixels (mean %.3f)\n', ...
    M, N, real(F(1,1)), mean(I(:)));

%% 2) Ideal & Gaussian Low-pass in frequency
[u,v] = meshgrid( (-floor(N/2)) : (ceil(N/2)-1), (-floor(M/2)) : (ceil(M/2)-1) );
D  = sqrt(u.^2 + v.^2);
D0 = 40;                                   % cutoff radius
H_ideal_LP = double(D <= D0);              % ideal circular LP
sigma = 20;
H_gauss_LP = exp(-(D.^2) / (2*sigma^2));
figure;
subplot(1,2,1); imshow(H_ideal_LP,[]); title('Ideal LP mask (D_0 = 40)');
subplot(1,2,2); imshow(H_gauss_LP,[]); title('Gaussian LP mask (\sigma = 20)');
exportgraphics(gcf, 'fig2_masks.png');

%% 3) Apply LP filters in frequency domain
G_ideal = ifft2( ifftshift( H_ideal_LP .* Fshift ) );
G_gauss = ifft2( ifftshift( H_gauss_LP .* Fshift ) );
fprintf('Max imaginary part after ifft2: %.2e (rounding only, filters are symmetric)\n', ...
    max(abs(imag(G_ideal(:)))));
G_ideal = real(G_ideal); G_gauss = real(G_gauss);
figure; montage({I, G_ideal, G_gauss}, 'Size', [1 3]);
title('Original | Ideal LP | Gaussian LP (ringing vs smooth)');
exportgraphics(gcf, 'fig3a_lowpass.png');

% Zoom + 1D profile to make the ringing visible
r = round(M/2); cols = 150:350;
figure;
subplot(2,1,1); montage({I(r-60:r+60,cols), G_ideal(r-60:r+60,cols), G_gauss(r-60:r+60,cols)},'Size',[1 3]);
title('Zoom: Original | Ideal LP | Gaussian LP');
subplot(2,1,2);
plot(cols, I(r,cols), 'k', cols, G_ideal(r,cols), 'r', cols, G_gauss(r,cols), 'b', 'LineWidth', 1.2);
grid on; xlabel('Column'); ylabel('Intensity');
legend('Original', 'Ideal LP', 'Gaussian LP'); title(sprintf('Row %d profile', r));
exportgraphics(gcf, 'fig3b_ringing_zoom.png');
fprintf('Values outside [0,1] (overshoot from ringing): ideal %.2f %% | Gaussian %.2f %%\n', ...
    100*mean(G_ideal(:) < 0 | G_ideal(:) > 1), 100*mean(G_gauss(:) < 0 | G_gauss(:) > 1));
fprintf('Energy kept: ideal %.2f %% | Gaussian %.2f %%\n', ...
    100*sum(abs(H_ideal_LP(:).*Fshift(:)).^2)/sum(abs(Fshift(:)).^2), ...
    100*sum(abs(H_gauss_LP(:).*Fshift(:)).^2)/sum(abs(Fshift(:)).^2));

%% 4) High-pass via complement
H_gauss_HP = 1 - H_gauss_LP;
G_hp = real( ifft2( ifftshift( H_gauss_HP .* Fshift ) ) );
G_hp = mat2gray(G_hp);
figure; montage({I, G_hp}, 'Size', [1 2]);
title('Original | Gaussian High-pass result');
exportgraphics(gcf, 'fig4_highpass.png');

%% 5) Compare spatial vs frequency-domain Gaussian LP
% Teacher's version: spatial sigma 1.2 (much weaker blur than the frequency filter)
g1d = fspecial('gaussian',[1 7], 1.2);
I_spatial_gauss = imfilter(I, g1d'*g1d, 'replicate');
figure; montage({I_spatial_gauss, G_gauss}, 'Size', [1 2]);
title('Spatial Gaussian LP (\sigma=1.2) | Frequency-domain Gaussian LP (\sigma_f=20)');
exportgraphics(gcf, 'fig5a_spatial_vs_freq_teacher.png');

% Matching sigma: a Gaussian with sigma_f (in frequency bins) corresponds to
% a spatial Gaussian with sigma_x = N/(2*pi*sigma_f) and sigma_y = M/(2*pi*sigma_f)
sx = N/(2*pi*sigma); sy = M/(2*pi*sigma);
hx = exp(-((-15:15).^2)/(2*sx^2)); hx = hx/sum(hx);
hy = exp(-((-15:15)'.^2)/(2*sy^2)); hy = hy/sum(hy);
I_spatial_match = imfilter(imfilter(I, hx, 'circular'), hy, 'circular');
figure; montage({I_spatial_match, G_gauss, mat2gray(abs(I_spatial_match - G_gauss))}, 'Size', [1 3]);
title(sprintf('Spatial (matched \\sigma_x=%.2f, \\sigma_y=%.2f, circular) | Frequency domain | |difference|', sx, sy));
exportgraphics(gcf, 'fig5b_spatial_vs_freq_matched.png');

fprintf('\nSection 5:\n');
fprintf('  Teacher spatial (sigma 1.2) vs freq Gaussian: max diff %.4f, mean diff %.4f\n', ...
    max(abs(I_spatial_gauss(:)-G_gauss(:))), mean(abs(I_spatial_gauss(:)-G_gauss(:))));
fprintf('  Matched spatial (sx %.2f, sy %.2f) vs freq:    max diff %.4f, mean diff %.6f\n', ...
    sx, sy, max(abs(I_spatial_match(:)-G_gauss(:))), mean(abs(I_spatial_match(:)-G_gauss(:))));

%% Timing: spatial vs FFT filtering for a small and a large kernel
for K = [7 61]
    h = fspecial('gaussian', K, K/6);
    ts = timeit(@() imfilter(I, h, 'circular'));
    tf = timeit(@() real(ifft2(fft2(I) .* fft2(h, M, N))));
    fprintf('Kernel %2dx%-2d: spatial %.2f ms | FFT %.2f ms\n', K, K, 1000*ts, 1000*tf);
end
