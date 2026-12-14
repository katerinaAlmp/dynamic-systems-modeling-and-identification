# Final Project — Robust Adaptive Estimation and Nonlinear Model Selection

## Objective

Design and evaluation of online parameter estimation algorithms for nonlinear dynamical systems, with emphasis on projection-based adaptation, robustness against bounded disturbances and nonlinear model structure selection.

The project combines adaptive estimation, Lyapunov stability analysis, recursive least squares and model validation.

## Part 1 — Projection-Based and Robust Adaptive Estimation

The first part investigates the identification of a nonlinear dynamical system with two state variables and six unknown parameters.

### Methodology

- Linear parameterization of nonlinear system dynamics.
- Construction of state and parameter estimation error equations.
- Design of online adaptive estimation laws.
- Lyapunov-based stability analysis.
- Parameter projection using predefined parameter bounds.
- Robust adaptation using switched sigma-modification.
- Investigation of input excitation and parameter convergence.
- Evaluation of estimation accuracy under bounded disturbances.

The system and estimator dynamics are numerically integrated using MATLAB's ode45 solver.

### Robustness Analysis

The nominal estimation algorithm is extended to account for bounded additive disturbances.

Different disturbance amplitudes are investigated to evaluate their influence on state estimation and parameter estimation accuracy.

## Part 2 — Nonlinear Model Structure Selection

The second part investigates the identification of an unknown nonlinear dynamical system using different candidate model structures.

### Methodology

- Construction of nonlinear basis function dictionaries.
- Filtered regression formulation.
- Recursive Least Squares (RLS) parameter estimation.
- Comparison of eight candidate model structures.
- Leave-one-input-out cross-validation.
- Free-run simulation of identified models.
- Detection of divergent model responses.
- Evaluation of model accuracy and complexity.
- Independent generalization testing.

### Model Selection Results

| Model | Number of Basis Functions | Mean Validation Error |
|---|---:|---:|
| M1 | 2 | Divergent |
| M2 | 3 | 25.733 |
| M3 | 4 | Divergent |
| M4 | 5 | 3.2744 |
| M5 | 6 | 0.0077176 |
| M6 | 7 | 0.18996 |
| M7 | 7 | 0.0800276 |
| M8 | 5 | 0.00046415 |

The validation metric is the integrated squared trajectory error, averaged across the cross-validation folds.

Model M5 is selected as the final approximation because it provides a favorable balance between modeling accuracy and structural complexity among the candidate approximation models.

Model M8 incorporates the true functional structure of the simulated system and is therefore used as a reference benchmark rather than as the final approximation.

### Independent Generalization Tests

The selected model is retrained using the original training datasets and subsequently evaluated using three previously unseen input signals and different initial conditions.

| Test | Initial State | Integrated Squared Error | RMSE | Maximum Absolute Error |
|---|---:|---:|---:|---:|
| Test 1 | -0.6 | 0.0021133 | 0.0045970 | 0.019369 |
| Test 2 | 0.6 | 0.00020739 | 0.0014401 | 0.0049552 |
| Test 3 | 1.0 | 0.0036613 | 0.0060509 | 0.024552 |

The recorded results demonstrate close agreement between the simulated reference system and the identified model across the three independent test scenarios.

## Source Code

| File | Description |
|---|---|
| [projection_estimation.m](src/projection_estimation.m) | Online nonlinear parameter estimation using projection |
| [robust_estimation.m](src/robust_estimation.m) | Robust adaptive estimation under bounded disturbances |
| [model_selection.m](src/model_selection.m) | RLS estimation, cross-validation, model selection and generalization testing |
| [projection.m](src/projection.m) | Component-wise parameter projection function |

## Technical Concepts

- Nonlinear system identification
- Online parameter estimation
- Adaptive estimation laws
- Projection methods
- Lyapunov stability analysis
- Robust estimation
- Sigma-modification
- Recursive Least Squares
- Nonlinear basis functions
- Model structure selection
- Cross-validation
- Model complexity
- Generalization performance

## Running the Scripts

Open MATLAB and navigate to the `src` directory.

Run the main scripts individually:

- projection_estimation
- robust_estimation
- model_selection

Keep the auxiliary function `projection.m` in the same directory.

The robust estimation script allows the disturbance amplitude to be configured manually.

## Documentation

The complete mathematical formulation, stability analysis, estimation algorithms, simulation plots and quantitative model evaluation results are available in the [technical report](report.pdf).

The report is written in Greek.

All reported numerical results are based on simulated dynamical systems rather than physical experiments.
