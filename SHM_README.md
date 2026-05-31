# SHM-Sensor-Data-Processing

MATLAB processing pipeline for IoT sensor data collected from precast concrete elements during transportation — part of PhD research on Structural Health Monitoring (SHM) at Chung-Ang University (2020–2023).

---

## What This Does

Processes real multi-sensor data from a portable SHM system deployed on precast elements through a full 90-minute transport cycle. Three analysis modules:

| Module | Sensors | Output |
|--------|---------|--------|
| Tilt analysis | 3-axis accelerometer | Roll/pitch angles (Butterworth filtered) |
| Dynamic acceleration | 3-axis accelerometer | Shock & vibration events (mg) |
| Strain monitoring | 3-channel strain gauge array | Structural strain evolution (microstrain) |

---

## Signal Processing Pipeline

```
Raw sensor files (.txt)
        │
        ▼
Concatenation + startup noise removal (first 100 samples)
        │
        ▼
Offset calibration + sensitivity scaling
        │
        ├──► Tilt angles via arctangent (3-axis)
        │         └──► 5th-order Butterworth low-pass filter
        │
        ├──► Dynamic acceleration (baseline-removed, mg)
        │
        └──► Strain (zero-referenced, gauge factor conversion, calibrated)
```

---

## Sensor Specifications

- **Accelerometer:** 3-axis, 100 Hz sampling, sensitivity 0.4 g/unit
- **Strain gauges:** 3-channel array, gauge factor × 48000 conversion
- **Zero-strain reference:** Minutes 6–7 of transport (stable pre-lift condition)

---

## Files

| File | Description |
|------|-------------|
| `SHM_Transport_Analysis.m` | Main processing and visualisation script |

---

## Requirements

- MATLAB (R2018a or later)
- Signal Processing Toolbox (for `butter` and `filtfilt`)

---

## Related Publication

Umer, S. et al. *"Monitoring precast structures during transportation using a portable sensing system"*
**Automation in Construction**, 2022
[DOI: 10.1016/j.autcon.2022.104639](https://doi.org/10.1016/j.autcon.2022.104639)

---

## Context

Developed during PhD research on AI-based tension estimation and SHM of precast concrete structures.
**Thesis:** *Enabling smart monitoring for precast structures: AI-based tension estimation and delivery process quality monitoring*
Chung-Ang University, South Korea (2020–2023)

**Author:** Sadia Umer
