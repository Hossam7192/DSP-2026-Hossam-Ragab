# Lecture 6 – Practical Digital Filtering

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

**Environment:** MATLAB R2026b (26.2.0.3468271) Update 2, MATLAB Online, with Signal Processing Toolbox (`fir1`, `butter`, `freqz`, `filtfilt`).

**Files**
| File | Content |
|---|---|
| `Lecture06_practical_filtering.m` | One runnable script for Part A and Part B. It prints all the numbers below. |
| `A1_sensor_time_domain.png` | Clean, noisy, FIR and IIR outputs, 0.9–1.1 s |
| `A1b_sensor_edges.png` | First 0.2 s (edge effects) |
| `A2_sensor_frequency_response.png` | Magnitude responses (dB) of the FIR and IIR low-pass filters |
| `A3_sensor_spectra.png` | Single-sided spectra of the noisy input and both outputs |
| `B1_audio_waveform.png` | Audio waveform: clean, with hum, after the 49–51 Hz band-stop |
| `B2_audio_spectra.png` | Audio spectra 0–300 Hz (log scale) |
| `B3_notch_response.png` | Responses of the narrow (49–51 Hz) and wide (45–55 Hz) band-stop filters |

---

## Part A – Filtering a sensor signal

**Signal:** f_s = 1000 Hz, 2 s. Wanted signal = sin(2π·5t) + 0.35·sin(2π·12t). Interference = 0.35·sin(2π·50t) + 0.20·sin(2π·137t) + Gaussian noise (σ = 0.25), `rng(7)`.

**Filters (cutoff f_c = 20 Hz):**
- **FIR:** `fir1(60, 20/500)`, order 60 → **61 coefficients**, Hamming window, linear phase.
- **IIR:** `butter(4, 20/500)`, 4th-order Butterworth → **5 + 5 = 10 coefficients**.

Both are applied with `filtfilt` (forward + backward), so there is no phase delay and the attenuation in dB is doubled. This is an offline comparison, not a real-time implementation.

### Time domain
![Time domain](A1_sensor_time_domain.png)

Both filters remove the fast ripple (50 Hz, 137 Hz and the noise), and the output looks like a smooth 5 Hz + 12 Hz wave. The **IIR output lies almost on top of the clean signal**. The **FIR output is visibly smoother and has slightly lower peaks**, because it also reduces the 12 Hz part of the wanted signal (see below). Because of `filtfilt`, neither output is shifted in time.

### Frequency responses
![Frequency response](A2_sensor_frequency_response.png)

| Frequency | FIR (single pass) | IIR (single pass) |
|---|---|---|
| 5 Hz | −0.3 dB | −0.0 dB |
| 12 Hz | −1.8 dB | −0.1 dB |
| **20 Hz (cutoff)** | −5.3 dB | **−3.0 dB** |
| 50 Hz | **−56.2 dB** | −32.1 dB |
| 137 Hz | −58.1 dB | −69.0 dB |

- The Butterworth filter is exactly −3 dB at 20 Hz and very flat below it.
- The `fir1` design puts the cutoff at the −6 dB point, and with only 61 taps the transition band is wide. It starts rolling off already at 5–12 Hz: −1.8 dB at 12 Hz, so −3.6 dB after `filtfilt`.
- At 50 Hz the FIR attenuates more (−56 dB vs −32 dB). The IIR falls faster just above 20 Hz and wins at 137 Hz.

### Spectra
![Spectra](A3_sensor_spectra.png)

| f [Hz] | Clean | Noisy | FIR out | IIR out |
|---|---|---|---|---|
| 5 | 1.000 | 0.999 | 0.930 | **0.999** |
| 12 | 0.350 | 0.350 | 0.230 | **0.343** |
| 50 | 0 | 0.346 | 0.000 | 0.001 |
| 137 | 0 | 0.205 | 0.000 | 0.000 |

- **5 Hz:** kept by both. The IIR keeps it almost perfectly (0.999), and the FIR loses about 7 % (0.930).
- **12 Hz:** the IIR keeps 98 % (0.343). The **FIR keeps only 66 % (0.230)**, so a part of the wanted signal is removed.
- **50 Hz and 137 Hz:** removed by both (≤ 0.001). After `filtfilt` both are attenuated far more than needed.
- The broadband noise above 20 Hz is also removed by both. Noise below 20 Hz remains, because no low-pass filter can separate it from the wanted signal.

### RMSE against the clean signal
| | RMSE (full 2 s) | RMSE (0.1–1.9 s, no edges) |
|---|---|---|
| Noisy input | 0.3801 | 0.3780 |
| FIR output | 0.1056 | 0.1063 |
| IIR output | **0.0548** | **0.0466** |

Both filters improve the signal a lot. The IIR output has about **half the error of the FIR output**. Most of the FIR error comes from attenuating the 12 Hz component, not from leftover noise.

