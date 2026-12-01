---
name: rl-plan
description: Plan a reinforcement learning or robotics change before implementing it - mjlab environments/tasks, rewards, observations, actions, terminations, events/domain randomization, commands, training configs, policies, sim-to-real, robot control. Use when the user starts a message with "rl:", asks for an RL/robotics plan, or before any non-trivial change to RL env, task, reward or robot code.
---

# RL plan

Plan in the main session, so the user can answer questions and steer as you go. Do not edit code or start training until the user accepts the plan by reply.

## 1. Make sure the request is clear
You need to know the outcome (behavior, metric or code change), what is in and out of scope, and how success is checked (rollout, metric, training curve). Read the code first if it can answer a question. Ask the rest in one AskUserQuestion call (at most 4 questions, each one that changes the plan). If later research raises new ambiguity, ask again before finishing the plan.

Plan only what was asked. Reward terms, weights, observations, actions, terminations, randomization ranges and hyperparameters are the user's design decisions: offer 2-3 options with tradeoffs instead of choosing.

## 2. Verify the stack, not memory
- Load project skills relevant to the task (mjlab, robot, the repo's name) with the Skill tool, and read AGENTS.md/README.
- Find the environment: `uv.lock` means `uv run python ...`; otherwise follow README/AGENTS.md. If unclear, ask.
- Locate installed mjlab: `<env python> -c "import mjlab, os; print(os.path.dirname(mjlab.__file__))"`. Check every class, function, config field and CLI flag you plan to use against that source and cite file:line.
- Vendored or patched libraries in the repo (a copied `rsl_rl/`, a `mjlab_patch/` dir) define the API instead of upstream; note whether the patch is applied.
- Identify mjlab version, task/env config structure (scene, observations, actions, rewards, terminations, events, commands, curriculum), robot asset (MJCF), RL library config, train/play entry points.
- Follow the structure of 2-3 existing tasks or terms similar to the request.
- For wide searches across the repo and the mjlab source, use Explore agents in parallel.

## 3. Apply the RL checklist
Read `~/.claude/rules/rl/rl.md` and apply each item to the planned change. For every new or changed reward term, also state how a policy could exploit it (reward hacking) and what would show it in training (a term dominating, unnatural gait, termination rate dropping to zero).

## 4. Write the plan
Max ~60 lines, bullets, exact files, classes, config fields and commands, no code beyond one-line snippets. Omit empty sections.

- **Goal**: the request in one paragraph, with acceptance criteria.
- **Stack found**: mjlab version, task, robot, RL library, entry points, with file:line.
- **Plan**: ordered steps naming exact files, config classes and terms.
- **Design decisions for the user**: each open choice with 2-3 options and tradeoffs.
- **Checklist hits**: checklist items that apply and how the plan handles them, including the reward-hacking review.
- **Verification**, cheapest first: config loads, a zero/random-action rollout (e.g. `play <task> --agent zero` / `--agent random`; verify the flags in the installed mjlab and use the env's runner) with obs/action/reward ranges printed, then a short training run with the expected metric and roughly how long it takes. Exact commands.
- **Subrepos touched**: planned edits inside vendored/patched dirs or subrepos, with path and why; each needs user confirmation.
- **Assumptions**: should be empty or trivial.
- **Risks**: silent-training bugs, sim-to-real gaps, breaking changes to other tasks.

## Safety
Training runs longer than ~5 minutes, GPU cluster or remote jobs, and anything that moves real hardware need explicit user confirmation. Say so in the plan; do not start them.
