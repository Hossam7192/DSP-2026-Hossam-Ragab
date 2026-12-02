%% Lecture 6 - Practical Digital Filtering Assignment
% Digital Signal Processing (IT00BD97-3001), Savonia
% Author: Hossam Ragab
%
% Part A: FIR vs IIR low-pass on a synthetic sensor signal (known clean reference)
% Part B: Narrow band-stop (notch) for a 50 Hz hum added to the Handel recording
%
% Requires: Signal Processing Toolbox (fir1, butter, freqz, filtfilt)
% All figures are saved as PNG in the current folder.

clear; close all; clc;

fprintf('MATLAB version: %s\n', version);
fprintf('Signal Processing Toolbox installed: %d\n\n', ...
    ~isempty(ver('signal')));

%% ======================= PART A: SENSOR SIGNAL =========================
Fs = 1000;                         % Sampling frequency [Hz]
t  = (0:1/Fs:2-1/Fs)';             % 2 s
rng(7);
clean = sin(2*pi*5*t) + 0.35*sin(2*pi*12*t);
noise = 0.35*sin(2*pi*50*t) + 0.20*sin(2*pi*137*t) + 0.25*randn(size(t));
x     = clean + noise;

% Filter designs: 20 Hz low-pass
fc = 20;
bFIR = fir1(60, fc/(Fs/2), 'low');               % FIR, order 60 (61 taps), Hamming window
[bIIR, aIIR] = butter(4, fc/(Fs/2), 'low');      % IIR Butterworth, order 4

% Zero-phase filtering (offline): forward + backward
yFIR = filtfilt(bFIR, 1, x);
yIIR = filtfilt(bIIR, aIIR, x);

%% A1: Time-domain comparison (0.2 s section)
sec = t >= 0.9 & t < 1.1;          % 0.2 s from the middle (away from the edges)
figure('Name', 'A1 time domain', 'Position', [100 100 1000 450]);
plot(t(sec), x(sec), 'Color', [0.7 0.7 0.7]); hold on;
plot(t(sec), clean(sec), 'k', 'LineWidth', 2);
plot(t(sec), yFIR(sec), 'b--', 'LineWidth', 1.5);
plot(t(sec), yIIR(sec), 'r-.', 'LineWidth', 1.5);
hold off; grid on;
xlabel('Time (s)'); ylabel('Amplitude (a.u.)');
title('Part A: Sensor signal, 0.2 s section (0.9 - 1.1 s)');
legend('Noisy input', 'Clean reference', 'FIR (order 60) filtfilt', ...
       'IIR Butterworth (order 4) filtfilt', 'Location', 'best');
exportgraphics(gcf, 'A1_sensor_time_domain.png');

% Same plot at the start of the signal, to show edge effects
edge = t < 0.2;
figure('Name', 'A1b edges', 'Position', [100 100 1000 400]);
plot(t(edge), clean(edge), 'k', 'LineWidth', 2); hold on;
plot(t(edge), yFIR(edge), 'b--', 'LineWidth', 1.5);
plot(t(edge), yIIR(edge), 'r-.', 'LineWidth', 1.5);
hold off; grid on;
xlabel('Time (s)'); ylabel('Amplitude (a.u.)');
title('Part A: First 0.2 s (edge effects)');
legend('Clean reference', 'FIR', 'IIR', 'Location', 'best');
exportgraphics(gcf, 'A1b_sensor_edges.png');

%% A2: Magnitude responses
nfft = 4096;
[HF, f] = freqz(bFIR, 1, nfft, Fs);
[HI, ~] = freqz(bIIR, aIIR, nfft, Fs);
figure('Name', 'A2 frequency response', 'Position', [100 100 1000 450]);
plot(f, 20*log10(abs(HF)), 'b', 'LineWidth', 1.5); hold on;
plot(f, 20*log10(abs(HI)), 'r', 'LineWidth', 1.5);
xline(fc, 'k--', 'f_c = 20 Hz');
xline([50 137], ':', {'50 Hz', '137 Hz'});
yline(-3, 'k:', '-3 dB');
hold off; grid on;
xlim([0 200]); ylim([-100 5]);
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Part A: Magnitude response of the low-pass filters (single pass)');
legend('FIR order 60', 'IIR Butterworth order 4', 'Location', 'southwest');
exportgraphics(gcf, 'A2_sensor_frequency_response.png');

