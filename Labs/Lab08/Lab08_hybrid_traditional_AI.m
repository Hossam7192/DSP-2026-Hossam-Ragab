%% Lab 8: Hybrid Project - Traditional + AI Pipeline
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab
%
% Teacher's code: K-means colour segmentation (traditional) -> SqueezeNet
% classification (AI). Additions: fixed seed, saved figures, top-5
% predictions, and a comparison WITHOUT segmentation (AI only) and with the
% other cluster, to check whether the hybrid really improves the result.
% Requires: Image Processing Toolbox, Deep Learning Toolbox + SqueezeNet model.

close all; clear; clc;
rng(0);

%% Section 1: Load Image and AI Network
targetImage = imread('peppers.png');
disp('Loading pre-trained AI network (SqueezeNet)...');
[net, classNames] = loadSqueezeNet();
inputSize = net.Layers(1).InputSize;
disp('Network loaded.');

figure('Name', 'Hybrid Pipeline Images', 'Position', [100 100 900 700]);
subplot(2, 2, 1); imshow(targetImage); title('Original Image');

%% Section 2: Traditional Method (Color Segmentation using K-Means)
disp('Applying traditional color segmentation (K-Means)...');
imgLab = rgb2lab(targetImage);
ab = im2single(imgLab(:,:,2:3));          % only colour (a*, b*), not brightness
pixelLabels = imsegkmeans(ab, 2);          % cluster into 2 colours
mask = pixelLabels == 2;                   % teacher: assume the object is cluster 2
isolatedObject = targetImage;
isolatedObject(repmat(~mask, 1, 1, 3)) = 0;
subplot(2, 2, 2); imshow(mask); title('Traditional Mask (K-Means, cluster 2)');
subplot(2, 2, 3); imshow(isolatedObject); title('Isolated Object (Input to AI)');
fprintf('Cluster 2 covers %.1f %% of the image\n', 100*mean(mask(:)));

%% Section 3: AI Method (Image Classification)
disp('Running AI classification on the isolated object...');
resizedObject = imresize(isolatedObject, inputSize(1:2));
subplot(2, 2, 4); imshow(resizedObject); title('Resized Input to AI (227x227)');
exportgraphics(gcf, 'fig1_hybrid_pipeline.png');

%% Section 4: Results Analysis - hybrid vs AI only vs other cluster
other = targetImage; other(repmat(mask, 1, 1, 3)) = 0;
inputs = {imresize(targetImage, inputSize(1:2)), resizedObject, imresize(other, inputSize(1:2))};
labels = {'AI only (original image)', 'Hybrid (cluster 2 isolated)', 'Hybrid (cluster 1 isolated)'};

figure('Position', [100 100 1100 380]);
for k = 1:3
    scores = predictScores(net, inputs{k});
    [p, idx] = sort(scores, 'descend');
    fprintf('\n--- %s ---\n', labels{k});
    for j = 1:5
        fprintf('  %d. %-22s %6.2f %%\n', j, string(classNames(idx(j))), 100*p(j));
    end
    subplot(1,3,k); imshow(inputs{k});
    title(sprintf('%s\n%s (%.1f %%)', labels{k}, string(classNames(idx(1))), 100*p(1)), 'Interpreter', 'none');
end
exportgraphics(gcf, 'fig2_comparison_top1.png');

% Teacher's original output line
s = predictScores(net, resizedObject); [pm, im] = max(s);
fprintf('\n--- Hybrid Pipeline Results ---\n');
fprintf('The AI model classified the isolated object as: **%s**\n', string(classNames(im)));
fprintf('Confidence (Probability): %.2f%%\n', pm*100);

%% ---------------- Local functions ----------------
function [net, classNames] = loadSqueezeNet()
    % Works with both the older (squeezenet + classify) and newer
    % (imagePretrainedNetwork) MATLAB APIs.
    try
        [net, classNames] = imagePretrainedNetwork('squeezenet');
    catch
        net = squeezenet;
        classNames = net.Layers(end).Classes;
    end
end

function scores = predictScores(net, img)
    if isa(net, 'dlnetwork')
        scores = minibatchpredict(net, single(img));
    else
        [~, scores] = classify(net, img);
    end
    scores = double(scores(:));
end
