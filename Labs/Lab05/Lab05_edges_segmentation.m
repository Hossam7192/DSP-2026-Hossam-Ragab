%% Lab 5: Edge Detection and Segmentation
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab
%
% Teacher's lab code. Additions: figures saved as PNG, edge-pixel counts,
% a comparison of all detectors side by side, the Otsu threshold drawn on
% the histogram, and region statistics.

close all; clear; clc;
I = im2double(rgb2gray(imread('peppers.png')));

%% 1) Basic derivative filters (Sobel, Prewitt)
[edges_sobel, th_sobel]     = edge(I,'Sobel');
[edges_prewitt, th_prewitt] = edge(I,'Prewitt');
figure; montage({edges_sobel, edges_prewitt},'Size',[1 2]);
title('Sobel | Prewitt edges');
exportgraphics(gcf, 'fig1_sobel_prewitt.png');

%% 2) Canny detector (multi-stage)
edges_canny = edge(I,'Canny',[0.05 0.2]);
figure; imshow(edges_canny); title('Canny edges [0.05 0.2]');
exportgraphics(gcf, 'fig2_canny.png');

%% 3) Laplacian of Gaussian (LoG)
[edges_log, th_log] = edge(I,'log');
figure; imshow(edges_log); title('Laplacian of Gaussian edges');
exportgraphics(gcf, 'fig3_log.png');

% All four side by side + zoom
figure; montage({edges_sobel, edges_prewitt, edges_canny, edges_log}, 'Size', [1 4]);
title('Sobel | Prewitt | Canny | LoG');
exportgraphics(gcf, 'fig3b_all_detectors.png');
rr = 100:220; cc = 150:320;
figure; montage({I(rr,cc), edges_sobel(rr,cc), edges_canny(rr,cc), edges_log(rr,cc)}, 'Size', [1 4]);
title('Zoom: image | Sobel | Canny | LoG');
exportgraphics(gcf, 'fig3c_zoom.png');

fprintf('Auto thresholds: Sobel %.4f | Prewitt %.4f | LoG %.4f\n', th_sobel, th_prewitt, th_log);
fprintf('Edge pixels (%% of image) and connected edge segments:\n');
D = {'Sobel', edges_sobel; 'Prewitt', edges_prewitt; 'Canny', edges_canny; 'LoG', edges_log};
for k = 1:size(D,1)
    cc8 = bwconncomp(D{k,2}, 8);
    fprintf('  %-8s %6d px (%.2f %%) | %4d segments | mean segment length %.1f px\n', D{k,1}, ...
        nnz(D{k,2}), 100*nnz(D{k,2})/numel(I), cc8.NumObjects, nnz(D{k,2})/cc8.NumObjects);
end

%% 4) Edge map -> segmentation (Otsu threshold)
level = graythresh(I);                % Otsu method
BW    = imbinarize(I,level);
figure; montage({I,BW},'Size',[1 2]);
title('Original | Otsu threshold binary mask');
exportgraphics(gcf, 'fig4a_otsu_mask.png');

figure; imhist(I); hold on;
xline(level, 'r', 'LineWidth', 2, 'Label', sprintf('Otsu = %.3f', level));
hold off; title('Histogram with Otsu threshold');
exportgraphics(gcf, 'fig4b_otsu_histogram.png');
fprintf('\nOtsu threshold: %.4f (= %d of 255) | foreground: %.1f %% of pixels | effectiveness: %.3f\n', ...
    level, round(255*level), 100*mean(BW(:)), graythresh_effectiveness(I));

%% 5) Label and visualize regions
[L,num] = bwlabel(BW);
RGB = label2rgb(L);
figure; imshow(RGB); title(['Labeled regions: ',num2str(num)]);
exportgraphics(gcf, 'fig5a_labeled_regions.png');

stats = regionprops(L, 'Area');
areas = sort([stats.Area], 'descend');
fprintf('Regions: %d | largest 3 areas: %s px | regions < 20 px: %d\n', ...
    num, mat2str(areas(1:min(3,end))), sum(areas < 20));

% Cleaned version: remove tiny regions and fill holes
BW_clean = imfill(bwareaopen(BW, 200), 'holes');
[L2, num2] = bwlabel(BW_clean);
figure; montage({label2rgb(L), label2rgb(L2)}, 'Size', [1 2]);
title(sprintf('Labels before (%d) | after removing <200 px and filling holes (%d)', num, num2));
exportgraphics(gcf, 'fig5b_cleaned_regions.png');
fprintf('After cleaning (bwareaopen 200 px + imfill): %d regions\n', num2);

%% Local function
function e = graythresh_effectiveness(I)
    [~, e] = graythresh(I);
end