%% A3: Single-sided amplitude spectra
[fA, Px]  = ssSpectrum(x, Fs);
[~,  PF]  = ssSpectrum(yFIR, Fs);
[~,  PI]  = ssSpectrum(yIIR, Fs);
figure('Name', 'A3 spectra', 'Position', [100 100 1000 450]);
plot(fA, Px, 'Color', [0.6 0.6 0.6]); hold on;
plot(fA, PF, 'b', 'LineWidth', 1.2);
plot(fA, PI, 'r--', 'LineWidth', 1.2);
xline([5 12 50 137], 'k:', {'5', '12', '50', '137'});
hold off; grid on;
xlim([0 160]);
xlabel('Frequency (Hz)'); ylabel('Amplitude (a.u.)');
title('Part A: Single-sided amplitude spectra');
legend('Noisy input', 'FIR output', 'IIR output', 'Location', 'northeast');
exportgraphics(gcf, 'A3_sensor_spectra.png');

%% A4: Numbers - RMSE, component amplitudes, filter attenuation
rmse = @(y) sqrt(mean((y - clean).^2));
inner = t >= 0.1 & t < 1.9;                 % without the first/last 0.1 s
rmseIn = @(y) sqrt(mean((y(inner) - clean(inner)).^2));

fprintf('===== PART A =====\n');
fprintf('Filter sizes: FIR %d coefficients (b) | IIR %d b + %d a coefficients\n', ...
    numel(bFIR), numel(bIIR), numel(aIIR));
fprintf('\nRMSE vs clean           full 2 s   |  0.1-1.9 s (no edges)\n');
fprintf('  Noisy input        :   %.4f   |   %.4f\n', rmse(x),    rmseIn(x));
fprintf('  FIR output         :   %.4f   |   %.4f\n', rmse(yFIR), rmseIn(yFIR));
fprintf('  IIR output         :   %.4f   |   %.4f\n', rmse(yIIR), rmseIn(yIIR));

fprintf('\nAmplitude at component frequencies (from spectrum):\n');
fprintf('  f [Hz]   Clean    Noisy    FIR      IIR\n');
[~, Pc] = ssSpectrum(clean, Fs);
for fk = [5 12 50 137]
    [~, k] = min(abs(fA - fk));
    fprintf('  %5d   %.3f    %.3f    %.3f    %.3f\n', fk, Pc(k), Px(k), PF(k), PI(k));
end

fprintf('\nFilter attenuation (single pass, filtfilt doubles it in dB):\n');
fprintf('  f [Hz]   FIR [dB]   IIR [dB]\n');
for fk = [5 12 20 50 137]
    [~, k] = min(abs(f - fk));
    fprintf('  %5d   %8.1f   %8.1f\n', fk, 20*log10(abs(HF(k))), 20*log10(abs(HI(k))));
end

%% ======================= PART B: AUDIO HUM ===========================
load handel                         % provides y and Fs
FsA    = Fs;                        % Handel sample rate (8192 Hz)
xClean = y(:);
tAudio = (0:numel(xClean)-1)'/FsA;
xHum   = xClean + 0.15*sin(2*pi*50*tAudio);
fprintf('\n===== PART B =====\n');
fprintf('Audio Fs = %d Hz (> 102 Hz, so 50 Hz can be represented)\n', FsA);

% Narrow (49-51 Hz) and wide (45-55 Hz) 2nd-order Butterworth band-stop
[bN,  aN ] = butter(2, [49 51]/(FsA/2), 'stop');
[bW,  aW ] = butter(2, [45 55]/(FsA/2), 'stop');
yNarrow = filtfilt(bN, aN, xHum);
yWide   = filtfilt(bW, aW, xHum);

%% B1: Waveform comparison (short section)
s = tAudio >= 1.0 & tAudio < 1.1;   % 100 ms = 5 periods of 50 Hz
figure('Name', 'B1 audio waveform', 'Position', [100 100 1000 700]);
subplot(3,1,1); plot(tAudio(s), xClean(s), 'k'); grid on;
title('Clean audio (Handel)'); ylabel('Amplitude'); ylim([-1 1]);
subplot(3,1,2); plot(tAudio(s), xHum(s), 'r'); grid on;
title('With added 50 Hz hum (amplitude 0.15)'); ylabel('Amplitude'); ylim([-1 1]);
subplot(3,1,3); plot(tAudio(s), yNarrow(s), 'b'); grid on;
title('After 49-51 Hz band-stop (filtfilt)'); ylabel('Amplitude'); ylim([-1 1]);
xlabel('Time (s)');
exportgraphics(gcf, 'B1_audio_waveform.png');

