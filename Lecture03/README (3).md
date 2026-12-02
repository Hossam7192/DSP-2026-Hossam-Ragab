# Lecture 03 – Discrete-Time Signal Operations and Convolution

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

## Files
| File | Content |
|---|---|
| `Lecture03_convolution.m` | MATLAB script for all tasks (runs from start to end) |
| `signal_operations.png` | Task 1: noisy signal and amplitude-scaled signal |
| `signal_delay.png` | Task 2: noisy signal and signal delayed by 5 samples (extra figure) |
| `noise_filtering.png` | Task 3: clean, noisy and 5-point filtered signal |
| `filter_comparison.png` | Task 4: clean, noisy, 5-point and 15-point filtered signals |

The clean signal is `sin(0.1πn)` for n = 0…100. One period is 2π / 0.1π = **20 samples**. The noise is Gaussian with standard deviation 0.4, and `rng(1)` makes it the same every run.

## Task 1 – Amplitude scaling
![Signal operations](signal_operations.png)

`scaled = 2*measured`. Every sample value is multiplied by 2.
- **Amplitude:** doubled. The peaks go from about ±1.4 to about ±2.8, and the noise is also doubled.
- **Frequency:** did not change. The scaled signal still has one period every 20 samples.
- **Sample positions:** did not change. Each sample stays at the same index n; only its value changes.

## Task 2 – Signal delay
![Signal delay](signal_delay.png)

`delayed = [zeros(1,5), measured]`, which is y[n] = x[n − 5].
- **Direction:** the signal moved **5 samples to the right** (later in time). The first 5 samples are zeros, and the signal is 5 samples longer (106 samples).
- **Shape:** did not change. Every value is the same, just at a later index.
- **Real-world causes of delay:** processing time in a filter or DSP chip, the buffering of samples (e.g. audio buffers), transmission time in a cable or wireless link, or the delay of an FIR filter (a moving average of length M delays the signal by (M−1)/2 samples).

## Task 3 & 4 – Moving-average filters
![Noise filtering](noise_filtering.png)
![Filter comparison](filter_comparison.png)

The script also prints some numbers (RMS error against the clean signal, and the gain of each filter at the signal frequency), which I used to support my answers:

| Signal | RMS error vs clean (samples 8–94) | Peak amplitude |
|---|---|---|
| Clean | – | 1.00 |
| Noisy | 0.401 | – |
| 5-point filtered | **0.183** | 1.11 |
| 15-point filtered | 0.507 | 0.49 |

| Filter | Gain at the signal frequency ω = 0.1π |
|---|---|
| 5-point | 0.90 |
| 15-point | 0.30 |

The 5-point filter more than halves the error (0.401 → 0.183). The 15-point filter makes the error **bigger** than without filtering (0.507 > 0.401), because it shrinks the sine wave itself.

## README Questions

**1. Which operation changed the signal amplitude?**
Amplitude scaling (Task 1). Multiplying by 2 doubled every sample, signal and noise together. The delay did not change the amplitude at all. The 15-point moving average also clearly *reduced* the amplitude of the sine wave (see question 7).

**2. How did the five-sample delay change the signal?**
It shifted the whole signal 5 samples to the right. The values and the shape are exactly the same, but each value now appears 5 samples later, and the first 5 samples are zero.

**3. What does the impulse response h[n] represent?**
h[n] is the output of the filter when the input is a single impulse δ[n]. It fully describes an LTI system. For the 5-point moving average, h[n] = [1/5, 1/5, 1/5, 1/5, 1/5]: each output sample is the average of 5 input samples with equal weights.

**4. How did convolution change the noisy signal?**
Convolution with h5 replaces each sample with the average of itself and its neighbours (`conv(..., 'same')` keeps the output centred and the same length). The random noise changes sign from sample to sample, so it partly cancels in the average, while the slow sine wave stays. The output is much smoother and closer to the clean signal. At the edges (first and last 2 samples for h5, 7 for h15) the result is less accurate, because `'same'` pads with zeros there.

**5. What differences did you observe between the 5-point and 15-point filters?**
The 15-point output (black dashed line in `filter_comparison.png`) is much smoother: almost all the small noisy ripples are gone. But its peaks reach only about 0.49 instead of 1.00, so it is much flatter than the clean signal. The 5-point output (red) still has some small ripples (its peaks reach 1.11 because a bit of noise is left), but it follows the clean sine wave closely in both shape and height.

**6. Which filter removed more noise?**
The 15-point filter removed more of the *noise*. Averaging more samples reduces random noise more: the noise standard deviation drops by about 1/√M, so from 0.4 to about 0.18 (M = 5) and about 0.10 (M = 15). But it also removed a lot of the *signal*, so its total error against the clean signal is the largest (0.507). Removing the most noise is not the same as giving the best result.

**7. Did the longer filter remove or distort useful signal information?**
Yes, it distorted the signal. The sine period is 20 samples, and a 15-sample window covers 3/4 of a period, so it averages the positive and negative parts of the sine together. The gain at the signal frequency is only about 0.30, and in my plot the peaks dropped from 1.00 to 0.49. The filter removes noise, but it also removes a large part of the useful signal, which is why its RMS error (0.507) is even worse than the unfiltered noisy signal (0.401).

**8. Which filter would you recommend for this signal? Explain your decision.**
The **5-point filter**. It gave the lowest error against the clean signal (0.183, compared with 0.401 noisy and 0.507 for 15-point). Its window (5 samples) is short compared with the signal period (20 samples), so it keeps about 90 % of the signal amplitude and the correct shape while still reducing the noise clearly. The 15-point filter is "too strong" for this signal: it looks smooth, but the amplitude is wrong, which would give wrong measurements.

**9. One real engineering application of moving-average filtering:**
Smoothing sensor readings in embedded/IoT systems, for example a temperature or distance sensor on a microcontroller. Averaging the last N readings removes random noise before the value is shown or used for control. It's simple and needs very little computation.

## AI Usage
- **Tool used:** Claude (Anthropic)
- **How I used it:** I asked for help completing the starter code (the scaling and delay lines and the figure for each task), and for an explanation of why the 15-point filter reduces the amplitude.
- **What I verified or changed:** <!-- Fill in: e.g. "I ran the script and checked that all figures have title, labels, grid and legend. I checked that the delayed signal starts 5 samples later in the plot, and compared the RMS numbers with my answers." -->
