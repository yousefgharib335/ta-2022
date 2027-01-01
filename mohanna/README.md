# Franka Panda controllers for MATLAB R2022a and R2022b

From the parent project folder containing `setupProject.m`, `teamConfig.m`,
`src` and `mohanna`, run any of the following after adding the demo path.

```matlab
addpath('mohanna')
runTD3Demo2022(1)
runDDPGDemo2022(1)
runIKDemo2022(1)
```

Choose a tuning case from 1 to 10. All three demos use seed 6029 and show
the start and finish configurations and the measured tracking error. The
shared simulation requires Robotics System Toolbox and Reinforcement Learning
Toolbox. Keep the repository folder structure when copying to another laptop.

```matlab
[metrics, ~, trace] = runDDPGDemo2022(1,false);
[ikMetrics, ~, ikTrace] = runIKDemo2022(1,false);
results = verifyControllers2022();
```

The second argument disables plotting. The verification runs DDPG and planned
IK on all ten tuning cases, checks paired inputs and joint increments, and
reports success, violations and worst error in the final five seconds. A pass
requires 400 steps with no violation and at most 20 mm error at every one
of the last 100 steps. These tuning cases differ from the report's 30 cases.

## Trained policies

The Version 7 MAT-files contain the two frozen 300,000-step actors as numeric
weights, biases and scaling factors. They support inference in base MATLAB.
They do not include critics, optimizers or replay buffers for further training.
No export step is needed to run the demos.

```matlab
a = load(fullfile('mohanna','ddpg_policy_r2022.mat'));
u = ddpgAction2022(a.policy, a.sampleObservations(:,1));
assert(max(abs(u - a.expectedActions(:,1))) < 1e-7)
```

For TD3 use `td3_policy_r2022.mat` with `td3Action2022`. Each input column
has 24 elements in this order: arm angles (7), target position (3), target
velocity (3), target minus hand position (3), previous joint increments (7)
and remaining time fraction (1). Each output column contains seven joint
increments in radians, bounded by ±0.01. The export scripts are only for
regenerating weights inside the full training project on a MATLAB release
that can load its original agents and training history.

## Inverse kinematics

The IK demo uses `planPandaMotion2022` and `runPlannedIK2022`. It plans a
quintic approach, computes a damped least-squares step with the custom
Panda position and Jacobian functions, and checks each sampled configuration
for joint limits and self-collision. The shared simulator then executes the
plan. Inspect `ikTrace.plan.q` for the joint path of a successful trial.
`ikController2022([],model)` also provides the single-step reactive baseline.
No trained weights or built-in inverse kinematics solver are needed for IK.

## Verification

The installed release was MATLAB R2026b. The DDPG export matched the final
trained actor to within 3.3e-9 rad across 128 reference observations. R2022a
and R2022b were unavailable for native execution. The environment has separate
collision-checking paths for older releases.

In a separate checkout on R2026b, DDPG and planned IK each passed 10/10 tuning
cases with 400 steps, no joint-limit violations and no self-collisions.
The worst final-window errors across those trials were 0.215 mm for DDPG and
0.000217 mm or less for planned IK. These values describe the simulation.
