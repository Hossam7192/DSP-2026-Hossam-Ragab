# Lab 3 – Frequency-Domain Filtering with fft2

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

Script: `Lab03_frequency_filtering.m`. This is the teacher's lab code. I added code that saves every figure, a zoom/profile of the ringing, numerical comparisons, a correctly matched spatial Gaussian for section 5, and a timing test. Image: `peppers.png` in grayscale, 384 × 512.

---

## 1) Magnitude spectrum (log scale)
![](fig1_spectrum.png)

- `fft2` gives the 2D spectrum F(u,v). Its magnitude has a huge range, so `log(1+|F|)` is used to make it visible.
- **Without `fftshift`**, the zero frequency (DC) is in the corners. **With `fftshift`**, the DC is moved to the centre, with low frequencies near the centre and high frequencies toward the edges.
- The spectrum is brightest at the centre: most of the image energy is in low frequencies (smooth areas). The DC value F(1,1) = 62 960 = the sum of all pixels (mean 0.320 × 384 × 512).
- The bright lines through the centre come from strong straight edges, plus the image border (the FFT treats the image as periodic, so the left/right and top/bottom borders act like edges).

## 2) Low-pass masks
![](fig2_masks.png)

- **Ideal LP** (D₀ = 40): a hard circle. Frequencies inside it are kept 100 %, and everything outside is removed completely.
- **Gaussian LP** (σ = 20): a smooth bump that gradually reduces higher frequencies.

## 3) Applying the low-pass filters
![](fig3a_lowpass.png)
![](fig3b_ringing_zoom.png)

Filtering = multiply the spectrum by the mask, then `ifft2`. Both filters are symmetric, so the result is real (the max imaginary part was 0).

| | Energy kept | Pixels outside [0,1] (overshoot) |
|---|---|---|
| Ideal LP | 99.34 % | **0.28 %** |
| Gaussian LP | 96.77 % | 0.00 % |

- **Ideal LP:** the image is blurred and shows **ringing**, ripples parallel to strong edges. In the row profile (red line) the signal overshoots and oscillates next to each edge, and some pixels even go below 0 or above 1.
- **Gaussian LP:** a smooth blur with no ripples. The profile (blue) just rounds off the edges, and nothing is outside [0,1].
- The ideal filter keeps more energy, but it looks worse because of the ringing.

## 4) High-pass via complement
![](fig4_highpass.png)

H_HP = 1 − H_LP keeps only the high frequencies. The result is mostly gray (no DC/smooth parts) with the **edges and fine texture** visible. It's the same information the Gaussian LP removed.

## 5) Spatial vs frequency-domain Gaussian
![](fig5a_spatial_vs_freq_teacher.png)
![](fig5b_spatial_vs_freq_matched.png)

| Comparison | Max difference | Mean difference |
|---|---|---|
| Teacher's spatial σ = 1.2 vs frequency σ_f = 20 | 0.2934 | 0.0157 |
| **Matched** spatial (σx = 4.07, σy = 3.06, circular) vs frequency σ_f = 20 | **0.0001** | **0.000006** |

The teacher's version shows two *different* amounts of blur, because a frequency-domain Gaussian with σ_f = 20 bins does **not** correspond to a spatial σ of 1.2. The Fourier transform of a Gaussian is a Gaussian with the **inverse** width:

σ_spatial = N / (2π·σ_f) → σx = 512 / (2π·20) = **4.07** px, σy = 384 / (2π·20) = **3.06** px

With these matched values (and `'circular'` boundaries, because the FFT assumes a periodic image), the spatial and frequency-domain results are **practically identical** (max difference 0.0001). That confirms the **convolution theorem**: convolution in space = multiplication in frequency.

---

## 6) Reflections

**1. Why does the ideal LP cause ringing (Gibbs phenomenon)?**
The ideal LP has a sharp, discontinuous cutoff in frequency. Its spatial impulse response is a 2D sinc-like function (a jinc for a circular mask), with many positive and negative side lobes that decay slowly. Convolving the image with it spreads each edge into ripples on both sides, which is the ringing. It's the same Gibbs phenomenon as in a Fourier series with a truncated set of harmonics: the overshoot does not disappear, even though 99.34 % of the energy is kept. In my result, 0.28 % of the pixels even overshoot outside [0,1]. A Gaussian has no sharp cutoff, and its spatial response is also a Gaussian (always positive, no side lobes), so it has no ringing.

**2. What does fftshift do visually?**
It swaps the quadrants of the spectrum, so the zero frequency moves from the corner (1,1) to the centre. Then the low frequencies are in the middle and the frequency increases outward in every direction, which makes the spectrum easy to read and makes circular masks (D ≤ D₀) easy to define around the centre. `ifftshift` reverses this before `ifft2`.

**3. When is frequency-domain filtering computationally preferable?**
In theory, spatial filtering costs about K² multiplications per pixel for a K×K kernel, while FFT filtering costs about O(log(MN)) per pixel, independent of K. So the FFT wins for **large kernels**, for filters that are defined in frequency anyway (ideal/notch filters, removing periodic noise), or when the same spectrum is filtered many times. In my timing test the spatial `imfilter` was faster even for 61×61 (1.08 ms vs 2.72 ms). The FFT time stayed constant (≈ 2.7 ms for both kernel sizes), as expected, but `imfilter` is highly optimized and also uses separability for the Gaussian, so the crossover point is at even larger, non-separable kernels or larger images.

---

## AI usage
I used Claude (Anthropic) to add the figure saving, the ringing zoom, the measurements, the matched-σ comparison and the timing test to the teacher's code, and to help with the explanations. I ran the script in MATLAB Online, and all numbers come from my own output.
