# Lecture 02 – Sampling and Aliasing

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam

## Objective
A vibration sensor in a machine condition monitoring system gives an analog signal that has to be sampled before MATLAB or AI algorithms can process it. In this investigation I sample a 10 Hz sine wave (1 s) with five different sampling frequencies (15, 20, 25, 50 and 100 Hz). I compare the samples with the original signal, check the Nyquist criterion, find where aliasing happens, and recommend a sampling frequency for a real system.

Files: `Lecture02_sampling_aliasing.m`, `original_signal.png`, `sampling_15Hz.png` … `sampling_100Hz.png`, and `sampling_all.png` (all five in one figure).

![Original signal](original_signal.png)

The "continuous" signal is made with a 10 kHz time step (1000 points per period), so it looks smooth like an analog signal.

## Nyquist Analysis
The Nyquist sampling theorem says the sampling frequency must be **more than twice** the highest frequency in the signal:

f_s > 2 · f_max = 2 · 10 Hz = **20 Hz**

| f_s | T_s = 1/f_s | Samples per period (f_s / 10 Hz) | Nyquist satisfied? |
|---|---|---|---|
| 15 Hz | 0.067 s | 1.5 | ❌ No (15 < 20) |
| 20 Hz | 0.050 s | 2.0 | ⚠️ Only the limit (not strictly greater) |
| 25 Hz | 0.040 s | 2.5 | ✅ Yes |
| 50 Hz | 0.020 s | 5 | ✅ Yes |
| 100 Hz | 0.010 s | 10 | ✅ Yes |

- **Which frequencies satisfy the criterion?** 25, 50 and 100 Hz. 15 Hz does not. 20 Hz is exactly the Nyquist rate, which is the borderline case.
- **Is sampling exactly at the Nyquist rate recommended?** **No.** At exactly 2 samples per period the result depends on the phase. For `sin(2π·10·t)` sampled at 20 Hz, every sample is at `sin(π·n) = 0`, so the samples are all zero and the signal disappears completely. In practice you also need margin for anti-aliasing filters (they are not ideal), noise, and signal components slightly above f_max.

## Results
- **15 Hz** (`sampling_15Hz.png`): only 1.5 samples per period. The line through the samples looks like a slower sine wave with **5 Hz** (|10 − 15| = 5 Hz). This is aliasing: the 10 Hz signal looks like a 5 Hz signal.
- **20 Hz** (`sampling_20Hz.png`): all samples land on the zero crossings, so they are all (almost) zero. The 10 Hz signal is completely lost.
- **25 Hz** (`sampling_25Hz.png`): 2.5 samples per period. Nyquist is satisfied, so in theory the signal can be reconstructed, but just connecting the samples gives an uneven shape with a beating amplitude. You can not read the waveform by eye.
- **50 Hz** (`sampling_50Hz.png`): 5 samples per period. The shape and frequency of the 10 Hz sine are clearly visible.
- **100 Hz** (`sampling_100Hz.png`): 10 samples per period. The samples follow the original signal very closely.

![All sampling frequencies](sampling_all.png)

## Aliasing Discussion
Aliasing occurs at **15 Hz**, where the 10 Hz signal appears as a 5 Hz signal. At **20 Hz** (exactly the Nyquist rate) the information is also lost, because all samples are zero. At 25, 50 and 100 Hz there is no aliasing.

Aliasing happens because sampling cannot tell apart frequencies that differ by a multiple of f_s. If f_s < 2·f, there are too few samples per period, and the same samples fit a lower frequency sine wave (here 15 − 10 = 5 Hz). After sampling it is impossible to know which one was the real signal, so the error can not be fixed later.

## Engineering Recommendation
I recommend **f_s = 100 Hz** (10 × f_max) for the vibration monitoring system:

- **Accuracy:** 10 samples per period show the shape and amplitude of the signal well. That is important for detecting changes in vibration level, and 25 Hz is not enough for this.
- **Robustness:** It gives a large margin above the Nyquist rate. Real machine vibration contains harmonics and noise above 10 Hz, and a simple anti-aliasing filter can be used before the ADC.
- **Processing requirements:** 100 samples per second per sensor is still a very small amount of data, so storage, transfer and processing (for example on an embedded/IoT device) are not a problem. Going much higher (e.g. 1 kHz) would only add data without much benefit for a 10 Hz signal.

50 Hz would be the minimum practical choice if resources were very limited.

## AI Usage
- **AI Tool Used:** Claude (Anthropic)
- **Prompt(s):** "Write a MATLAB script for my sampling and aliasing assignment: a 10 Hz sine wave for 1 s, sampled at 15, 20, 25, 50 and 100 Hz, with the samples shown as stems on top of the continuous signal, and save each figure as PNG. Also explain where aliasing happens."
- **Summary of AI Response:** The AI made a script with a 10 kHz time vector for the "continuous" signal, `stem` plots of the samples for each f_s, separate figures with `exportgraphics`, and a formula for the apparent (alias) frequency: `abs(f0 - fs*round(f0/fs))`. It explained that aliasing happens at 15 Hz (alias at 5 Hz), and that at exactly 20 Hz all samples of a sine are zero.
- **What I Modified:** <!-- Fill in: e.g. changed titles, colours, added the overview figure, or "nothing" -->
- **How I Verified the Results:**
  - Calculated the Nyquist rate by hand: 2 × 10 Hz = 20 Hz.
  - Calculated the alias at 15 Hz by hand: |10 − 15| = 5 Hz, and checked in `sampling_15Hz.png` that the line through the samples has 5 cycles in 1 s.
  - Checked the 20 Hz case by hand: sin(2π·10·n/20) = sin(πn) = 0 for every n, which matches the plot.
  - Counted the samples per period in the 50 Hz and 100 Hz plots (5 and 10).
