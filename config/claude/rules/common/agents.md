# Subagents

You have standing permission to spawn these subagents without asking:

- **planner**: before any non-trivial task (multi-file change, new module, refactor, unclear design). If it returns `NEEDS CLARIFICATION`, relay its questions to me verbatim, do not answer them yourself, then rerun it with my answers. Implement only after `PLAN READY`.
- **code-reviewer**: after finishing a non-trivial change, before reporting done. It starts the **tester** itself and includes its report. Fix critical/major findings and test failures, then report. List the tester's "worth keeping" tests for me. Start the tester directly only for a test-only check.
- **rl-planner**: instead of planner for RL or robotics tasks (mjlab envs/tasks, rewards, observations, policies, training, robot control, sim-to-real). Same clarification flow as planner. Never start training >5 min or touch real hardware without my confirmation.

Keywords at the start of my message trigger agents directly:
- `plan:` -> planner
- `review:` -> code-reviewer (starts tester)
- `rl:` -> rl-planner
- `full:` -> planner, then implement, then code-reviewer (starts tester)

Do not spawn agents for single-file edits, quick questions, or lookups.
