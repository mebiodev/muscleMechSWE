# Acquisition sequence

The data were acquired on a Verasonics Vantage 256 system with a GE 9L-D linear array, using the sequence script [`SetUpGE9LD_SWE.m`](SetUpGE9LD_SWE.m). The script is adapted from a Verasonics example and keeps its license notice (Verasonics Permissive License). It needs the Verasonics Vantage software, which is not included. The settings below are those of the script; use them to set up an equivalent sequence on another system.

## Push (ARFI)

| Setting | Value |
|---|---|
| Frequency | 5.2083 MHz (transducer centre frequency) |
| Duration | 1000 cycles (about 192 µs) |
| Transmit voltage | 35 V |
| Aperture | full aperture (192 elements) |
| Focus | single focal depth on the array axis: 55 wavelengths (about 16.3 mm) in the script (`FocalPointDepth`); the paper used about 16–19 mm (F# 0.36–0.43) |
| Steering | none |

## Tracking

| Setting | Value |
|---|---|
| Transmit | full-aperture plane waves, no steering |
| Transmit voltage | 25 V |
| Frame rate (PRF) | 10 kHz (100 µs between acquisitions) |
| Frames per push | 50 (5 ms) |
| Receive sampling | 4 samples per wavelength (20.83 MHz) |
| Output | IQ data on a rectangular pixel grid, 0.5 wavelength spacing, 20–90 wavelengths deep (140 × 299 pixels) |

## Acquisition

| Setting | Value |
|---|---|
| Pushes per acquisition | 4, at the same focal depth |
| Probe orientations | parallel (0°) and perpendicular (90°) to the fibers |
| Repetitions | at least 4 per probe orientation and condition |
| Saved data | `IQData`, depth × lateral × pushes × time, one `Results/TrialN.mat` per acquisition |

The processing settings that depend on the acquisition (pixel grid, start depth, push focus, element pitch, sampling) are in `config/default_config.m`. They must match the script: `cfg.startDepth` = `P.startDepth`, `cfg.pdeltaX`/`cfg.pdeltaZ` = `PData(2).PDelta`, and `cfg.focus` = `FocalPointDepth` (or give the focus per trial in the trial list).

The script also has a line-push mode (steered line excitations). It was not used in the paper.
