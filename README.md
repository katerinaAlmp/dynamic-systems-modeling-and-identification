# Dynamic Systems Modeling and System Identification

A MATLAB-based engineering project exploring dynamic system modeling, least-squares parameter estimation, adaptive estimation, robust nonlinear system identification and model structure selection.

## Project Overview

This repository presents a series of three academic projects focused on the mathematical modeling and identification of dynamical systems.

The project progresses from classical batch least-squares estimation to online adaptive estimation, Lyapunov-based methods, robust parameter identification and quantitative nonlinear model evaluation.

The implementations investigate both linear and nonlinear dynamical systems, with particular emphasis on estimation accuracy, parameter convergence, measurement noise, external disturbances and model generalization.

## Development Environment

- **Programming language:** MATLAB
- **External toolbox:** MATLAB Control System Toolbox
- **Numerical integration:** ode45
- **Parameter estimation:** Least Squares, Gradient Method and Recursive Least Squares
- **Stability analysis:** Lyapunov methods
- **Robust estimation:** Parameter projection and sigma-modification
- **Model evaluation:** Cross-validation and independent generalization testing

## Laboratory Projects

| Project | Title | Main Focus |
|---|---|---|
| [Lab 01](lab1-least-squares-estimation/) | Least-Squares Parameter Estimation | Mass–spring–damper modeling, batch parameter identification, sampling and measurement noise |
| [Lab 02](lab2-adaptive-estimation/) | Gradient and Lyapunov-Based Adaptive Estimation | Online parameter estimation, rotational dynamics, nonlinear pendulum modeling and disturbance sensitivity |
| [Final Project](final-project-robust-identification/) | Robust Adaptive Estimation and Nonlinear Model Selection | Projection methods, robust adaptation, RLS, cross-validation and model generalization |

Each project directory contains MATLAB source code, technical documentation and a detailed report.

## Key Technical Concepts

### Dynamic System Modeling

- Linear and nonlinear dynamical systems
- State-space representations
- Transfer functions
- Linear parameterization
- Numerical simulation
- Mass–spring–damper dynamics
- Aerial vehicle rotational dynamics
- Nonlinear pendulum dynamics

### System Identification and Adaptive Estimation

- Batch Least-Squares estimation
- Online parameter estimation
- Gradient-based adaptation
- Regression vector construction
- Filtered regression
- Recursive Least Squares (RLS)
- State and parameter estimation errors
- Parameter convergence

### Stability and Robustness

- Lyapunov stability theory
- Adaptive estimator design
- Parameter projection methods
- Sigma-modification
- Bounded external disturbances
- Measurement noise sensitivity
- Input excitation

### Model Selection and Validation

- Nonlinear basis function selection
- Candidate model comparison
- Leave-one-input-out cross-validation
- Model complexity analysis
- Free-run trajectory evaluation
- Integrated squared error
- Root Mean Square Error (RMSE)
- Independent generalization testing

## Performance Highlights

The final project evaluates eight candidate nonlinear model structures using cross-validation.

The selected approximation model achieves low validation error while retaining a relatively compact representation.

| Evaluation Metric | Recorded Result |
|---|---:|
| Candidate model structures | 8 |
| Basis functions in selected model | 6 |
| Mean validation error | 0.0077176 |
| Independent generalization tests | 3 |
| Test 1 RMSE | 0.0045970 |
| Test 2 RMSE | 0.0014401 |
| Test 3 RMSE | 0.0060509 |

The validation error represents the integrated squared trajectory error averaged across the cross-validation folds.

The final model is evaluated using previously unseen input signals and different initial conditions.

A model incorporating the true functional structure of the simulated system is included as a reference benchmark but is not selected as the final approximation.

All numerical results are recorded from MATLAB simulations. They do not represent physical system identification experiments.

Detailed results and model comparisons are available in the individual technical reports.

## Repository Structure

    .
    ├── lab1-least-squares-estimation/
    │   ├── src/
    │   │   ├── system_simulation.m
    │   │   ├── ls_estimation.m
    │   │   ├── sampling_analysis.m
    │   │   ├── noise_analysis.m
    │   │   └── ode_sol.m
    │   ├── report.pdf
    │   └── README.md
    │
    ├── lab2-adaptive-estimation/
    │   ├── src/
    │   │   ├── gradient_estimation.m
    │   │   ├── lyapunov_estimation.m
    │   │   ├── noise_analysis.m
    │   │   ├── system_a.m
    │   │   └── system_b.m
    │   ├── report.pdf
    │   └── README.md
    │
    ├── final-project-robust-identification/
    │   ├── src/
    │   │   ├── projection_estimation.m
    │   │   ├── robust_estimation.m
    │   │   ├── model_selection.m
    │   │   └── projection.m
    │   ├── report.pdf
    │   └── README.md
    │
    ├── .gitignore
    └── README.md

## Running the Projects

### Prerequisites

- MATLAB
- MATLAB Control System Toolbox

### Execution

1. Open MATLAB.
2. Navigate to the `src` directory of the desired project.
3. Run the corresponding main script.
4. Keep the required auxiliary functions in the same directory.

Each script generates the relevant simulation plots and, where applicable, numerical estimation and model evaluation results.

The original numerical implementations are preserved.

Some experimental configurations are selected through commented code sections or manually configurable parameters.

Random noise generation in Lab 01 may produce different numerical results across executions.

The recorded results have not been independently reproduced following repository preparation.

## Technical Documentation

| Project | Report |
|---|---|
| Least-Squares Parameter Estimation | [Lab 01 Report](lab1-least-squares-estimation/report.pdf) |
| Gradient and Lyapunov-Based Adaptive Estimation | [Lab 02 Report](lab2-adaptive-estimation/report.pdf) |
| Robust Adaptive Estimation and Nonlinear Model Selection | [Final Project Report](final-project-robust-identification/report.pdf) |

The technical reports include mathematical derivations, estimation algorithms, stability analysis, simulation results and quantitative performance evaluation, as applicable.

All reports are written in Greek.

## Academic Context

- **University:** Aristotle University of Thessaloniki (AUTH)
- **Department:** Electrical and Computer Engineering
- **Course:** Simulation and Modeling of Dynamic Systems
- **Academic year:** 2025–2026
- **Completion:** June 2026

## Author

**Katerina Almpani**

Developed as part of university coursework in Simulation and Modeling of Dynamic Systems.