**What RMSE can and cannot tell:** RMSE gives one number for the total difference from the clean reference, so it is good for comparing filters fairly when a clean signal exists. But it cannot tell *why* the error is there (leftover noise, lost signal, phase shift or edge effects), and it does not show *which* frequencies are wrong. That's why I also used the spectra and the frequency responses. In a real system there is usually no clean reference, so RMSE cannot be calculated at all.

### Edge effects
![Edges](A1b_sensor_edges.png)

`filtfilt` has to start and stop somewhere, so the first and last samples are less accurate. The IIR RMSE gets better when the edges are excluded (0.0548 → 0.0466), so most of its error is at the start and end. The FIR RMSE stays the same (0.1056 vs 0.1063), because its error is spread over the whole signal (the 12 Hz loss).

### FIR vs IIR – comparison
| | FIR (order 60) | IIR Butterworth (order 4) |
|---|---|---|
| Coefficients | 61 | 10 |
| Passband (5, 12 Hz) | Attenuates 12 Hz (−1.8 dB per pass) | Flat (−0.1 dB) |
| Transition | Wide, starts below 20 Hz | Steeper around 20 Hz |
| 50 Hz attenuation | −56 dB | −32 dB |
| Phase (single pass) | Linear (constant delay 30 samples = 30 ms) | Non-linear |
| Stability | Always stable | Must be checked (feedback) |
| Edge effects | Small | Larger at start/end |
| RMSE | 0.1063 | **0.0466** |

**When I would prefer each:**
- **IIR:** on a small microcontroller or in real-time sensor filtering, where few coefficients, low computation and low delay matter, and the phase does not need to be perfectly linear.
- **FIR:** when the waveform shape must be preserved (linear phase, e.g. ECG or pulse shapes in a streaming system), or when very high stop-band attenuation is needed, and there is enough processing power for more taps.

---

## Part B – Reducing a 50 Hz hum in audio

**Signal:** MATLAB's built-in `handel` recording, f_s = **8192 Hz** (> 102 Hz, so 50 Hz is representable, and the normalized edges 49/4096 and 51/4096 are below 1). A hum 0.15·sin(2π·50t) was added, so the clean audio is known.

**Filters:** 2nd-order Butterworth band-stop, applied with `filtfilt`:
- **Narrow:** `butter(2, [49 51]/(Fs/2), 'stop')`
- **Wide:** `butter(2, [45 55]/(Fs/2), 'stop')`

![Audio waveform](B1_audio_waveform.png)
![Audio spectra](B2_audio_spectra.png)
![Notch response](B3_notch_response.png)

**Waveform:** in the 100 ms section, the hum-added signal clearly shows a slow 50 Hz wave (5 periods) under the music. After the narrow band-stop, the waveform looks like the clean music again.

**Spectrum:** the hum-added spectrum has a tall, narrow peak at **50 Hz**. After filtering, the peak is gone, and the rest of the spectrum overlaps the clean spectrum. The wide filter makes a wider "hole" around 45–55 Hz.

### Measurement of the 50 Hz component
**Method:** the clean audio is known, so I took (signal − clean audio), which leaves only the hum plus any change made by the filter. I measured its amplitude at the 50 Hz bin of the single-sided FFT spectrum. I also read the filter response at 50 Hz with `freqz`.

| | 50 Hz amplitude | Reduction | Filter response at 50 Hz (single pass) |
|---|---|---|---|
| Hum added | 0.1355 | – | – |
| Band-stop 49–51 Hz | 0.00077 | **−44.9 dB** | −80.0 dB |
| Band-stop 45–55 Hz | 0.00015 | **−59.1 dB** | −52.0 dB |

(The measured hum is 0.1355 instead of 0.15 because the recording length is not a whole number of 50 Hz periods, so the 50 Hz bin does not hit 50 Hz exactly. This is the leakage effect from Lecture 5. The ratio before/after is still valid because both use the same bin.)

The filter response says the narrow notch is deeper at exactly 50 Hz, but the **measured** leftover hum is larger for the narrow filter. A very narrow band-stop has a long impulse response (it "rings" for a long time). The hum starts suddenly at t = 0, so the filter needs time to settle, and some hum leaks through at the beginning and end. The wide filter settles faster.

| RMSE vs clean audio | |
|---|---|
| Hum added | 0.1061 |
| After 49–51 Hz band-stop | 0.0053 |
| After 45–55 Hz band-stop | **0.0033** |
| **Change to the clean music alone** (filter applied to audio without hum) | narrow **0.00144**, wide 0.00227 |

### Listening comparison
All three versions were played with the same fixed gain (`sound` with one scale factor, not `soundsc`).
- **Hum added:** a constant low buzz/drone is heard under the choir the whole time, like an electrical hum from a bad cable or amplifier.
- **Band-stop 49–51 Hz:** the low buzz is gone, and the choir sounds the same as the original clean recording.
- **Band-stop 45–55 Hz:** the hum is also gone, and I could not hear a difference from the narrow version. Handel has almost no sound content between 45 and 55 Hz, so removing that band does not change the music audibly. On small laptop speakers the hum itself is quieter than on headphones, because small speakers reproduce 50 Hz poorly.

