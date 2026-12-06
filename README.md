# muscleMechSWE

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
![MATLAB](https://img.shields.io/badge/MATLAB-R2024a-orange.svg)

MATLAB code for **"Characterization of Incremental Mechanical Properties of Passive Skeletal Muscle In Vivo Using Ultrasound Shear Wave Elastography"** (Ebrahimkhani et al., *IEEE Transactions on Medical Imaging*, under review).

## Introduction

This pipeline estimates three elastic constants of skeletal muscle, modeled as a transversely isotropic material, from ultrasound shear wave elastography (SWE), named `GT`, `phi` and `zeta` in the code:

- $G_T$: shear modulus across the fibers
- $\Phi = G_L/G_T - 1$: shear anisotropy
- $\zeta = E_L/E_T - 1$: normal anisotropy

A **compact, point-like acoustic radiation force impulse (ARFI)** push along *z* makes both the **shear vertical (SV)** and the **shear horizontal (SH)** waves observable. The ultrasound probe measures the particle velocity along *z* (the beam axis), so which wave it detects depends on the shear wave polarization: SV motion lies in the plane containing the fibers and the propagation direction, and SH motion is perpendicular to that plane.

<p align="center">
  <img src="docs/media/fig_sv_sh_polarization.png" width="50%" alt="SV and SH particle motion">
  <br><small><small><em>Shear wave polarization for a wave travelling in the group direction <b>N</b> (green arrow) at ray angle 𝜓, shown with the probe rotation 𝜃 and the ROI angle 𝜑. The fibers lie along x<sub>3</sub>, and x<sub>1</sub>x<sub>2</sub> is the isotropic plane. SV motion (blue arrow) lies in the plane of the fibers and the propagation direction (blue plane); SH motion (red arrow) is perpendicular to it. The phase direction <b>n</b> and phase angle 𝛼 are drawn for reference only. Adapted from Fig. 1c of the paper.</em></small></small>
</p>

With the fibers along *x* ($\theta = 0$), the *z* motion is therefore SV for waves travelling in the X–Z plane and SH for waves travelling in the X–Y plane.

<p align="center">
  <img src="docs/media/video0_sh_sv_wavefronts_3d.gif" width="75%" alt="SV and SH wavefronts after a point-like push">
  <br><small><small><em>Shear wavefronts after a point-like push along z at the focus (orange dot and arrow), with the fibers along x and z pointing into the tissue. The probe measures the z velocity, which is SV motion for waves travelling in the X–Z plane and SH motion for waves travelling in the X–Y plane.</em></small></small>
</p>

The shape of the SV wavefront depends on the ratio of the normal to the shear anisotropy ($\zeta/\Phi$). Fitting the measured SH and SV group speeds to an analytical model therefore gives all three constants from two probe orientations.

<p align="center">
  <img src="docs/media/fig3_sh_sv_wavefronts.png" width="85%" alt="FE vs analytical SH and SV wavefronts">
  <br><small><small><em>Analytical and FE-simulated wavefronts. (a) SH wave in the coronal plane (red plane, parallel to the transducer face) for all probe rotations 𝜃. (b) SV wave in the plane perpendicular to it at 𝜃 = 0 (blue plane), for five ratios ζ/Φ: the SV wavefront shape changes with ζ/Φ. In each panel, FE particle-velocity contours about 2.5 ms after the push (left) and FE group speeds (SH: red, SV: blue dots) along the propagation angles (green dashed lines) against the analytical curves (dashed), with the relative SV wave strength (blue shading). Dashed open circles mark what the probe measures: for SH, the two probe orientations; for SV, ray angles from −35° to +35°. Fig. 3 of the paper.</em></small></small>
</p>

---

## Methods

<p align="center">
  <img src="docs/media/fig2_pipeline.png" width="100%" alt="Estimation pipeline">
  <br><small><small><em>Left: estimation workflow (Fig. 2 of the paper). Data are acquired with the probe perpendicular and parallel to the fibers; the SH speeds give G<sub>T</sub> and Φ, and the SV speeds then give ζ. Top: the probe over the muscle, with the fibers along x<sub>3</sub>, the probe rotated by 𝜃 and the push and focal point in orange (Fig. 1a), and the ROIs rotated by the ray angle 𝜑 in the imaging plane (xz), whose pixel velocities are averaged into velocity–time maps (Fig. 1b). Bottom: analytical SH and SV wavefronts with the push, the fiber direction, the ray angles (−35° to 35°) and the sampled group speeds (illustrative values G<sub>T</sub> = 2 kPa, Φ = 4, ζ = 8).</em></small></small>
</p>

1. **Two probe orientations.** The probe is placed perpendicular and then parallel to the fibers. In both, the horizontal wave at the focus depth is an SH wave in the coronal plane: its speed across the fibers gives $G_T$, and its speed along the fibers gives $\Phi$. With the probe parallel to the fibers, the SV wave is also visible in the imaging plane.
2. **Angle sweep.** From one push, the ROI is rotated about the focus in 5° steps over ray angles $\varphi$ from −35° to +35°. The group speed along each ray is the slope of its velocity–time map (time of flight).
3. **Model fit.** $G_T$ and $\Phi$ are fixed from the SH speeds, and $\zeta$ is fitted so that the analytical SV wavefront matches the measured SV speeds (Eqs. 6–9 of the paper). $E_L$, $E_T$ and $G_L$ follow from $G_T$, $\Phi$ and $\zeta$.

---

## Example results

<p align="center">
  <img src="docs/media/fig5_invivo_example_setup.png" width="100%" alt="Example in vivo measurements across elbow angles">
  <br><small><small><em>Measurements from one participant at elbow angles from 90° to 180°. (a) Measured SH (red) and SV (blue) group speeds (dots) with the fitted analytical profiles (dashed); for SH, the ellipse through the four major- and minor-axis points. (b) Pooled estimates of E<sub>T</sub>, E<sub>L</sub>, G<sub>T</sub>, G<sub>L</sub>, ζ and Φ, with the RMSE of the SH and SV fits. (c) B-mode image with the probe parallel to the fibers (×: focal point). (d) SV wave propagation at one time after the push. (e) Properties vs. elbow angle; error bars are leave-one-repetition-out jackknife standard errors. Adapted from Fig. 5 of the paper.</em></small></small>
</p>

---

## Repository structure

| <small><small>Part</small></small> | <small><small>Folder</small></small> | <small><small>What it does</small></small> |
|---|---|---|
| <small><small>Acquisition</small></small> | <small><small>`acquisition/`</small></small> | <small><small>Verasonics sequence: point-like push and plane-wave tracking</small></small> |
| <small><small>Experimental processing</small></small> | <small><small>`processing/`, `inversion/`</small></small> | <small><small>your own acquisitions → $G_T$, $\Phi$, $\zeta$</small></small> |
| <small><small>FE simulation and processing</small></small> | <small><small>`simulation/`, `inversion/`</small></small> | <small><small>LS-DYNA model → wave speeds → comparison with the analytical model and recovery of $G_T$, $\Phi$, $\zeta$</small></small> |
| <small><small>FE example</small></small> | <small><small>`examples/`</small></small> | <small><small>runs the FE processing on the included data, without LS-DYNA</small></small> |

<details>
<summary><b>Folder tree</b></summary>

```
muscleMechSWE/
├─ setup.m              adds the folders to the MATLAB path
├─ config/              default_config.m (processing settings), deriveConfig.m,
│                       fe_config.m (FE paths and solver settings),
│                       local_paths_template.m (copy to local_paths.m, git-ignored)
├─ processing/          run_processing.m (main script), loadTrials, Loupas/Kasai,
│  │                    velocity-time maps, group speeds, repetitions
│  ├─ gui/              optional manual time-of-flight picker
│  └─ converters/       template to convert data from other systems into trial files
├─ inversion/           SH/SV model (Eqs. 6–9) and fits for GT, Φ, ζ (Eq. 11)
├─ simulation/          run_fe_simulation.m (main FE script)
│  ├─ fieldii/          Field II push intensity at the FE nodes
│  ├─ lsdyna/           LS-DYNA decks (model deck zipped), load writers and generators
│  └─ analysis/         nodout reader, velocity maps, time of flight, model curves
├─ acquisition/         Verasonics sequence script and its settings
├─ examples/            run_fe_example.m: FE post-processing and parameter recovery on the FE example data
│  └─ example_data/     the FE example data (see examples/example_data/README.md)
├─ docs/media/          figures and animations used in this README
└─ tests/               test_inversion.m
```

</details>

---

## Requirements

### Processing and inversion

- MATLAB (tested on R2024a)
- Statistics and Machine Learning Toolbox (robust line fits)
- Signal Processing Toolbox (temporal filtering)
- Image Processing Toolbox (median filter, picker GUI)

### Simulations only

- [Field II](https://field-ii.dk) (not included; download it and set its folder in `config/local_paths.m`)
- LS-DYNA (commercial; the paper used Ansys 2024 R1, single precision, on Windows)

### Acquisition only

- Verasonics Vantage system and software (not included). The sequence script is `acquisition/SetUpGE9LD_SWE.m`; its settings are listed in `acquisition/sequence_parameters.md`.

---

## Quick start

```bash
git clone https://github.com/mebiodev/muscleMechSWE.git
```

In MATLAB:

```matlab
cd muscleMechSWE
setup            % adds the repository folders to the MATLAB path
test_inversion   % checks the inversion on speeds generated with the model
run_fe_example   % FE route: speeds from the FE velocities, model comparison, recovery
```

The example data were generated from finite element (FE) simulations with known properties ($G_T$ = 2000 Pa, $\Phi = \zeta = 8$; Field II push at 15 mm). See `examples/example_data/README.md`. `run_fe_example` (in `examples/`) runs the same post-processing as `simulation/run_fe_simulation.m` on compact copies of the FE output, so LS-DYNA is not needed. It prints the recovered and true properties and plots the SV wavefront (polar) with the model at the true and recovered properties.

---

## Experimental processing: your own data

No experimental sample data are provided. These steps take you from the files saved by the acquisition script to $G_T$, $\Phi$ and $\zeta$.

### Workflow

1. **Acquire.** Run `acquisition/SetUpGE9LD_SWE.m` on the Vantage system. Each acquisition is saved as a **trial file**, `Results/TrialN.mat`, with `IQData` (depth × lateral × 4 pushes × 50 frames; see *Trial file format* below). For each condition (e.g. joint angle and activation level), record several trials with the probe parallel (0°) and perpendicular (90°) to the fibers, and note each trial's condition and probe angle.
2. **Make the trial list.** Write the **trial list**: a CSV with one row per trial file, giving its probe angle and condition (see *Trial list format* below).
3. **Set your paths.** Copy `config/local_paths_template.m` to `config/local_paths.m` (git-ignored) and set the data folder (the `Results` folder), the trial list and the output folder. Set the push focus there if it is not 55 wavelengths, or give it per trial in the trial list.
4. **Check the acquisition settings.** The pixel grid (`pdeltaX`, `pdeltaZ`), start depth (`startDepth`), push focus (`focus`) and frame rate (`prf`) in `config/default_config.m` must match the sequence. The defaults match `SetUpGE9LD_SWE.m`.
5. **Run.** Run `setup`, then `processing/run_processing.m` section by section:
   - load the trials and compute the particle velocity (Loupas estimator, 1 kHz low-pass);
   - build the velocity–time maps along ray angles −35° to 35° through the focus (for probe-90 trials only the 0° map is used);
   - detect the arrival times on each map automatically and take the group speed from their slope (time of flight);
     - optionally review and edit the picks in the GUI (`editProbe`, `editCondition`);
   - estimate $G_T$ from the probe-90 SH speeds (pooled per condition) and $\Phi$ from the probe-0 SH speeds along the fibers, then $\zeta$ from the probe-0 SV speeds, per condition.
     - optionally hold $G_T$ fixed per condition (`preGTmap`).

All processing settings (filters, ray angles, ROI size, fit procedure and search ranges) are in `config/default_config.m`, with comments.

### Input

**Trial list.** One CSV row per acquisition.

<details>
<summary><b>Trial list format</b></summary>

```
file,probe_deg,condition,activation,focus_z_mm
Trial1.mat,0,90,0,16.3
Trial2.mat,90,90,0,16.3
```

| <small><small>Column</small></small> | <small><small>Meaning</small></small> |
|---|---|
| <small><small>`file`</small></small> | <small><small>trial file, relative to the data folder (or absolute)</small></small> |
| <small><small>`probe_deg`</small></small> | <small><small>0 = probe parallel to the fibers, 90 = perpendicular</small></small> |
| <small><small>`condition`</small></small> | <small><small>condition label, e.g. joint angle</small></small> |
| <small><small>`activation`</small></small> | <small><small>optional activation label (default 0)</small></small> |
| <small><small>`focus_z_mm`</small></small> | <small><small>optional push focal depth, mm (default `cfg.focus`)</small></small> |

</details>

**Trial file.** One `.mat` file per acquisition.

<details>
<summary><b>Trial file format</b></summary>

| <small><small>Variable</small></small> | <small><small>Size / unit</small></small> | <small><small>Description</small></small> |
|---|---|---|
| <small><small>`IQ` (or `IQData`) *or* `vel`</small></small> | <small><small>depth × lateral × pushes × time</small></small> | <small><small>complex IQ, or axial particle velocity in m/s with the push direction positive</small></small> |
| <small><small>`x_mm`, `z_mm`</small></small> | <small><small>vectors (mm)</small></small> | <small><small>lateral and axial pixel centres; optional (otherwise the Verasonics grid in the config is used)</small></small> |
| <small><small>`prf_Hz`, `f0_Hz`, `c_m_s`</small></small> | <small><small>scalars</small></small> | <small><small>optional; checked against the config</small></small> |

</details>

The push focus must be at the lateral centre (x = 0). For other ultrasound systems, convert each acquisition to this format with `processing/converters/convert_template.m`.

### Output

In the output folder:

| <small><small>File</small></small> | <small><small>Content</small></small> |
|---|---|
| <small><small>`group_speeds.csv`</small></small> | <small><small>group speed (`swv`, m/s) of every trial, ray angle and side, with the fit R², the number of points and a quality flag</small></small> |
| <small><small>`material_properties.csv`</small></small> | <small><small>one row per condition (`activation`, `stretch` = condition label): $G_T$, $\Phi$ (`phi`), $\zeta$ (`zeta`) and the moduli $G_L$, $E_T$, $E_L$, $\nu_{TT}$ (`_mean`), their jackknife standard errors (`_std`) and the number of repetitions (`_n`)</small></small> |

### Group speeds only

If you already have SH and SV group speeds, call the inversion directly:

```matlab
[GT, phi] = fitGTphi(sh0, sh90, rho, []);                    % SH along / across the fibers (m/s)
zeta      = fitZeta(GT, phi, rayDeg, sv, rho, [1 20]);       % sv{k}: SV speeds at ray angle rayDeg(k)
```

---

## Finite element simulations

`simulation/run_fe_simulation.m` simulates the push and the shear wave propagation in LS-DYNA, then extracts the group speeds and recovers the properties with the same time-of-flight method and inversion as the experiments. To run only the post-processing on the included example data, without LS-DYNA, use `run_fe_example` (see [Quick start](#quick-start)).

### Workflow

1. **Set up.** Set `L.fe.BaseDir`, `L.fe.FieldIIDir` and the LS-DYNA paths in `config/local_paths.m`. The LS-DYNA deck consists of the model deck `3D-DR.k` (unzip `simulation/lsdyna/3D-DR.k.zip`), `3D-ARFI.k`, and the load files `PointLoads.dyn`, `CurveDefinition.dyn` and `CurveChange.dyn`, which are created once from the mesh by the scripts in `simulation/lsdyna/generators/` (run `PointLoadsFileGenerator.m` first; it reads the mesh for the other two). To keep the model small, the mesh covers depths from 0 to 30 mm only, which suits the 15 mm focus used in the paper; for a deeper focus, shift the mesh in *z* so that the block is centred on the focal depth (e.g. 60–90 mm for a 75 mm focus). Choose the push with `cfg.LoadAlgorithm` in `config/fe_config.m` (`'FieldII'` or `'GaussianFunction'`).
2. **Simulate.** Run `simulation/run_fe_simulation.m` section by section. It writes the material properties into the deck, runs the dynamic relaxation step, applies the push and runs the explicit step (see *Push and model details* below).
3. **Extract the speeds.** The axial velocity in the imaging plane is read from `nodout` and mapped along ray angles −35° to 35° with the same ROI as the experiments (201 × 17 pixels at 0.5 $\lambda$). The group speeds are found by time of flight (`simulation/analysis/`: `buildVelocityMap.m`, `feDetectToF.m`, `feFitSWV.m`).
4. **Compare with the model.** The simulated SV speeds are plotted against the analytical group velocity, with the NRMSE.
5. **Recover the properties.** The speeds go through the same inversion as the experiments ($G_T$ and $\Phi$ from SH, then $\zeta$ from SV). Run the script once with fiber angle 90°: it prints the SH speeds across the fibers. Copy them into `sh90` and run it with fiber angle 0°. With `sh90` empty, $G_T$ is held at its true value.

<details>
<summary><b>Push and model details</b></summary>

- Push: `CalculateARFIFieldII3D.m` (GE 9L-D, `field_params.json`: 5.3 MHz, $\alpha$ = 0.5 dB/cm/MHz), converted to axial point loads by `makeLoads3D.m` ($F = 2\alpha I/c$, scaled by element volume, following Palmeri et al. 2017), or the Gaussian push of Eq. 10 (`makeLoadsGaussian3D.m`).
- Model: 60 × 30 × 20 mm, 0.25 mm elements, non-reflecting boundaries, 5 ms with output every 25 µs (40 kHz). `simulation/lsdyna/3D-ARFI.k` is the main deck. `3D-DR.k.zip` is the full model deck with the mesh for a 15 mm focus (110 MB unzipped). `3D-DR_cards.k` lists the control, material and output cards of the model deck without the mesh.
- The load files (`PointLoads.dyn`, `CurveDefinition.dyn`, `CurveChange.dyn`, about 350 MB together) are not included; the scripts in `simulation/lsdyna/generators/` write them from the mesh.

</details>

### Input

Entered in a dialog at the start of the script:

| <small><small>Input</small></small> | <small><small>Meaning</small></small> |
|---|---|
| <small><small>$E_L$, $E_T$, $G_L$, $G_T$</small></small> | <small><small>Young's and shear moduli along and across the fibers (Pa). The defaults give $G_T$ = 2000 Pa, $\Phi = \zeta = 8$.</small></small> |
| <small><small>$\nu_{LT}$, $\nu_{TT}$</small></small> | <small><small>Poisson's ratios</small></small> |
| <small><small>Fiber angle</small></small> | <small><small>0° (fibers in the imaging plane) or 90° (fibers across it)</small></small> |
| <small><small>Focal depth</small></small> | <small><small>mm; selects the deck folder `<depth>mm`</small></small> |
| <small><small>Steering angle, uniaxial stress</small></small> | <small><small>0 in the paper</small></small> |

### Output

In `<BaseDir>/SimulationDirectory/`:

| <small><small>File</small></small> | <small><small>Content</small></small> |
|---|---|
| <small><small>`nodout`</small></small> | <small><small>nodal motion from LS-DYNA</small></small> |
| <small><small>`fe_results_fiber<angle>_focus<depth>mm_phi<Φ>_zeta<ζ>.mat`</small></small> | <small><small>`SWV`: group speed at each ray angle and side, with the fit R²; `Comparison`: simulated vs. analytical speeds, RMSE and NRMSE; `Recovery`: true and recovered $G_T$, $\Phi$ and $\zeta$ with the error (%)</small></small> |

The script also plots the speeds against the ray angle and the simulated and analytical SV wavefronts (polar plot).

---

## Scope and limitations

### Requirements

The analytical inversion needs:

- a compact, point-like push (F# ≈ 0.35–0.45 in the paper);
- plane-wave tracking at about 10 kHz;
- at least two pushes per acquisition;
- acquisitions with the probe parallel and perpendicular to the fibers, with the fibers in the imaging plane.

The acquisition settings used in the paper are in `acquisition/sequence_parameters.md`.

### Limitations

- The analytical inversion assumes a point-like source. Taller pushes flatten the SV wavefront, so $\zeta$ is increasingly overestimated with focal depth. The method is therefore limited to **shallow focal depths and superficial muscles**.
- SV speeds are used within **±35°**. Beyond that, SV waves become weak and unreliable.
- Recovered $\Phi$ and $\zeta$ change by less than about 10% for in-plane fiber tilts up to 30°.
- The model is linear elastic. Viscosity and prestress are not included (`sigma = 0` in `analyticalGroupVelocity.m` reproduces the paper).

---

## Data availability

Participant data are not shared. Simulated FE example data are provided in `examples/example_data/`.

---

## Citation

If you use this code, please cite the paper:

```bibtex
@article{ebrahimkhani2026muscle,
  author  = {Ebrahimkhani, Mahdi and Haswell, Timothy M. and Ludvig, Daniel and
             Shull, Kenneth R. and Royston, Thomas J. and Perreault, Eric J.},
  title   = {Characterization of Incremental Mechanical Properties of Passive
             Skeletal Muscle In Vivo Using Ultrasound Shear Wave Elastography},
  journal = {IEEE Transactions on Medical Imaging},
  year    = {2026},
  note    = {Under review}
}
```

---

## Acknowledgments

This work was supported by the NIH under grant 5R01AR071162-09.

- Field II: J. A. Jensen (1996) and J. A. Jensen and N. B. Svendsen (1992).
- The FE loading follows Palmeri et al., *IEEE Trans. Ultrason. Ferroelectr. Freq. Control*, 2017. `getElemNodes.m` is based on a Python script by M. Palmeri from the [Acoustic Radiation Force FEM Tools](https://github.com/mlp6/fem).
- Particle velocity estimation: T. Loupas, J. T. Powers and R. W. Gill (1995).

Figures and animations in this README are from the accompanying paper.

---

## License

This code is released under the MIT License. See [LICENSE](LICENSE). The exception is `acquisition/SetUpGE9LD_SWE.m`, which is adapted from a Verasonics example and is distributed under the Verasonics Permissive License (notice in the file header).

Questions and bug reports: please [open an issue](https://github.com/mebiodev/muscleMechSWE/issues).
