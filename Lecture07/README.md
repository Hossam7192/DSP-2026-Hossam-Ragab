# Lecture 7 – Audio Analysis and AI (Individual Assignment)

Digital Signal Processing (IT00BD97-3001), Savonia
Author: Hossam Ragab

## Selected option
**Option C – Analyse an environmental sound** (dog bark)

## Audio file
| | |
|---|---|
| File | `classification/1-100032-A-0.wav` from the course audio dataset ZIP (`data/manifest.csv`) |
| Label / split | dog / train |
| Original source | ESC-50 dataset (K. J. Piczak), https://github.com/karolpiczak/ESC-50 |
| License | CC BY-NC 3.0, individual attribution in the dataset's `licenses/ESC50_LICENSE.txt` |
| Length | 5.00 s |

The audio file itself is not included in this repository. It is identified by filename, as allowed by the assignment.

## Settings
- Audio resampled to **16 kHz mono** with `librosa.load(sr=16000, mono=True)`
- Spectrograms: STFT with a **Hann** window, **n_fft = win_length = 512 and 2048**, **hop = 160 samples (10 ms)** for both
- Whole-clip spectrum: FFT with a Hann window, single-sided, in dB
- Event detection: short-time RMS (512-sample frames, hop 160), interval around the loudest frame where RMS > 30 % of its maximum
- Frequency region: band containing 10 %–90 % of the energy inside that interval

## How to run
1. Open `analysis.ipynb` in Google Colab (File → Upload notebook).
2. Download the course **Audio dataset ZIP** from Moodle (Lecture 7).
3. Click **Runtime → Run all** and upload the ZIP when the first cell asks for it.
4. The figures are saved in `results/`.

Libraries: `numpy`, `matplotlib`, `librosa`, `pandas` (all preinstalled in Colab).

## Results
| Figure | Content |
|---|---|
| `results/results/waveform_and_spectrum.png` | Waveform and frequency spectrum of the whole clip |
| `results/results/spectrogram_512_vs_2048.png` | Spectrograms with window 512 vs 2048 samples |
| `results/results/selected_region.png` | Selected time interval and frequency region marked on both spectrograms |
| `results/results/rms_energy.png` | Short-time RMS energy with the threshold and selected interval |

![Waveform and spectrum](results/results/waveform_and_spectrum.png)
![Spectrograms](results/results/spectrogram_512_vs_2048.png)
![Selected region](results/results/selected_region.png)

| Measurement | Value |
|---|---|
| Events in the clip | 1 bark |
| Selected time interval | **2.27 – 2.39 s** (120 ms) |
| Selected frequency region (10–90 % energy) | **850 – 2282 Hz** (median 1607 Hz, centroid 1521 Hz) |
| Strongest frequency (whole clip) | ≈ 852 Hz |
| Window 512 | 32 ms, bin spacing 31.25 Hz |
| Window 2048 | 128 ms, bin spacing 7.81 Hz |

## Main conclusion
The clip contains one short (≈ 120 ms), broadband bark at 2.27–2.39 s, with most of its energy between about 0.85 and 2.3 kHz. The **512-sample window** shows the start and end of the bark sharply (good time resolution) but blurs fine frequency detail. The **2048-sample window** shows narrow frequency bands more clearly (4× finer frequency resolution), but its 128 ms window is longer than the bark itself, so the bark is smeared in time. For short transient sounds like a bark, the shorter window is the better choice. This is the STFT time–frequency trade-off: Δf = f_s/N vs Δt ≈ N/f_s.

## Limitation
Only one clip with one bark was analysed, so the frequency region can not be generalised to all dog barks. Also, resampling to 16 kHz removes all content above 8 kHz, and the event boundaries depend on my chosen threshold (30 % of max RMS). More details are in section 6 of the notebook.

## AI usage
I used Claude (Anthropic) to help write the notebook code (loading the audio from the manifest, the spectrogram comparison, and the automatic event and frequency-region detection) and to structure the explanations. I ran the notebook myself in Google Colab, listened to the clip, and checked that the numbers in this README and in the notebook match my outputs (2.27–2.39 s, 850–2282 Hz, 512 vs 2048 window properties).