### Narrow vs wide band-stop
The wide 45–55 Hz filter removed more hum (−59 dB vs −45 dB) and would also handle a hum that drifts a little in frequency. But it changes more of the real music: on the clean audio alone, it changes the signal **58 % more** than the narrow filter (0.00227 vs 0.00144), because it also removes music content between 45 and 55 Hz (low bass notes). Handel has very little content that low, so the difference is not audible here. For music with deep bass, or for a speech/bass instrument recording, a wide notch would remove useful sound. That's the trade-off: **wider = more robust hum removal, narrower = better preservation of the useful signal.**

---

## Report questions

**1. Why is a 20 Hz low-pass reasonable for Part A, and what does it assume?**
The wanted signal only contains 5 Hz and 12 Hz, and the interference is at 50 Hz, 137 Hz and spread across all frequencies (noise). 20 Hz is above the highest wanted frequency (12 Hz) with some margin, and well below 50 Hz. The assumption is that **all useful sensor information is below 20 Hz**. If the sensor ever produced faster useful changes (e.g. a sudden step or a 30 Hz vibration), the filter would remove or smooth them.

**2. Which filter gives the better result?**
For my requirement, keeping the 5 Hz and 12 Hz components unchanged while removing 50 Hz, 137 Hz and noise, the **IIR Butterworth filter is better**. Evidence:
- **RMSE:** 0.0466 (IIR) vs 0.1063 (FIR), less than half the error.
- **Spectrum:** the IIR keeps 12 Hz at 0.343 of 0.350 (98 %), and the FIR keeps only 0.230 (66 %).
- **Frequency response:** at 12 Hz the IIR is −0.1 dB and the FIR −1.8 dB, because the 61-tap FIR has a wide transition band.
- **Efficiency:** the IIR uses 10 coefficients vs 61.

Both remove the 50/137 Hz interference completely, so attenuation is not the deciding factor here. A higher-order FIR (or a higher f_c) would close the gap but would cost more computation and delay.

**3. How would the implementation change for live, low-latency filtering?**
`filtfilt` cannot be used live, because it needs the future samples (it runs backwards). I would use `filter` (one direction, causal) and process the samples as they arrive, keeping the filter state between blocks. Then:
- The FIR would delay the signal by (61−1)/2 = **30 samples = 30 ms**, and the attenuation would be half the dB value of filtfilt.
- The IIR would have much less delay at low frequencies, but a **non-linear phase**, so the 5 Hz and 12 Hz parts would be shifted by different amounts, which slightly changes the waveform shape.
- For low latency, I would choose the low-order IIR (on a microcontroller, implemented as second-order sections for numerical stability) and check that the phase distortion is acceptable.

**4. Why a narrow band-stop for a steady 50 Hz hum? What if it drifted?**
A steady hum is one single frequency, so only a very small band around 50 Hz needs to be removed. A narrow band-stop removes it while leaving almost all the audio untouched (only 0.00144 RMS change on the clean music). If the hum **drifted** (mains frequency varies about ±0.1–0.5 Hz, or a generator with variable speed), I would:
- use a somewhat wider stop band (e.g. 48–52 Hz) as a compromise, or
- use an **adaptive notch filter** that tracks the hum frequency (e.g. LMS adaptive filter with a reference signal, or measure the hum frequency from the spectrum and update the notch), and
- also remove the **harmonics** (100 Hz, 150 Hz, …), because real mains hum is rarely a pure sine.

**5. One limitation and one improvement**
- **Limitation:** the interference is synthetic and perfect: a pure, constant 50 Hz sine with a known amplitude, and white Gaussian noise. Real sensor noise and real mains hum have harmonics, drift and non-white noise. I could also measure RMSE only because I knew the clean signal, which is not possible in a real system. The 50 Hz amplitude measurement is also affected by FFT leakage (0.1355 instead of 0.15).
- **Improvement:** test with real measured data (e.g. a real accelerometer or a recording with real mains hum), use a windowed FFT (e.g. Hann window) or a longer/whole-period recording for more accurate amplitude measurements, and test a causal real-time version with `filter`, measuring the delay as well as the error.

---

## AI Usage
- **Tool:** Claude (Anthropic)
- **How I used it:** to help write the MATLAB script (figures, the spectrum function, and the measurements) and to structure this report. The MATLAB results and numbers are from my own run of the script.
- **What I verified:** I ran the script in MATLAB Online and checked that every number in this report matches my Command Window output. I checked that the IIR response is −3 dB at 20 Hz and that the 50 Hz peak disappears in the spectra. I also listened to the three audio versions myself. <!-- Add anything you changed -->
