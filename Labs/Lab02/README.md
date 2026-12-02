# Lab 2 – 2D Convolution & FIR Filters (Blur, Sharpen, Edges)

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

Script: `Lab02_convolution_FIR.m`. This is the teacher's lab code. I added code that saves every figure, a frequency-response plot, a separability timing test, and extra printed numbers. Image: `peppers.png` in grayscale (double, 0…1).

---

## 1) Delta image & impulse response
![](fig1_impulse_response.png)

Output: `sum = 1.000, non-zero pixels = 9, value = 0.1111`

Filtering a single bright pixel (a 2D impulse δ[m,n]) gives the **impulse response h[m,n]** of the filter: here, a 3×3 square where every value is 1/9 = 0.111. The kernel *is* the impulse response. Its sum is 1, so the filter keeps the average brightness of the image (DC gain = 1).

## 2) Low-pass: box vs Gaussian, separability
![](fig2a_lowpass.png)
![](fig2b_freq_response_box_vs_gauss.png)

- **Box 3×3:** slight blur. **Box 7×7:** strong blur. A large box can also give blocky, "ringing" artefacts around strong edges.
- **Gaussian 7×7 (σ = 1.2):** a smooth, natural-looking blur.
- The **frequency response** plot shows why. The box filter's response (a sinc shape) has **side lobes**: after its first zero it rises again, so some high frequencies pass through and some are even flipped in sign. The Gaussian's response decreases smoothly and monotonically, with no side lobes.

**Separability:**
- Filtering with the 2D Gaussian and with two 1D passes (horizontal, then vertical) gives the same result. The max difference is **4.4·10⁻¹⁶**, which is just floating-point rounding.
- Multiplications per pixel: **49 (2D 7×7) vs 14 (7 + 7)**. For a K×K kernel, that's K² vs 2K.
- My timing test with a 31×31 Gaussian gave **0.91 ms (2D) vs 1.09 ms (two passes)**. So in practice the manual separable version was *not* faster here. MATLAB's `imfilter` already detects separable kernels automatically and uses an optimized implementation, while my two separate `imfilter` calls add extra overhead (two function calls, two temporary images). The theoretical saving (961 vs 62 multiplications per pixel) matters most in your own code, e.g. on a microcontroller or GPU.

## 3) Unsharp masking (sharpen)
![](fig3_unsharp_masking.png)

mask = I − blur(I) contains only the **high-frequency details** (edges, texture). Adding it back (I + 1.0·mask) boosts these details.

| | Mean gradient magnitude (sharpness) |
|---|---|
| Original | 0.1272 |
| Blurred | 0.1002 (−21 %) |
| **Sharpened** | **0.1684 (+32 %)** |

Edges look crisper, but noise and texture are also amplified, and you can get light/dark halos along strong edges if the gain is too high.

## 4) Edges: Sobel & Laplacian
![](fig4_edges.png)

- **Sobel Gx** responds to horizontal intensity changes, so it highlights vertical edges. **Gy** does the opposite and highlights horizontal edges.
- **Gradient magnitude** √(Gx² + Gy²) shows all edges regardless of direction: the outlines of the peppers.
- **Laplacian** is a second-derivative filter. It responds to fine details and is very sensitive to noise, so it looks thinner and noisier than the Sobel magnitude.

These are **high-pass FIR filters**: their coefficients sum to 0, so flat areas give 0.

## 5) Correlation vs convolution
Output: `Max difference (conv2 vs imfilter with conv): 3.33e-16`

Convolution flips the kernel, and correlation does not. For the symmetric box kernel, flipping changes nothing, so `conv2` and `imfilter(...,'conv')` agree (difference = rounding error). For the **non-symmetric Sobel kernel**, the results differ by up to **5.9**, and correlation = −convolution exactly (flipping the Sobel kernel just changes its sign). The difference only matters for non-symmetric kernels.

## 6) Boundary handling
![](fig6a_boundary.png)
![](fig6b_boundary_corner.png)

Near the borders, part of the 7×7 kernel falls outside the image, so the filter has to "invent" the missing pixels:

| Mode | Missing pixels are | Mean abs difference vs replicate (3 edge rows) |
|---|---|---|
| replicate | the nearest edge pixel repeated | – |
| symmetric | a mirror image of the border | 0.0010 (almost the same) |
| circular | taken from the **opposite** side of the image | 0.0358 |
| zero | 0 (black) | **0.0666** |

Replicate and symmetric look natural. **Circular** mixes in pixels from the opposite edge (e.g. the bottom colours bleed into the top row). **Zero padding** gives a dark frame along the edges and corners.

---

## 7) Reflections

**1. Why is a Gaussian preferred over a large box low-pass?**
A Gaussian's frequency response decreases smoothly with no side lobes. A box filter's response is a sinc with side lobes, so it lets some high frequencies through and can flip their sign, which gives ringing and blocky artefacts. A Gaussian also weights near pixels more than far ones, which gives a more natural blur, and it is rotationally symmetric (blurs the same in all directions), while a box blurs more along the diagonals.

**2. What does separability do for computational cost?**
A separable K×K kernel = (K×1) ⋆ (1×K), so it can be done as two 1D passes. The cost drops from K² to 2K multiplications per pixel (7×7: 49 → 14; 31×31: 961 → 62) with the same result (difference 4.4·10⁻¹⁶). In my MATLAB test the manual two-pass version was not faster (0.91 vs 1.09 ms), because `imfilter` already uses an optimized/separable implementation internally. The benefit is biggest for large kernels in your own implementation.

**3. How do boundary modes change corners/edges?**
They decide which values are used outside the image. Replicate and symmetric keep edges natural (only 0.001 different from each other). Circular wraps around and brings in content from the opposite side. Zero padding darkens the border (largest change, 0.067), especially in the corners, where most of the kernel is outside the image.

---

## AI usage
I used Claude (Anthropic) to add the figure saving, the frequency-response plot, the separability/timing test and the extra measurements to the teacher's code, and to help with the explanations. I ran the script in MATLAB Online, and all numbers come from my own output.
