# Lab 02 — Gradient and Lyapunov-Based Adaptive Estimation

## Objective

Design and simulation of online parameter estimation algorithms for dynamical systems using gradient-based adaptation and Lyapunov-based estimation methods.

The laboratory investigates parameter convergence, state estimation and the sensitivity of adaptive algorithms to external disturbances and measurement noise.

## System 1 — Aerial Vehicle Rotational Dynamics

The first system represents the rotational dynamics of an aerial vehicle.

A gradient-based adaptation law is used to estimate the unknown damping coefficient and control effectiveness parameter, while a state estimator reconstructs the angular response.

The estimation algorithm is evaluated under nominal conditions and in the presence of an external sinusoidal disturbance.

## System 2 — Nonlinear Pendulum

The second system represents the nonlinear dynamics of a pendulum.

A Lyapunov-based adaptive estimation algorithm is developed to estimate the unknown damping coefficient and pendulum length.

The laboratory investigates the convergence of the estimated parameters and the effect of measurement noise on estimation accuracy.

## Methodology

- Mathematical modeling of linear and nonlinear dynamical systems.
- Construction of regression vectors and estimation error equations.
- Design of gradient-based parameter update laws.
- Lyapunov-based adaptive estimator design.
- Numerical integration of the system and estimator dynamics.
- Analysis of state and parameter estimation errors.
- Evaluation of disturbance and noise sensitivity.

## Source Code

| File | Description |
|---|---|
| [gradient_estimation.m](src/gradient_estimation.m) | Gradient-based parameter and state estimation for rotational dynamics |
| [lyapunov_estimation.m](src/lyapunov_estimation.m) | Lyapunov-based adaptive estimation for the nonlinear pendulum |
| [noise_analysis.m](src/noise_analysis.m) | Analysis of pendulum parameter estimation errors under different noise amplitudes |
| [system_a.m](src/system_a.m) | Rotational system and estimator dynamics without external disturbance |
| [system_b.m](src/system_b.m) | Rotational system and estimator dynamics with external disturbance |

## Technical Concepts

- Online system identification
- Gradient-based adaptation
- Nonlinear system modeling
- Lyapunov stability theory
- Adaptive state estimation
- Parameter convergence
- Disturbance sensitivity
- Measurement noise sensitivity
- Numerical integration using ode45

## Simulation Results

The simulations evaluate the evolution of the estimated states and unknown parameters over time.

The results illustrate the influence of external disturbances, adaptation gains and measurement noise on estimation performance.

The pendulum noise sensitivity experiment uses sinusoidal measurement perturbations of different amplitudes and evaluates the mean absolute parameter estimation errors over the final portion of the simulation.

## Running the Scripts

Open MATLAB and navigate to the `src` directory.

Run the main scripts individually.

The gradient estimation script contains both nominal and disturbed system configurations. The disturbed configuration is active in the archived implementation, while the nominal configuration is retained as a commented alternative.

Keep `system_a.m` and `system_b.m` in the same directory.

## Documentation

The mathematical derivations, adaptive estimation laws, simulation results and analysis are available in the [technical report](report.pdf).

The report is written in Greek.
