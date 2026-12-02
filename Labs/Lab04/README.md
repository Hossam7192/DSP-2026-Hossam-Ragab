# Lab 4 – Noise and Filtering

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

Script: `Lab04_noise_filtering.m`. This is the teacher's lab code. I added a fixed random seed (`rng(0)`), code that saves the figures, a full MSE/SNR/PSNR table, an edge-sharpness measure, and an adaptive Wiener filter for reflection 3. Image: `peppers.png` in grayscale (0…1).

---

## 1) Noise types
![](fig1_noise_types.png)

- **Gaussian noise** (mean 0, variance 0.01, σ = 0.1): every pixel gets a small random change, so the whole image looks grainy. This models sensor/electronic noise.
- **Salt & pepper noise** (density 0.05): 5 % of the pixels are replaced by pure black (0) or pure white (1), and the rest are untouched. This models dead pixels or transmission bit errors.

## 2) Quality metrics before filtering
| | MSE | SNR | PSNR |
|---|---|---|---|
| Gaussian noise | 0.0096 | 11.51 dB | 20.18 dB |
| Salt & pepper | 0.0158 | 9.34 dB | 18.00 dB |

**MSE** = mean of (noisy − clean)². **SNR** = 10·log₁₀(signal power / noise power). **PSNR** = 10·log₁₀(1² / MSE). Lower MSE = higher SNR/PSNR = better. Salt & pepper has the larger error, because although only 5 % of the pixels are wrong, each of them is wrong by a lot (up to 1.0).

## 3–5) Filtering results
![](fig4a_avg_vs_median.png)
![](fig4b_zoom_all_filters.png)
![](fig5_adaptive_wiener.png)

| Filter | Gaussian noise: MSE | SNR | PSNR | Salt & pepper: MSE | SNR | PSNR |
|---|---|---|---|---|---|---|
| Noisy (no filter) | 0.0096 | 11.51 | 20.18 | 0.0158 | 9.34 | 18.00 |
| Mean 3×3 | 0.0013 | 20.27 | 28.94 | 0.0021 | 18.04 | 26.70 |
| Gaussian 3×3 (σ 0.7) | 0.0018 | 18.67 | 27.34 | 0.0031 | 16.37 | 25.04 |
| Median 3×3 | 0.0019 | 18.59 | 27.26 | **0.0001** | **30.32** | **38.98** |
| Adaptive Wiener 5×5 | **0.0010** | **21.42** | **30.08** | 0.0049 | 14.43 | 23.10 |

**Salt & pepper:** the **median filter is by far the best**. MSE drops from 0.0158 to 0.0001 (PSNR +21 dB), and the dots almost completely disappear. The mean and Gaussian filters do **not** remove the dots. They only spread each one into a gray smudge (MSE 0.0021–0.0031).

**Gaussian noise:** the linear filters work well, because the noise is small and random and averages out. The adaptive Wiener filter is the best (PSNR 30.08 dB), then the mean filter (28.94 dB). The median filter also helps (27.26 dB), but it is not the best tool for this noise.

**Edge sharpness** (mean gradient on the true edges of the clean image, Gaussian-noise case):

| Original | Mean 3×3 | Gaussian 3×3 | Median 3×3 | Wiener 5×5 |
|---|---|---|---|---|
| 0.496 | 0.413 | 0.484 | 0.453 | 0.379 |

The mean filter reduces the edge strength clearly (−17 %). The median keeps the edges better (−9 %). The Gaussian 3×3 seems to keep the most, but that's partly because it removes less noise (σ = 0.7 is a weak filter), and the remaining noise also adds gradient. The Wiener filter has the lowest value here even though it has the best MSE. It removes the most noise, which also lowers the gradient. So this measure should be read together with the MSE table.

---

## 6) Reflections

**Which noise is best removed by the median filter? Why?**
**Salt & pepper (impulse) noise.** MSE went from 0.0158 to 0.0001 (PSNR 18.00 → 38.98 dB). The median sorts the 9 values in the 3×3 window and picks the middle one. Salt (1) and pepper (0) pixels are extreme values, so they end up at the ends of the sorted list and are simply ignored, as long as fewer than half of the pixels in the window are noisy (here only about 5 %). The output is a real neighbouring value, not a mix, so no smudge is left. A mean filter instead adds the extreme value into the average, so the dot becomes a gray blob.

**Why does linear filtering blur edges more?**
A linear filter (mean, Gaussian) computes a weighted average of all pixels in the window. At an edge, the window contains pixels from both sides, so the output becomes an intermediate value and the sharp step turns into a ramp. It cannot tell an edge from noise, because it treats every pixel the same. The median picks one of the existing values, and at a straight edge the majority of the window is on one side, so the edge stays sharp (edge gradient 0.453 for median vs 0.413 for mean in my test).

**How could we design adaptive filters to preserve detail?**
Make the filter change its strength depending on the local image content:
- **Adaptive Wiener (`wiener2`)**: estimates the local mean and variance in each window. In flat areas (low variance, mostly noise) it smooths strongly. Near edges and texture (high variance) it smooths very little. In my test it gave the best result for Gaussian noise (PSNR 30.08 dB).
- **Adaptive median**: increase the window size only where impulse noise is detected, and only replace pixels that are actually noisy (0 or 1), not all pixels.
- **Edge-preserving filters** such as the **bilateral filter** (weights by both distance *and* intensity difference, so pixels across an edge get little weight), anisotropic diffusion or non-local means.
- Choose the filter based on the noise type: median for impulse noise, Wiener/Gaussian for Gaussian noise. Wiener is poor for salt & pepper (PSNR only 23.10 dB), because the extreme values make the local variance large and it stops smoothing there.

---

## AI usage
I used Claude (Anthropic) to add the random seed, the figure saving, the metrics table, the edge-sharpness measure and the Wiener filter to the teacher's code, and to help with the explanations. I ran the script in MATLAB Online, and all numbers come from my own output.
