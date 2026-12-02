# Lecture 04 – Z-Transform and Sample Delays (MATLAB)

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

## Files
| File | Content |
|---|---|
| `Lecture04_ztransform_delays.m` | MATLAB script (teacher's code + Task 6, saves the figures) |
| `part1_original_and_delayed.png` | Original signal x[n] and delayed signal x[n−1] |
| `part2_output_b05_05.png` | Input and output for H(z) = 0.5 + 0.5z⁻¹ |
| `task6_output_b08_02.png` | Output for H(z) = 0.8 + 0.2z⁻¹ compared with 0.5 + 0.5z⁻¹ |

## Part 1 – A signal and its Z-transform
![Original and delayed](part1_original_and_delayed.png)

x[0] = 1, x[1] = 2, x[2] = 1 → X(z) = 1 + 2z⁻¹ + z⁻²

**1. Which sample does each term represent?**
In X(z) = Σ x[n]·z⁻ⁿ, the power of z⁻¹ tells the sample index and the coefficient is the sample value:
- **1** = 1·z⁰ → x[0] = 1
- **2z⁻¹** → x[1] = 2
- **z⁻²** → x[2] = 1

**2. Z-transform of the delayed signal.**
x[n−1] has samples 0, 1, 2, 1 at n = 0, 1, 2, 3:

Z{x[n−1]} = z⁻¹ + 2z⁻² + z⁻³ = **z⁻¹·X(z)**

**3. Why does a one-sample delay multiply X(z) by z⁻¹?**
Each sample x[n] is "tagged" with z⁻ⁿ. Delaying by one sample moves every value from index n to index n+1, so its tag changes from z⁻ⁿ to z⁻⁽ⁿ⁺¹⁾ = z⁻¹·z⁻ⁿ. Every term gets one extra factor z⁻¹, so the whole sum is multiplied by z⁻¹. This is why z⁻¹ is called the **unit delay**. The plot shows the same: the shape is the same, just one sample to the right.

## Part 2 – A system with one sample delay
![Output for b = 0.5, 0.5](part2_output_b05_05.png)

y[n] = 0.5x[n] + 0.5x[n−1] → H(z) = 0.5 + 0.5z⁻¹

**4. y[0] … y[3] by hand (x[−1] = 0, input [1 2 1 0]):**
| n | y[n] = 0.5x[n] + 0.5x[n−1] | Result |
|---|---|---|
| 0 | 0.5·1 + 0.5·0 | **0.5** |
| 1 | 0.5·2 + 0.5·1 | **1.5** |
| 2 | 0.5·1 + 0.5·2 | **1.5** |
| 3 | 0.5·0 + 0.5·1 | **0.5** |

MATLAB `filter` printed: `0.5000  1.5000  1.5000  0.5000`. This is the same as the hand calculation. The system is a 2-point moving average: each output is the average of the current and the previous input. y[3] = 0.5 exists because the last input sample is still "in" the delay.

**5. How does b = [0.5 0.5] represent H(z)?**
In `filter(b, a, x)`, b holds the coefficients of the numerator of H(z) in increasing powers of z⁻¹: b(1) multiplies z⁰ and b(2) multiplies z⁻¹. So b = [0.5 0.5] means H(z) = **0.5**·z⁰ + **0.5**·z⁻¹. The first 0.5 weights the current input x[n], and the second 0.5 weights the delayed input x[n−1]. `a = 1` means there is no feedback (no denominator), so this is an FIR filter.

## Task 6 – H(z) = 0.8 + 0.2z⁻¹
![Output for b = 0.8, 0.2](task6_output_b08_02.png)

b = [0.8 0.2] → y[n] = 0.8x[n] + 0.2x[n−1]

| n | y[n] | Result |
|---|---|---|
| 0 | 0.8·1 + 0.2·0 | **0.8** |
| 1 | 0.8·2 + 0.2·1 | **1.8** |
| 2 | 0.8·1 + 0.2·2 | **1.2** |
| 3 | 0.8·0 + 0.2·1 | **0.2** |

MATLAB `filter` printed: `0.8000  1.8000  1.2000  0.2000`, the same as the hand calculation.

**6. Which input sample now has more influence?**
The **current input x[n]** has more influence (weight 0.8), and the previous input x[n−1] has only 0.2. The output now follows the input much more closely: it is high at n = 1 (1.8, close to x[1] = 2) and drops quickly at n = 3 (0.2) when the input becomes 0. With [0.5 0.5] the output was a symmetric average (0.5, 1.5, 1.5, 0.5). The new system does less smoothing and has less "memory" of the past sample. The sum of the coefficients is 1 in both cases, so a constant input would pass with the same level.

## AI Usage
- **Tool used:** Claude (Anthropic)
- **How I used it:** To help structure the script (saving the figures, adding Task 6) and to check my explanations of z⁻¹ and the b coefficients.
- **What I verified:** I calculated y[0]–y[3] by hand for both systems and compared them with the values MATLAB printed. <!-- Add anything you changed -->
