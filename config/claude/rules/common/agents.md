# Planning and review

This applies to the main session. A subagent follows its own prompt and does not start agents unless that prompt says so.

- **Plan first** for non-trivial tasks (multi-file change, new module, refactor, unclear design): use plan mode, ask me unclear points directly, and implement only after I accept the plan. For RL or robotics tasks (mjlab envs/tasks, rewards, observations, policies, training, robot control, sim-to-real), use the `rl-plan` skill instead of plan mode; I accept its plan by reply.
- **code-reviewer**: you have standing permission to start it after finishing a non-trivial change, before reporting done. It starts the **tester** itself and includes its report. Fix critical/major findings and test failures, then report. List the tester's "worth keeping" tests for me. Start the tester directly only for a test-only check.
- Never start training runs longer than ~5 minutes or move real hardware without my confirmation.

Keywords at the start of my message:
- `plan:` -> plan mode
- `rl:` -> `rl-plan` skill
- `review:` -> code-reviewer (starts tester)
- `full:` -> plan (plan mode, or `rl-plan` for RL), then implement, then code-reviewer

Do not start agents for single-file edits, quick questions, or lookups.
