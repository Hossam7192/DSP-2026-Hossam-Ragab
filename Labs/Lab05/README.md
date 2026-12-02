# Lab 5 – Edge Detection and Segmentation

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

Script: `Lab05_edges_segmentation.m`. This is the teacher's lab code. I added code that saves the figures, a side-by-side comparison and zoom of all detectors, edge-pixel and segment counts, the Otsu threshold on the histogram, region statistics, and a cleaned segmentation. Image: `peppers.png` in grayscale.

---

## 1) Sobel and Prewitt
![](fig1_sobel_prewitt.png)

Sobel and Prewitt approximate the first derivative (the gradient) in x and y. Edges are where the gradient magnitude is above an automatic threshold (Sobel 0.0615, Prewitt 0.0604). Edges are **high-frequency** components (fast changes in intensity), and these filters are high-pass filters.

The two results are almost identical: 4757 vs 4740 edge pixels, 336 segments each. Sobel weights the centre row/column ×2, so it smooths slightly more. The edges are **broken into many short pieces** (mean segment length 14 px), and weaker edges are missing.

## 2) Canny
![](fig2_canny.png)

Canny with thresholds [0.05 0.2] gives **long, continuous, 1-pixel-thin contours**: 89 segments with a mean length of **76.6 px**, more than 5× longer than Sobel's. It finds more edges (3.47 % of the image) while still producing clean lines.

## 3) Laplacian of Gaussian (LoG)
![](fig3_log.png)
![](fig3b_all_detectors.png)
![](fig3c_zoom.png)

LoG smooths with a Gaussian and then takes the second derivative (Laplacian). Edges are the **zero-crossings**, where the second derivative changes sign. It finds the most edge pixels (4.27 %), but also many small closed loops and fragments from texture and noise: 622 segments with a mean length of only 13.5 px.

| Detector | Edge pixels | % of image | Segments | Mean segment length |
|---|---|---|---|---|
| Sobel | 4757 | 2.42 % | 336 | 14.2 px |
| Prewitt | 4740 | 2.41 % | 336 | 14.1 px |
| **Canny** | 6821 | 3.47 % | **89** | **76.6 px** |
| LoG | 8386 | 4.27 % | 622 | 13.5 px |

## 4) Otsu threshold segmentation
![](fig4a_otsu_mask.png)
![](fig4b_otsu_histogram.png)

Otsu threshold = **0.3961 (101 of 255)**, effectiveness 0.712. 27.5 % of the pixels are foreground (brighter than the threshold). The mask separates the bright peppers (the light green and yellow-ish ones and the bright parts of the red ones) from the darker background and darker peppers. A single gray threshold can't separate the peppers by colour, so some peppers are split into several pieces.

## 5) Labeled regions
![](fig5a_labeled_regions.png)
![](fig5b_cleaned_regions.png)

`bwlabel` finds **89 connected regions**. The 3 largest are 19 430, 15 683 and 5043 px, but **71 of the 89 regions are smaller than 20 px**. These are noise and small bright spots (highlights), not objects. After removing regions smaller than 200 px and filling holes (`bwareaopen` + `imfill`), **12 regions** remain, which is much closer to the real objects.

---

## 6) Reflections

**Which operator gives the thinnest, cleanest edges?**
**Canny.** Its edges are 1 pixel thin (non-maximum suppression) and connected: only 89 segments with a mean length of 76.6 px, compared with 336 short segments (14 px) for Sobel/Prewitt and 622 for LoG. Sobel/Prewitt edges are fragmented, and LoG finds many noisy small loops in textured areas.

**Why does Canny outperform simple gradient filters?**
Canny is a multi-stage algorithm, not just a filter + threshold:
1. **Gaussian smoothing** first, so noise does not create false edges.
2. **Gradient** magnitude and direction (like Sobel).
3. **Non-maximum suppression**: only the pixel with the maximum gradient *across* the edge is kept, so edges are 1 pixel thin.
4. **Hysteresis with two thresholds** (here 0.05 and 0.2): strong edges are always kept, and weak edges are kept only if they are connected to a strong edge. This keeps real but weak edges and connects the contours (89 long segments), while isolated noise is removed.

Sobel/Prewitt just threshold the gradient magnitude once, so weak parts of an edge drop out (gaps) and thick or noisy edges remain.

**How does Otsu relate to histogram-based thresholding?**
Otsu is an **automatic** histogram-based threshold. It tries every possible gray level t, splits the histogram into two classes (below and above t), and picks the t that **maximizes the between-class variance**, which is the same as minimizing the variance within each class. It works best when the histogram has two clear peaks (bimodal), like background vs objects. In the histogram figure, the red line (0.396) lies in the valley between the dark and bright groups. The effectiveness of 0.712 (1.0 = perfect separation) shows the two classes are fairly, but not perfectly, separated, which is why the mask also needed cleaning afterwards.

---

## AI usage
I used Claude (Anthropic) to add the figure saving, the comparisons, edge/segment counts, Otsu histogram plot, region statistics and the cleaning step to the teacher's code, and to help with the explanations. I ran the script in MATLAB Online, and all numbers come from my own output.
