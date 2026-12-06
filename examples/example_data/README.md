# Example data

Data for `run_fe_example.m`, from finite element (FE) simulations with known properties. No participant data and no experimental sample trials are included; see "Experimental processing: your own data" in the main README for processing your own acquisitions.

## Contents

| File | Description |
|---|---|
| `fe_plane_fiber0.mat` | axial nodal velocity in the imaging plane, fibers along the plane: LS-DYNA run with G<sub>T</sub> = 2000 Pa, Φ = 8, ζ = 8, Field II push focused at 15 mm |
| `fe_plane_fiber90.mat` | the same with the fibers across the imaging plane, for G<sub>T</sub> |

Each file holds `node_id`, `y_m`, `z_m` (node positions in the x = 0 plane, 0.25 mm spacing, lateral −20 to 20 mm, depth 0 to 30 mm), `t_s` (output times, about every 25 µs for 5 ms) and `vz` (axial velocity, nodes × time, baseline removed), plus `focus_m`, `truth` and `source`. `simulation/analysis/buildVelocityMap.m` reads them directly in place of a parsed `nodout`.

## Expected result

With MATLAB R2024a: G<sub>T</sub> ≈ 2087 Pa, Φ ≈ 7.50, ζ ≈ 8.52 (truth 2000 Pa, 8, 8), NRMSE of the FE speeds against the model ≈ 0.021. Differences from the truth come from the method itself (time-of-flight picking, the finite push size).

## Your own FE runs

`simulation/run_fe_simulation.m` runs the same post-processing directly on the `nodout` of your own LS-DYNA runs.
