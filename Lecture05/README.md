# Lecture 5 – Fourier Assignment (Fourier Series, DTFT and DFT)

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

```
Lecture05/
├── README.md
├── exercise-1/  exercise1.m, square-wave-comparison.png
├── exercise-2/  exercise2.m, two-frequency-spectrum.png, two-frequency-time.png
├── exercise-3/  exercise3.m, leakage-comparison.png
└── exercise-4/  exercise4.m, dtft-dft-comparison.png
```

---

## Exercise 1 – Build a square wave from harmonics
![Square wave comparison](exercise-1/square-wave-comparison.png)

x(t) = Σ (4/π)·sin(2πkt)/k for odd k = 1, 3, 5, …, H. The figure shows H = 1, 3, 9 and 25 together with the ideal square wave (dashed).

**Prediction (before running):** With only H = 1 the result is just a sine wave. Adding more odd harmonics should make the flat parts flatter and the jumps steeper, so it looks more and more like a square wave.

**Result – what changes as H increases?**
- H = 1: a pure 1 Hz sine with peak 4/π ≈ 1.27. It does not look like a square wave.
- H = 3: the top starts to flatten, with a visible ripple.
- H = 9 and 25: the flat parts are close to ±1, the ripple gets faster and smaller in the middle, and the transitions become much steeper.

Higher harmonics have higher frequencies, so they add the fast changes (sharp edges) that a single sine cannot make. Their amplitude is 1/k, so each new harmonic adds a smaller correction.

**Near the sharp transitions:** there is always an overshoot ("ringing") right next to each jump. It gets narrower as H increases, but it does **not** get smaller in height. The script measured:

| H | Max value | Overshoot (% of the jump −1 → +1) |
|---|---|---|
| 3 | 1.200 | 10.0 % |
| 9 | 1.182 | 9.1 % |
| 25 | 1.179 | 9.0 % |

This is the **Gibbs phenomenon**: with a finite number of harmonics, the overshoot stays at about 9 % of the jump. The ringing moves closer to the edge but never disappears.

---

## Exercise 2 – Find two frequencies with the FFT
![Time domain](exercise-2/two-frequency-time.png)
![Spectrum](exercise-2/two-frequency-spectrum.png)

**Prediction (before running):** two frequencies, **15 Hz with amplitude 0.8** and **40 Hz with amplitude 0.4**. So I expect two peaks, and the 15 Hz peak should be twice as high.

**Bin spacing:** N = f_s · T = 200 · 1 = 200 samples, so

Δf = f_s / N = 200 Hz / 200 = **1 Hz**

| | Expected | Measured (FFT) |
|---|---|---|
| Peak 1 | 15 Hz, 0.8 | 15.00 Hz, 0.800 |
| Peak 2 | 40 Hz, 0.4 | 40.00 Hz, 0.400 |

The measured peaks are exactly at the expected frequencies and amplitudes. Both 15 Hz and 40 Hz are whole multiples of Δf = 1 Hz, and both make a whole number of cycles in the 1 s recording, so each one falls exactly on one bin and there is no leakage. All other bins are (almost) zero. The factor 2 in `P1(2:end-1) = 2*P1(2:end-1)` is needed because the energy of a real sine is split between a positive and a negative frequency, and the single-sided spectrum adds them together.

---

## Exercise 3 – Spectral leakage
![Leakage comparison](exercise-3/leakage-comparison.png)

**My digit:** d = **4** → f₂ = 13.2 + 0.17·4 = **13.88 Hz**

Signal: x = 0.8·sin(2π·15t) + 0.4·sin(2π·13.88t), f_s = 200 Hz.

**Prediction (before running):** With a 1 s recording the bins are 1 Hz apart (…, 13, 14, 15 Hz …). 13.88 Hz is not on a bin and does not make a whole number of cycles in 1 s, so I expect its peak to appear at the nearest bin (14 Hz) with a **lower amplitude than 0.4**, and some of its energy to "leak" into the neighbouring bins. With 4 s the bins are 4 times closer (0.25 Hz), so the peak should be located more precisely.

**Results** (values from the plots / Command Window):

