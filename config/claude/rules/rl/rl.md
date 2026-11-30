---
paths:
  - "**/tasks/**/*.py"
  - "**/mdp/**/*.py"
  - "**/rewards/**/*.py"
  - "**/*env_cfg*.py"
  - "**/rl_cfg.py"
  - "**/robot/**/*.py"
  - "**/robots/**/*.py"
  - "**/robots/**/*.xml"
  - "**/xmls/**/*.xml"
  - "**/rsl_rl/**/*.py"
---
# RL / robotics checklist

These bugs train silently. Check them for every change to env, task, reward, observation, action, or robot code:

- Observation/action spaces: shapes, dtypes, bounds, normalization, clipping, term ordering.
- Units and frames: radians vs degrees, world vs body frame, quaternion convention (MuJoCo uses wxyz).
- Reward terms: scale, sign, which terms dominate, reward-hacking opportunities.
- Termination vs truncation: time limits must be truncation (time_out) for correct bootstrapping.
- Reset logic and per-env state in batched envs; tensor device consistency (CPU/GPU).
- Seeding and reproducibility.
- Timing: control frequency vs physics timestep vs decimation.
- Sim-to-real: domain randomization ranges, latency, actuator limits, joint limits, safety limits on real hardware.
- MJCF assets: joint/actuator names and ordering match what the config expects.

Never start training runs longer than ~5 minutes or move real hardware without explicit user confirmation.
