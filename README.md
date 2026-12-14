# TA 2022

Portable inference for the final 300,000-step TD3 actor, with a simulated
Franka Panda demo. The [mohanna folder](mohanna) contains the numeric
policy, inference function, and export script.

Open the repository root in MATLAB and run:

```matlab
addpath('mohanna')
runTD3Demo2022(1)
```

The demo supports case numbers 1 through 10 and requires Robotics System
Toolbox and Reinforcement Learning Toolbox. The numeric policy and
`td3Action2022` function can run in base MATLAB.

This package targets R2022a and R2022b. The actor and demo were verified
in R2026b. Neither R2022 release was available for direct testing.

The export script is included for reference and needs the original agent
file from the full project. The supplied numeric actor is already exported.
See the [original project](https://github.com/yousefgharib335/selected-project).