| Recording | N | FFT length | Bin spacing Δf | Around f₂ = 13.88 Hz | 15 Hz peak |
|---|---|---|---|---|---|
| 1 s | 200 | 200 | 1 Hz | 0.391 at 14 Hz, 0.053 at 13 Hz | 0.84 |
| 4 s | 800 | 800 | 0.25 Hz | 0.246 at 13.75 Hz and 0.264 at 14.00 Hz | 0.80 |
| 1 s, zero-padded | 200 | 800 | 0.25 Hz (interpolated) | wide, smooth lobe, highest ≈ 0.53 near 13.75 Hz | ≈ 0.84 |


**Explanation – leakage and bin spacing (Tasks 2–4):**
- **1 s:** 13.88 Hz does not fit a whole number of cycles in the 1 s window, so the FFT "sees" a sine that is cut off at the window edges. Its energy is spread over several bins instead of one: most of it goes to the nearest bin (14 Hz, 0.391), and the rest leaks to 13 Hz, 12 Hz and even into the **15 Hz bin**, which reads 0.84 instead of the true 0.80. So leakage changes the measured amplitude of the *other* frequency too.
- **4 s:** the bin spacing is Δf = f_s/N = 200/800 = **0.25 Hz**, so the frequency can be located more precisely (between 13.75 and 14.0 Hz). The 15 Hz peak is now clean (0.80), because 15 Hz fits a whole number of cycles in 4 s and the two peaks are better separated. But 13.88 Hz is almost exactly halfway between two bins, so its energy is **split into two bins** of about 0.25 each. A longer recording gives **better frequency resolution**, but it does not remove leakage when the frequency still falls between bins.

**Zero-padding (Task 5):** `fft(x, 4*length(x))` adds 600 zeros. The plot becomes a smooth curve with 0.25 Hz spacing, and you can see the real shape of each peak: a wide main lobe (about ±1 Hz) with side lobes, and the lobes of 13.88 Hz and 15 Hz overlap. Zero-padding does **not** add information. The values at the original 1 Hz bins are exactly the same as in the 1 s case (0.391 at 14 Hz, 0.84 at 15 Hz), and it only interpolates between them. It can not separate the two close frequencies like the real 4 s recording does, because the **real resolution depends on the recording length** (1/T = 1 Hz), not on the FFT length.

---

## Exercise 4 – DTFT vs DFT
![DTFT vs DFT](exercise-4/dtft-dft-comparison.png)

x[n] = [1 1 1 1]. The DTFT is X(e^jω) = Σ x[n]e^(−jωn), and its magnitude is |sin(2ω) / sin(ω/2)|. It is 4 at ω = 0.

**Task 4 – Compare the smooth DTFT with the DFT values.**
Every DFT value lies exactly **on** the DTFT curve. The DFT is simply the DTFT sampled at N equally spaced frequencies ω_k = 2πk/N.
- `fft(x,4)` gives |X| = [4, 0, 0, 0] at ω = 0, π/2, π, −π/2. With only 4 points it hits the peak at 0 and then exactly the zeros of the DTFT, so it looks like "one spike", and the shape of the main lobe and the side lobes is invisible.
- `fft(x,64)` gives 64 points along the curve, so it shows the main lobe and the side lobes.

**Task 5 – Why does `fft(x,64)` give more points? Does it add new samples?**
`fft(x,64)` pads the sequence with 60 zeros to length 64, and computes 64 frequency samples (spacing 2π/64 instead of 2π/4). It does **not** add any new information: the zeros are not real data, and the underlying DTFT is exactly the same. Zero-padding only samples the same continuous DTFT more densely, so the plot looks smoother and the true shape becomes visible.

**Task 6 – Where is the magnitude zero?**
From the DTFT plot, the magnitude is zero at **ω = ±π/2** and at **ω = ±π**. These are the frequencies where the 4 samples e^(−jωn) add up to zero (they point in opposite directions and cancel). They are exactly the frequencies that the 4-point DFT samples (except ω = 0), which is why `fft(x,4)` gives zeros there.

---

## AI Usage
- **Tool:** Claude (Anthropic)
- **How I used it:** to help write the MATLAB scripts (looping over H, plotting the DFT bins on top of the DTFT, the zero-padding comparison) and to check my explanations of the Gibbs phenomenon, bin spacing and leakage.
- **What I checked:** I ran all four scripts myself and compared the printed numbers with my predictions: the 15 Hz / 40 Hz peaks and amplitudes, Δf = 1 Hz, the ~9 % overshoot, and that |fft(x,4)| = [4 0 0 0]. <!-- Add anything you changed -->
