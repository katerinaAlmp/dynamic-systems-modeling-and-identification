# Lab 01 — Least-Squares Parameter Estimation

## Objective

Modeling and simulation of a mass–spring–damper system and estimation of its unknown physical parameters using the Least-Squares (LS) method.

The laboratory investigates the accuracy of parameter estimation under different sampling conditions and in the presence of measurement noise.

## Methodology

- Mathematical modeling of a second-order dynamical system.
- Derivation of the state-space representation and transfer function.
- Numerical simulation using MATLAB ODE solvers.
- Linear parameterization of the system dynamics.
- Estimation of the mass, damping coefficient and spring stiffness.
- Reconstruction of the system response using estimated parameters.
- Evaluation of estimation accuracy for different sampling periods.
- Investigation of sensitivity to additive Gaussian measurement noise.

## Source Code

| File | Description |
|---|---|
| [system_simulation.m](src/system_simulation.m) | Numerical simulation of the nominal dynamical system |
| [ls_estimation.m](src/ls_estimation.m) | Least-squares parameter estimation and response reconstruction |
| [sampling_analysis.m](src/sampling_analysis.m) | Analysis of the effect of sampling on estimation accuracy |
| [noise_analysis.m](src/noise_analysis.m) | Parameter estimation under noisy measurement conditions |
| [ode_sol.m](src/ode_sol.m) | Auxiliary function describing the system dynamics |

## Technical Concepts

- Second-order dynamical systems
- State-space modeling
- Transfer functions
- Numerical integration
- Linear regression
- Least-squares estimation
- Sampling and discretization
- Measurement noise sensitivity

## Simulation Results

The estimated parameters are evaluated by comparing the nominal and reconstructed system responses.

The laboratory examines the relationship between sampling period, parameter estimation accuracy and measurement noise.

The noise experiments use randomly generated Gaussian noise. Consequently, numerical results may vary between executions.

## Running the Scripts

Open MATLAB and navigate to the `src` directory.

Run the main scripts individually. Keep the auxiliary function `ode_sol.m` in the same directory.

MATLAB with Control System Toolbox is required.

## Documentation

The mathematical formulation, estimation methodology, simulation plots and analysis are available in the [technical report](report.pdf).

The report is written in Greek.
