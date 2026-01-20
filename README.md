# Noise Filter App – MATLAB Audio Processing Application

## 📌 Overview
The **Noise Filter App** is a MATLAB App Designer–based application for **audio noise detection and noise reduction** using file-based processing.  
Users can upload `.wav` audio files, automatically detect the dominant noise type, apply different filtering techniques, visualize results, and save both the filtered audio and processing logs.

This app is designed to work seamlessly in **MATLAB Online** and standard MATLAB environments.

---

## 🎯 Key Features

- Upload and process `.wav` audio files
- Automatic **noise type detection**
- Multiple **noise filtering algorithms**
- Adjustable **filter strength**
- Waveform and spectrogram visualization
- Save filtered audio output
- Save noise detection logs
- Simple and intuitive GUI

---

## 🧱 Application Architecture

The entire application is implemented using a single App Designer class:

NoiseFilterApp
│
├── UI Components
│ ├── Buttons (Upload, Process, Save Audio, Save Log)
│ ├── Dropdown (Filter Selection)
│ ├── Slider (Filter Strength)
│ ├── Checkbox (Visualization Toggle)
│ ├── Axes (Waveform & Spectrogram)
│
├── Audio Processing Logic
│ ├── Noise Detection
│ ├── Spectral Subtraction
│ ├── Wiener Filtering
│ ├── Adaptive Filtering
│
└── Logging & File Handling



---

## 🖥 User Interface Components

### Buttons
- **Upload File** – Load a `.wav` audio file
- **Process** – Detect noise and apply selected filter
- **Save Audio** – Save filtered audio as `FilteredAudio.wav`
- **Save Log** – Save processing history as `NoiseLog.txt`

### Controls
- **Filter Dropdown**
  - Spectral Subtraction
  - Wiener Filter
  - Adaptive Filter
- **Strength Slider**
  - Output scaling range: `0.5 ×` to `2 ×`
- **Visualization Toggle**
  - Enable or disable waveform and spectrogram plots

---

## 🔊 Audio Processing Flow

1. User uploads a `.wav` file
2. Audio is converted to **mono**
3. Noise type is automatically detected
4. Selected filter is applied
5. Output is scaled using the strength slider
6. Results are visualized (if enabled)
7. Filtered audio and logs can be saved

---

## 🧠 Noise Detection Logic

Noise detection is based on:
- **Spectral Centroid**
- **Zero-Crossing Rate (ZCR)**

### Noise Classification

| Condition | Detected Noise |
|---------|----------------|
| Low spectral centroid | Fan Noise |
| High zero-crossing rate | Typing Noise |
| Otherwise | Street Noise |

The detected noise type is displayed in the app and logged with a timestamp.

---

## 🧪 Filtering Algorithms Implemented

### 1️⃣ Spectral Subtraction
- Uses Short-Time Fourier Transform (STFT)
- Estimates noise from initial frames
- Subtracts noise magnitude spectrum
- Reconstructs signal using inverse STFT

### 2️⃣ Wiener Filter (Simplified)
- Implemented as a high-pass filter
- Mimics Wiener noise suppression behavior
- Lightweight and fast

### 3️⃣ Adaptive Filter
- LMS-like adaptive noise cancellation
- Uses synthetic reference noise
- Dynamically updates filter weights

---

## 📈 Visualization

When visualization is enabled:
- **Waveform Plot** shows time-domain signal
- **Spectrogram Plot** shows time–frequency representation

These plots help visually evaluate noise reduction effectiveness.

---

## 📂 Output Files

| File Name | Description |
|---------|-------------|
| `FilteredAudio.wav` | Noise-reduced audio output |
| `NoiseLog.txt` | Timestamped noise detection log |

---

## ▶ How to Run

1. Open MATLAB or MATLAB Online
2. Save the class file as `NoiseFilterApp.m`
3. Run the app using:
   ```matlab
   app = NoiseFilterApp;