%% B2: Spectra around 50 Hz
[fB, Pclean] = ssSpectrum(xClean, FsA);
[~,  Phum]   = ssSpectrum(xHum, FsA);
[~,  Pnar]   = ssSpectrum(yNarrow, FsA);
[~,  Pwid]   = ssSpectrum(yWide, FsA);
figure('Name', 'B2 audio spectra', 'Position', [100 100 1000 450]);
semilogy(fB, Phum, 'r'); hold on;
semilogy(fB, Pclean, 'k');
semilogy(fB, Pnar, 'b');
semilogy(fB, Pwid, 'g--');
xline(50, 'k:', '50 Hz');
hold off; grid on;
xlim([0 300]);
xlabel('Frequency (Hz)'); ylabel('Amplitude (log scale)');
title('Part B: Audio spectra, 0 - 300 Hz');
legend('Hum added', 'Clean', 'Band-stop 49-51 Hz', 'Band-stop 45-55 Hz', 'Location', 'northeast');
exportgraphics(gcf, 'B2_audio_spectra.png');

%% B3: Notch filter responses
[HN, fN] = freqz(bN, aN, 2^16, FsA);
[HW, ~ ] = freqz(bW, aW, 2^16, FsA);
figure('Name', 'B3 notch response', 'Position', [100 100 1000 400]);
plot(fN, 20*log10(abs(HN)), 'b', 'LineWidth', 1.5); hold on;
plot(fN, 20*log10(abs(HW)), 'g--', 'LineWidth', 1.5);
xline(50, 'k:', '50 Hz');
hold off; grid on;
xlim([20 80]); ylim([-80 5]);
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Part B: Band-stop filter responses (single pass)');
legend('49-51 Hz', '45-55 Hz', 'Location', 'southwest');
exportgraphics(gcf, 'B3_notch_response.png');

%% B4: Measurements
% Method: the 50 Hz amplitude is measured as the amplitude of the hum
% component only. Because the clean signal is known, (signal - clean) leaves
% just the hum (+ any change the filter made), and its spectrum at 50 Hz
% shows how much hum is left.
[~, k50] = min(abs(fB - 50));
[~, P_res_hum] = ssSpectrum(xHum    - xClean, FsA);
[~, P_res_nar] = ssSpectrum(yNarrow - xClean, FsA);
[~, P_res_wid] = ssSpectrum(yWide   - xClean, FsA);
fprintf('\n50 Hz amplitude of the hum (measured on signal - clean):\n');
fprintf('  Hum added           : %.4f\n', P_res_hum(k50));
fprintf('  After 49-51 Hz stop : %.5f  (%.1f dB reduction)\n', P_res_nar(k50), ...
    20*log10(P_res_nar(k50)/P_res_hum(k50)));
fprintf('  After 45-55 Hz stop : %.5f  (%.1f dB reduction)\n', P_res_wid(k50), ...
    20*log10(P_res_wid(k50)/P_res_hum(k50)));

[~, i50] = min(abs(fN - 50));
fprintf('\nFilter response at 50 Hz (single pass): narrow %.1f dB, wide %.1f dB\n', ...
    20*log10(abs(HN(i50))), 20*log10(abs(HW(i50))));

% How much of the real audio is changed by each filter?
rmseA = @(yy) sqrt(mean((yy - xClean).^2));
fprintf('\nRMSE vs clean audio: hum %.4f | narrow %.4f | wide %.4f\n', ...
    rmseA(xHum), rmseA(yNarrow), rmseA(yWide));
% How much would each filter change the CLEAN music (no hum at all)?
cN = filtfilt(bN, aN, xClean);
cW = filtfilt(bW, aW, xClean);
fprintf('Change to the clean music alone (RMS of difference): narrow %.5f | wide %.5f\n', ...
    rmseA(cN), rmseA(cW));

%% B5: Listening test (same playback gain: no soundsc, same scale factor)
gain = 0.8 / max(abs(xHum));
fprintf('\nPlaying: 1) hum added, 2) narrow band-stop, 3) wide band-stop ...\n');
sound(gain*xHum, FsA);    pause(numel(xHum)/FsA + 0.5);
sound(gain*yNarrow, FsA); pause(numel(xHum)/FsA + 0.5);
sound(gain*yWide, FsA);

%% ------------------------- Local functions ----------------------------
function [f, P1] = ssSpectrum(sig, Fs)
    % Single-sided amplitude spectrum
    sig = sig(:);
    N  = numel(sig);
    Y  = fft(sig);
    P2 = abs(Y/N);
    P1 = P2(1:floor(N/2)+1);
    P1(2:end-1) = 2*P1(2:end-1);
    f  = Fs*(0:floor(N/2))'/N;
end
