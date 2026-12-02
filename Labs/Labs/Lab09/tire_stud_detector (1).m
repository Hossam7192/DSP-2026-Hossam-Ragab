%% Lab 9: Tire stud detector (image preprocessing + segmentation, no AI)
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab
%
% Based on the teacher's skeleton. Steps:
%  1) read + resize  2) grayscale  3) tire mask (dark tire vs white background)
%  4) bright candidates inside the tire (white top-hat + adaptive threshold)
%  5) connected components  6) filter by area / circularity / eccentricity
%  7) decision rule (stud density)  8) visualization (+ saved figures)

clear; clc; close all;

% Find the two tire images in the current folder (works for .jpg / .jpeg / .png
% and for names like "studded_tire (1).jpeg" from the browser download)
f1 = dir('*studded*.*'); f2 = dir('*summer*.*');
f1 = f1(~endsWith({f1.name}, '.m')); f2 = f2(~endsWith({f2.name}, '.m'));
assert(~isempty(f1) && ~isempty(f2), ...
    'Put studded_tire.jpeg and summer_tire.jpg in this folder: %s', pwd);
imageFiles = {f1(1).name, f2(1).name};
fprintf('Using images: %s and %s\n', imageFiles{:});

% ---- Parameters (tuned for the two course images) ----
targetSize = 800;     % longest image side after resizing [px]
tophatR    = 6;       % radius of the top-hat disk (> stud radius)
kStd       = 3;       % candidate threshold = mean + kStd*std of the top-hat inside the tire
minA = 4;  maxA = 120;      % stud area limits [px]
minCirc = 0.6;              % minimum circularity 4*pi*A/P^2
maxEcc  = 0.85;             % maximum eccentricity
densityThr = 1.0;           % studs per 10 000 tire pixels -> STUDDED

results = table('Size',[0 6], 'VariableTypes',{'string','double','double','double','double','string'}, ...
    'VariableNames',{'Image','TireAreaPx','Candidates','Studs','StudsPer10kPx','Decision'});

for i = 1:numel(imageFiles)

    % ---------- 1) Read & resize ----------
    I = imread(imageFiles{i});
    s = targetSize / max(size(I,1), size(I,2));
    I = imresize(I, s);

    % ---------- 2) Convert to grayscale ----------
    if size(I,3) == 3, Igray = rgb2gray(I); else, Igray = I; end
    Igray = im2double(Igray);

    % ---------- 3) Create tire mask ----------
    % Tire is darker than the (white) background -> Otsu threshold, keep the
    % largest dark object, fill holes (rim / reflections), smooth the border.
    level    = graythresh(Igray);
    tireMask = Igray < level;
    tireMask = bwareafilt(tireMask, 1);                    % largest component = tire
    tireMask = imfill(tireMask, 'holes');
    tireMask = imclose(tireMask, strel('disk', 5));
    tireInner = imerode(tireMask, strel('disk', 8));       % ignore the bright outline
    tireArea = nnz(tireMask);

    % ---------- 4) Candidate studs ----------
    % Studs = small bright spots INSIDE the tire. A white top-hat keeps only
    % bright details smaller than the disk, so slow brightness changes and
    % large reflections are removed. Then an adaptive threshold.
    Ismooth = imgaussfilt(Igray, 0.8);                     % reduce pixel noise
    TH      = imtophat(Ismooth, strel('disk', tophatR));
    vals    = TH(tireInner);
    brightThr = mean(vals) + kStd*std(vals);
    cand = (TH > brightThr) & tireInner;
    cand = bwareaopen(cand, 3);                            % remove single-pixel noise
    cand = imfill(cand, 'holes');

    % ---------- 5) Connected components ----------
    CC    = bwconncomp(cand);
    stats = regionprops(CC, 'Area', 'Perimeter', 'Eccentricity');

    % ---------- 6) Filter candidates ----------
    studMask  = false(size(cand));
    studCount = 0;
    for k = 1:numel(stats)
        A = stats(k).Area;
        P = max(stats(k).Perimeter, 1);
        circ = 4*pi*A / P^2;
        if A >= minA && A <= maxA && circ >= minCirc && stats(k).Eccentricity <= maxEcc
            studCount = studCount + 1;
            studMask(CC.PixelIdxList{k}) = true;
        end
    end

    % ---------- 7) Decision rule ----------
    density   = studCount / tireArea * 1e4;                 % studs per 10 000 px of tire
    isStudded = density > densityThr;
    if isStudded, decision = "STUDDED TIRE"; else, decision = "NON-STUDDED TIRE"; end
    results = [results; {string(imageFiles{i}), tireArea, CC.NumObjects, studCount, density, decision}]; %#ok<AGROW>

    % ---------- 8) Visualization ----------
    figure('Position', [50 100 1400 450]);
    subplot(1,4,1); imshow(I); title(sprintf('Input: %s', imageFiles{i}), 'Interpreter','none');
    subplot(1,4,2); imshow(tireMask); title('Tire mask');
    subplot(1,4,3); imshow(cand); title(sprintf('Candidate studs (binary): %d', CC.NumObjects));
    subplot(1,4,4); imshow(I); hold on;
    visboundaries(studMask, 'LineWidth', 0.7);
    title(sprintf('%s (studs: %d)', decision, studCount));
    [~, base] = fileparts(imageFiles{i});
    exportgraphics(gcf, sprintf('result_%s.png', base));

    fprintf('%s: Otsu %.3f | candidate thr %.3f | tire %d px | candidates %d | studs %d | %.2f per 10k px -> %s\n', ...
        imageFiles{i}, level, brightThr, tireArea, CC.NumObjects, studCount, density, decision);
end

disp(results);
