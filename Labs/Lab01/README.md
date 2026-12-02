# Lab 1 – Image as a 2D Signal (Sampling, Quantization, Histograms, Enhancement)

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

Script: `Lab01_image_as_2D_signal.m`. This is the teacher's lab code. I added code that saves every figure as a PNG and prints numbers for the explanations. Image: MATLAB's built-in `peppers.png`.

---

## 0) Load and inspect the image
| Original RGB | Grayscale |
|---|---|
| ![](fig0a_original_rgb.png) | ![](fig0b_grayscale.png) |

Output: `Class: uint8 | Range: [8, 255] | Size: 384 x 512`

A grayscale image is a 2D signal I[m, n]: 384 rows × 512 columns of samples, each with an amplitude from 0 to 255 (uint8 = 8 bits). `rgb2gray` combines R, G and B into luminance (0.299R + 0.587G + 0.114B). This image uses almost the whole 8-bit range (8–255).

## 1) Quantization and dynamic range
![](fig1_quantization.png)

| | Step | Distinct gray levels | Mean error vs 8-bit |
|---|---|---|---|
| 8-bit | 1 | 248 | – |
| ~6-bit | 4 | 62 | 1.49 levels |
| ~4-bit | 16 | 16 | 7.32 levels |

Quantization rounds every pixel value down to a multiple of the step size, so fewer amplitude levels are available. The ~6-bit image looks almost identical to the 8-bit one (an average error of 1.5 levels is not visible). The ~4-bit image has only 16 gray levels, and **banding / posterization** appears: smooth gradients on the peppers and in the background turn into flat areas with visible "steps" between them.

## 2) Histogram and contrast stretching
![](fig2a_histograms.png)
![](fig2b_contrast_stretching.png)

- **Normalized** (`mat2gray`) maps min → 0 and max → 1. Because the image already spans 8–255, it looks almost the same as the original.
- **Contrast-stretched** (`imadjust(I,[0.2 0.8],[0 1])`) linearly maps the gray range 51–204 to the full 0–255, and clips everything below 51 to black and above 204 to white.
- The histogram gets **wider**: the standard deviation of the gray values grows from **46.6 to 70.5**, so mid-tone details have more contrast and are easier to see.
- But **36 % of all pixels are clipped** to pure black or pure white. You can see this as the tall spikes at 0 and 255 in the stretched histogram. Details in the dark shadows and bright highlights are lost, because many different values become the same 0 or 255.

## 3) Gamma correction
![](fig3_gamma.png)

| | Mean brightness |
|---|---|
| Original | 81.7 |
| γ = 0.6 | **124.4** (brighter) |
| γ = 1.6 | **47.3** (darker) |

Gamma correction is a **nonlinear** mapping: out = in^γ (with values scaled to 0…1). With γ < 1, dark values are raised much more than bright values, so the image gets brighter and shadow details become visible. With γ > 1, dark and mid values are pushed down, so the image gets darker and the contrast in the bright areas increases. Black (0) and white (1) stay the same, unlike contrast stretching, which is linear and clips.

## 4) Sampling and aliasing
![](fig4_sampling_aliasing.png)

The image was downsampled to 10 % (**384×512 → 39×52**) with `'nearest'`, which simply keeps every ~10th pixel without any filtering, and then upscaled back. The result is **blocky**, the edges become jagged ("staircase"), and fine texture is replaced by wrong, coarse patterns.

## 5) Optional: moiré demo
![](fig5_moire.png)

A synthetic "zone plate" (rings whose frequency increases toward the edges) was downsampled to 25 %. With `'nearest'` (no filter), the fine outer rings turn into false **moiré** patterns: new rings and curves that do not exist in the original. With an anti-aliasing low-pass filter before downsampling, the outer area becomes smooth gray instead. The detail is lost, but no false pattern is created.

---

## 6) Reflections

**1. Bit depth and banding/posterization**
Fewer bits mean fewer gray levels (256 → 64 → 16). With ~6 bits the step (4 levels) is too small to see, so the image looks the same (mean error 1.49). With ~4 bits, the step is 16 levels. Smooth gradients, like the shading on the peppers, are replaced by a few flat bands with visible edges between them. That's posterization (mean error 7.32 levels). The smoother the area, the easier the banding is to see.

**2. How contrast stretching changes the histogram and visibility of details**
It spreads the middle part of the histogram over the whole 0–255 range, so the histogram becomes wider (std 46.6 → 70.5) and differences between mid-tones become larger and easier to see. The price is clipping: 36 % of the pixels end up at 0 or 255, so details in very dark and very bright areas disappear.

**3. Why aggressive downsampling causes aliasing (Nyquist)**
An image is a 2D signal sampled in space. Fine details (edges, textures) are high spatial frequencies. Keeping only every 10th pixel reduces the sampling rate by 10×, so the new Nyquist limit is 10× lower. Any detail with a spatial frequency above this limit cannot be represented, and without a low-pass (anti-aliasing) filter first, it folds back as false low-frequency patterns: jagged edges, blocky artefacts and moiré. To avoid this, the image has to be blurred (low-pass filtered) before downsampling, as `imresize` does with its default anti-aliasing.

---

## AI usage
I used Claude (Anthropic) to add the figure saving, the extra printed measurements and the moiré demo to the teacher's code, and to help write these explanations. I ran the script in MATLAB Online myself. All numbers above are from my Command Window output, and the figures are the ones my run produced.
