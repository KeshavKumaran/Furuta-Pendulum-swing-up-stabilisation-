# Furuta pendulum

A single motor rotates a horizontal arm to swing a passive pendulum from downward rest to upright balance. The controller uses an energy-based swing-up law and a local linear quadratic regulator (LQR). Each simulation integrates the nonlinear equations through both modes.

## Demonstrations

![Nominal Furuta pendulum swinging up from downward rest and balancing upright](media/swing-up.gif)

The first five seconds of the saved nominal MATLAB run, shown at real speed.

Run `setup_project` followed by `export_demos` to render the nominal swing-up and disturbance recovery videos from saved MATLAB trajectories. In D5 the external load begins at 5 s and lasts 150 ms. [Animation geometry](docs/geometry.md)

## Mathematical model

The state is ordered as arm angle, pendulum angle, arm speed and pendulum speed. Angles are in radians. The pendulum is upright at zero and downward at pi. For joint coordinates q, the Euler-Lagrange equations have the form M(q) q_ddot + f(q,q_dot) = [u; 0].

$$
M(q)=\begin{bmatrix} A+B\sin^2\alpha & C\cos\alpha \\ C\cos\alpha & B\end{bmatrix}.
$$

| Quantity | Arm | Pendulum |
|---|---:|---:|
| Length (m) | 0.20 | 0.30 |
| Mass (kg) | 0.20 | 0.10 |
| Viscous damping (N m s/rad) | 0.002 | 0.0005 |

Gravity is 9.81 m/s² and the pendulum centre of mass is 0.15 m from its joint. Unforced frictionless tests check mechanical energy and arm angular momentum. See the [derivation](docs/model.md) and [live tests](tests/test.mlx).

## Controller

A 0.05 N m pulse for 50 ms starts the system from downward rest. During swing-up, pendulum energy error drives a desired arm acceleration. Partial feedback linearization converts that acceleration to torque. Arm velocity feedback uses gain 15. The energy gain is 500. The published validation suite uses arm position gain zero. The interactive demo retains its later gain of 50. Run `compare_ktheta` to compare arm excursions.

```mermaid
flowchart LR
    P[Startup pulse] --> S[Energy swing-up]
    S -->|Within 30 degrees and both speeds at most 1 rad/s| L[LQR balance]
    L -->|Pendulum reaches 45 degrees| S
    S --> U[Torque limit ±0.5 N m]
    L --> U
    P --> U
    U --> N[Nonlinear plant]
    D[External torque] --> N
```

LQR feeds back the wrapped pendulum error and unwrapped arm angle. The two angular thresholds provide hysteresis. Disturbance torque enters the plant after motor saturation.

## Experimental results

The saved MATLAB runs use a 15 s horizon. Nominal LQR entry occurred at 1.271 s and settling at 4.387 s. Peak unwrapped arm excursion was 129.21°. Requested torque peaked at 3.569 N m, applied torque reached 0.500 N m, and the motor spent 2.024% of the interval saturated.

| Experiment | Recovered | Observation |
|---|---:|---|
| [Initial conditions](results/matlab/initial.csv) | 10/10 | Includes downward rest, horizontal starts and initial velocities |
| [Individual parameter changes](results/matlab/uncertainty.csv) | 8/8 | Mass changes of ±20% and damping changes of ±50% |
| [External torque pulses](results/matlab/disturbance.csv) | 8/8 | Both signs of 0.8 N m for 150 ms caused fallback and re-entry |

D5 reached 179.96° from upright and settled 3.744 s after load removal. Recovery requires both final angles within 1° and both speeds within 0.01 rad/s. Settling uses the last sampled violation through the end of the run. [MATLAB figures](results/matlab/matlab_figures)

## Repository

```text
src/             dynamics, control and hybrid simulation functions
scripts/         demos and validation entry points
tests/           live conservation tests and numerical regression checks
visualization/   plots, animation and graphics styling
results/         saved MATLAB validation runs and figures
docs/            model derivation and animation geometry
```

## Reproduction

Run every command from the repository root. MATLAB R2025b and Control System Toolbox support simulation and controller design. Loading, plotting and animating saved trajectories require base MATLAB. Run `setup_project` first in each MATLAB session.

| MATLAB command | Inputs and action | Output |
|---|---|---|
| `simulate_swing_up` | Simulates nominal initial state with the demo gain of 50 | Workspace result and plot |
| `validate_nominal` | Runs nominal validation with the baseline gain of zero | MAT and CSV in generated/matlab |
| `run_validation` | Runs nominal and all three groups | generated/matlab |
| `validate_initial`, `validate_uncertainty`, `validate_disturbance` | Run individual groups | generated/matlab |
| `check_validation` | Runs live tests, model/geometry checks and audits regenerated MATLAB trajectories when available, otherwise saved runs | Assertions and console results |
| `plot_validation` | Loads saved MATLAB results | PDF and PNG in generated/figures |
| `plot_validation(fullfile('generated','matlab'))` | Loads a newly reproduced suite | generated/figures |
| `s = load(fullfile('results','matlab','Nominal.mat'));` | Loads saved states, modes, efforts and metrics | s.result |
| `animate_furuta(s.result)` | Plays loaded trajectory | Figure |
| `export_demos` | Checks geometry and exports both saved MATLAB trajectories | generated/media/Nominal.mp4 and D5.mp4 |

## Limitations

This simulation uses representative physical parameters and ideal state measurements. Motor electrical dynamics, sensor noise and sampling delays are omitted. Robustness evidence covers the tested conditions. A certified region of attraction, global stability and hardware feasibility remain open.

## References

- B. S. Cazzolato and Z. Prime, *On the Dynamics of the Furuta Pendulum* (2011). [Paper](https://doi.org/10.1155/2011/528341)
- K. J. Åström and K. Furuta, *Swinging up a Pendulum by Energy Control* (2000). [Paper](https://doi.org/10.1016/S0005-1098(99)00140-5)
