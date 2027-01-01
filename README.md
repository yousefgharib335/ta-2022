# TA 2022 · Franka Panda tracking

[Progress 4 report](Progress_4_Franka_Panda_Submission.pdf) ·
[Side-by-side recording](https://github.com/yousefgharib335/selected-project/blob/main/Franka%20RL%20Project/progress%204/Franka_comparison_case_15.mp4)

Appendix H (printed page 21) explains how to run the MATLAB R2022 demos.
Appendix G shows the full project's separate 30-case evaluation replay.

Download the entire repository and open its root in MATLAB. The
[mohanna folder](mohanna) contains the trained TD3 and DDPG policies,
custom inverse kinematics, motion planner and demo functions.

```matlab
addpath('mohanna')
runTD3Demo2022(1)
runDDPGDemo2022(1)
runIKDemo2022(1)
```

Use the same number from 1 to 10 for a shared tuning case. Each demo
shows the initial and final poses and tracking error. Run
`verifyControllers2022()` to test DDPG and planned IK without plots.

The numeric actors run in base MATLAB for inference. The robot simulations
also need Robotics System Toolbox and Reinforcement Learning Toolbox.
R2022a and R2022b are the target releases. Testing was performed on R2026b.

[Usage and verification](mohanna/README.md) · [Full training project](https://github.com/yousefgharib335/selected-project)
