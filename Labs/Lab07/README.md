# Lab 7 – Traditional vs AI Gaussian Filters

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

Script: `Lab07_traditional_vs_AI_denoising.m`. This is the teacher's code (adaptive Wiener vs the pre-trained **DnCNN** network on `cameraman.tif`). I added a fixed random seed, code that saves the figures, **MSE**, the traditional **mean, median and Gaussian** filters from the learning outcomes, a zoom on details, a timing test, and a test at four noise levels.

---

## 1) Gaussian noise
Gaussian noise with σ = 0.04 (variance 0.0016) is added to the cameraman image (0…1). Every pixel gets a small random error, so the image looks grainy, especially in the smooth sky.

## 2–3) Traditional vs AI filter
![](fig1_wiener_vs_dncnn.png)
![](fig2_all_filters.png)
![](fig3_zoom_details.png)

- **Mean 3×3 / Gaussian σ = 1:** remove the grain, but blur everything, including the camera, the tripod and the face.
- **Median 3×3:** less blur on edges, but leaves a blotchy texture. Median is made for impulse noise, not Gaussian noise.
- **Adaptive Wiener 5×5:** smooths strongly in flat areas (sky, coat) and less near edges, because it adapts to the local variance.
- **DnCNN** (a deep convolutional network with 20 layers, trained on many noisy/clean image pairs): it predicts the *noise* and subtracts it. The result is the cleanest: smooth areas are flat and edges such as the tripod and coat stay sharp.

## 4) Quality metrics (σ = 0.04)
| Method | MSE | PSNR (dB) | SSIM |
|---|---|---|---|
| Noisy image | 0.00154 | 28.14 | 0.632 |
| Mean 3×3 | 0.00268 | 25.71 | 0.783 |
| Median 3×3 | 0.00219 | 26.60 | 0.766 |
| Gaussian σ = 1 | 0.00254 | 25.95 | 0.812 |
| Traditional (Wiener 5×5) | 0.00061 | 32.13 | 0.883 |
| **AI (DnCNN)** | **0.00054** | **32.65** | **0.900** |

- **MSE** = mean squared difference from the original. **PSNR** = 10·log₁₀(1/MSE) in dB, higher is better. **SSIM** compares local structure, contrast and brightness (1 = identical), which matches human perception better.
- **The simple filters have a *worse* PSNR than the noisy image** (25.7–26.6 dB vs 28.1 dB). The noise is quite weak (σ = 0.04), and the cameraman image has many sharp edges and fine details. A fixed blur creates a bigger error at all those edges than the noise it removes. But their SSIM is higher (0.77–0.81 vs 0.63): the image *looks* cleaner, because the grain is gone. This shows that one metric is not enough.
- **Wiener and DnCNN improve both metrics a lot.** DnCNN is the best (+4.5 dB PSNR, SSIM 0.90), and Wiener is close behind (+4.0 dB, SSIM 0.88).
- **Run time:** Wiener 3.4 ms vs DnCNN 536 ms, so the AI filter is about **150× slower** on the CPU.

## 5) Different noise levels
| σ | Noisy PSNR / SSIM | Wiener PSNR / SSIM | DnCNN PSNR / SSIM |
|---|---|---|---|
| 0.02 | 33.99 dB / 0.840 | **36.89 dB / 0.946** | 35.12 dB / 0.934 |
| 0.04 | 28.10 dB / 0.631 | 32.11 dB / 0.882 | **32.61 dB / 0.899** |
| 0.08 | 22.26 dB / 0.403 | 27.63 dB / 0.753 | **29.73 dB / 0.839** |
| 0.15 | 17.00 dB / 0.240 | 23.84 dB / 0.580 | **26.59 dB / 0.739** |

- **The AI filter does not always win.** At very low noise (σ = 0.02), the Wiener filter is better (36.89 vs 35.12 dB). DnCNN removes some real fine detail as if it were noise, while Wiener, which knows the exact noise variance, barely changes the image.
- **The stronger the noise, the bigger DnCNN's advantage:** +0.5 dB at σ = 0.04, +2.1 dB at σ = 0.08 and **+2.75 dB at σ = 0.15**, with a much higher SSIM (0.74 vs 0.58). With heavy noise, the network's learned knowledge of what real image structures look like helps it recover edges that a local statistics filter cannot separate from noise.

---

## Conclusions
- **For Gaussian noise, simple linear filters (mean, Gaussian) and the median are not good enough.** They remove the grain but blur details, and at moderate noise they even make the PSNR worse.
- The **adaptive Wiener filter** is a strong traditional method: it is fast (3 ms), needs no training, and was the best at low noise.
- The **AI (DnCNN) filter** gives the best quality at moderate to high noise (up to +2.75 dB over Wiener) and preserves texture better. But it is ~150× slower, needs a trained network (Deep Learning Toolbox) and is a "black box": it can also remove real details at low noise, and it only works well for the noise type it was trained on (Gaussian, grayscale).
- **Choice:** for real-time or embedded systems with mild noise, Wiener. For offline processing of noisy images where quality matters most, DnCNN.

---

## AI usage
I used Claude (Anthropic) to extend the teacher's code (seed, figure saving, MSE, the extra traditional filters, the zoom, the timing and the noise-level loop) and to help with the explanations. I ran the script in MATLAB Online, and all numbers come from my own output.
