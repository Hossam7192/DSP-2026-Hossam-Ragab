%% Lab 2: 2D Convolution & FIR Filters (Blur, Sharpen, Edges)
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab
%
% Teacher's lab code. Additions: every figure is saved as PNG and some
% numbers are printed (cost of separable filtering, edge/boundary effects).

close all; clear; clc;
if exist('peppers.png','file')
    I0 = imread('peppers.png');
else
    I0 = repmat(imread('cameraman.tif'),1,1,3);
end
I = im2double(rgb2gray(I0));

%% 1) Delta image & impulse response
delta = zeros(101,101); delta(51,51) = 1;
h_avg = ones(3,3)/9;
H_vis = conv2(delta, h_avg, 'same');
figure; imagesc(H_vis(46:56,46:56)); axis image; colorbar;
title('Impulse response of 3x3 average (zoom on centre)');
exportgraphics(gcf, 'fig1_impulse_response.png');
fprintf('Impulse response: sum = %.3f, non-zero pixels = %d, value = %.4f\n', ...
    sum(H_vis(:)), nnz(H_vis), max(H_vis(:)));

%% 2) Low-pass: box vs Gaussian, separability
h_box3 = ones(3,3)/9;
h_box7 = ones(7,7)/49;
sigma  = 1.2;
g1d    = fspecial('gaussian',[1 7], sigma);
h_gauss = g1d'*g1d;                       % separable
I_box3  = imfilter(I, h_box3, 'replicate');
I_box7  = imfilter(I, h_box7, 'replicate');
I_gauss = imfilter(I, h_gauss, 'replicate');
figure; montage({I, I_box3, I_box7, I_gauss},'Size',[1 4]);
title('Original | Box 3x3 | Box 7x7 | Gaussian (separable)');
exportgraphics(gcf, 'fig2a_lowpass.png');

% Frequency responses (1D cut through the 2D response) of box 7x7 vs Gaussian
N = 256;
Hb = abs(fftshift(fft2(h_box7, N, N)));
Hg = abs(fftshift(fft2(h_gauss, N, N)));
fax = (-N/2:N/2-1)/N;
figure; plot(fax, Hb(N/2+1,:), 'r', 'LineWidth', 1.5); hold on;
plot(fax, Hg(N/2+1,:), 'b', 'LineWidth', 1.5); hold off; grid on;
xlim([0 0.5]); xlabel('Spatial frequency (cycles/pixel)'); ylabel('|H|');
title('Frequency response (horizontal cut): Box 7x7 vs Gaussian 7x7 (\sigma=1.2)');
legend('Box 7x7', 'Gaussian');
exportgraphics(gcf, 'fig2b_freq_response_box_vs_gauss.png');

% Separability: same result, lower cost
I_sep = imfilter(imfilter(I, g1d, 'replicate'), g1d', 'replicate');
fprintf('Max difference 2D Gaussian vs two 1D passes: %g\n', max(abs(I_gauss(:) - I_sep(:))));
fprintf('Multiplications per pixel: 2D 7x7 = %d, separable 7+7 = %d\n', numel(h_gauss), 2*numel(g1d));
g31 = fspecial('gaussian',[1 31], 5); h31 = g31'*g31;
t2d  = timeit(@() imfilter(I, h31, 'replicate'));
tsep = timeit(@() imfilter(imfilter(I, g31, 'replicate'), g31', 'replicate'));
fprintf('31x31 Gaussian: 2D %.2f ms vs separable %.2f ms\n', 1000*t2d, 1000*tsep);

%% 3) Unsharp masking (sharpen)
I_blur  = imfilter(I, h_gauss, 'replicate');
mask    = I - I_blur;                     % high-frequency
gain    = 1.0;
I_sharp = max(min(I + gain*mask,1),0);
figure; montage({I, I_blur, mat2gray(mask), I_sharp},'Size',[1 4]);
title('Original | Blur | High-freq mask | Sharpened');
exportgraphics(gcf, 'fig3_unsharp_masking.png');
gm = @(X) mean(imgradient(X), 'all');
fprintf('Mean gradient (sharpness): original %.4f | blur %.4f | sharpened %.4f\n', ...
    gm(I), gm(I_blur), gm(I_sharp));

%% 4) Edges: Sobel & Laplacian
h_sobel_x = fspecial('sobel');
h_sobel_y = h_sobel_x';
Gx   = imfilter(I, h_sobel_x, 'replicate');
Gy   = imfilter(I, h_sobel_y, 'replicate');
Gmag = hypot(Gx, Gy);
h_lap = fspecial('laplacian', 0.2);
I_lap = imfilter(I, h_lap, 'replicate');
figure; montage({mat2gray(Gx), mat2gray(Gy), mat2gray(Gmag), mat2gray(I_lap)},'Size',[1 4]);
title('Sobel Gx | Sobel Gy | Gradient magnitude | Laplacian');
exportgraphics(gcf, 'fig4_edges.png');

%% 5) Correlation vs convolution (kernel flip)
C1 = conv2(I, h_box3, 'same');
C2 = imfilter(I, h_box3, 'conv', 'same');  % 'conv' flips internally
diff_val = max(abs(C1(:)-C2(:)));
fprintf('Max difference (conv2 vs imfilter with conv): %g\n', diff_val);
% With a NON-symmetric kernel, correlation and convolution differ:
Cc = imfilter(I, h_sobel_x, 'corr', 'same');
Cv = imfilter(I, h_sobel_x, 'conv', 'same');
fprintf('Sobel (non-symmetric): max |corr - conv| = %.3f, corr = -conv: %d\n', ...
    max(abs(Cc(:)-Cv(:))), max(abs(Cc(:)+Cv(:))) < 1e-12);

%% 6) Boundary handling
I_rep = imfilter(I, h_box7, 'replicate');
I_sym = imfilter(I, h_box7, 'symmetric');
I_cir = imfilter(I, h_box7, 'circular');
I_zero = imfilter(I, h_box7, 0);
figure; montage({I_rep, I_sym, I_cir, I_zero},'Size',[1 4]);
title('Boundary: replicate | symmetric | circular | zero');
exportgraphics(gcf, 'fig6a_boundary.png');
% Zoom on the top-left corner
c = 1:40;
figure; montage({I_rep(c,c), I_sym(c,c), I_cir(c,c), I_zero(c,c)},'Size',[1 4]);
title('Top-left corner (40x40 px): replicate | symmetric | circular | zero');
exportgraphics(gcf, 'fig6b_boundary_corner.png');
edgeRows = [1:3, size(I,1)-2:size(I,1)];
fprintf('Mean abs difference to replicate in the 3 edge rows: symmetric %.4f | circular %.4f | zero %.4f\n', ...
    mean(abs(I_sym(edgeRows,:)-I_rep(edgeRows,:)),'all'), ...
    mean(abs(I_cir(edgeRows,:)-I_rep(edgeRows,:)),'all'), ...
    mean(abs(I_zero(edgeRows,:)-I_rep(edgeRows,:)),'all'));
