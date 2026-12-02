# Assignment 01 – Signal Visualization with MATLAB

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam

## Files
| File | Description |
|---|---|
| `Lecture01_signal_visualization.m` | MATLAB script for all tasks |
| `frequency_comparison.png` | Task 2: sine waves at 2, 5 and 10 Hz |
| `amplitude_comparison.png` | Task 3: sine waves with amplitude 0.5, 1 and 2 |
| `clean_vs_noisy_signal.png` | Task 4: clean vs noisy sine wave |

How to run: open `Lecture01_signal_visualization.m` in MATLAB and click **Run**. The PNG files are saved in the same folder.

All signals use a sampling frequency of 1000 Hz and a duration of 1 s.

## Task 1 – Sine wave
A sine wave with amplitude 1, frequency 5 Hz and duration 1 s: `x = sin(2*pi*5*t)`. The plot has a title, axis labels and a grid. In 1 second it shows exactly 5 full periods.

## Task 2 – Different frequencies
![Frequency comparison](frequency_comparison.png)

- **Which signal changes fastest?** The **10 Hz** signal. It repeats 10 times per second, so it goes up and down fastest.
- **Which signal has the lowest frequency?** The **2 Hz** signal.
- **How can you see the difference in the plots?** By counting the full cycles in the 1 second window: 2 cycles for 2 Hz, 5 for 5 Hz and 10 for 10 Hz. A higher frequency means the peaks are closer together (shorter period, T = 1/f: 0.5 s, 0.2 s and 0.1 s).

## Task 3 – Different amplitudes
![Amplitude comparison](amplitude_comparison.png)

All three signals use the same frequency (5 Hz) and the same y-axis, so they can be compared directly.

- **Which signal has the largest amplitude?** The signal with **A = 2**. Its peaks reach +2 and −2.
- **Does changing amplitude change frequency?** **No.** All three signals have the same number of cycles (5) and the peaks happen at the same times. Only the height of the wave changes.
- **Real-world example where amplitude is important:** In audio, amplitude corresponds to loudness. If the amplitude of a microphone signal is too large, the ADC saturates and the sound gets clipped (distorted).

## Task 4 – Adding noise
![Clean vs noisy](clean_vs_noisy_signal.png)

Noise: Gaussian noise with standard deviation 0.3 (`0.3*randn`), fixed seed `rng(0)` so the result is repeatable.

- **What changed after adding noise?** The signal is no longer a smooth curve. Every sample has a random error, so the line is jagged and the peaks are no longer exactly at ±1.
- **Can you still recognize the original signal?** **Yes.** The noise is smaller than the signal (σ = 0.3 vs amplitude 1), so the 5 Hz shape and its 5 cycles are still clearly visible.
- **Real-world source of noise:** Thermal (electronic) noise in sensors and amplifiers, for example in a microphone or an ECG sensor. Mains interference (50 Hz from power lines) is another common one.

## Task 5 – Saved figures
`frequency_comparison.png`, `amplitude_comparison.png` and `clean_vs_noisy_signal.png` are saved with `exportgraphics` and included in this folder.

## Task 6 – AI usage
- **AI Tool Used:** Claude (Anthropic)
- **Prompt:** "Write a MATLAB script for my assignment: a 5 Hz sine wave, subplots comparing 2/5/10 Hz and amplitudes 0.5/1/2, and a clean vs noisy sine wave. Save the figures as PNG."
- **What AI Suggested:** A script with one time vector `t = 0:1/fs:1` (fs = 1000 Hz), `sin(2*pi*f*t)` for the signals, `subplot` for the comparisons, `randn` for Gaussian noise and `exportgraphics` to save the PNG files.
- **Did the code work immediately?** <!-- Fill in: Yes / No, and what happened -->
- **What did you modify?** <!-- Fill in: e.g. changed the noise level, axis limits, titles -->
- **How did you verify the result?**
  - Counted the cycles in each plot: 2, 5 and 10 cycles in 1 second, so the frequencies are correct.
  - Checked that the peaks in the amplitude plot are at ±0.5, ±1 and ±2.
  - Checked that the sampling frequency (1000 Hz) is much higher than the highest signal frequency (10 Hz), so the waves look smooth and there is no aliasing.
  - Checked that the three PNG files were created and open correctly.
