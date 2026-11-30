---
name: handoff
description: Hand a task to a Claude session in another directory or project instead of leaving the sandbox. Use when work must happen outside the current working directory (e.g. ~/.dotfiles, another repo), or when the user says "handoff", "pass this on", or "start a session in <dir>".
---

# Handoff

Follows the sandbox rule (`~/.claude/rules/common/sandbox.md`): never do outside work yourself; pass it to a session in the target directory.

## 1. Cheaper options first
- If the user is present and the work is interactive, suggest `/add-dir <target-dir>`: it adds the directory to this session (sandbox included) and keeps the conversation. Use the steps below only if they prefer a separate session.
- Run ListAgents. If a session is running in the target directory, send the task with SendMessage and stop here. No sandbox change needed.

## 2. Prepare
- Put every file the other session needs in the scratchpad. Use absolute paths in the task.
- Write the task: what to do, exact files, expected result, what NOT to touch (e.g. other uncommitted changes), whether to commit (never push unless the user said so), and what to report back (diffs, commit hash, `git status --short`).
- If the task commits, write the full commit message into the task, including the attribution trailer you would use yourself (e.g. `Co-Authored-By: <your model name> <noreply@anthropic.com>`). The other session does not know your attribution rules.

## 3. Permissions
A `claude -p` session cannot ask for approval; anything not pre-allowed is refused. Grant only what the task needs:
- File edits: `--permission-mode acceptEdits`.
- Specific commands: `--allowedTools "Read,Write,Edit,Bash(git add:*),Bash(git commit:*)"` (list exactly the commands the task needs).
If the task needs more (installs, network, push, deletes), ask the user before starting.

## 4. Start
This is the only allowed use of dangerouslyDisableSandbox here, for this one command:

```bash
cd <target-dir> && claude -p --permission-mode acceptEdits --allowedTools "<list>" -- "<task>" < /dev/null
```

- `--allowedTools` takes several values, so the prompt must come after `--`, or it is read as a tool rule.
- `< /dev/null` avoids the 3 s stdin wait.
- Set a Bash timeout that fits the task (up to 600000 ms).
- Claude config dirs (`~/.claude/agents`, `rules`, `skills`, `hooks`) are sandbox-protected even in the target session: the task must use the Write/Edit tools there, not `cp`/`mv`.
- `settings.json` (and anything it links to) cannot be written by a `claude -p` session at all, even with acceptEdits. Do not hand it off: leave settings changes to the user or an interactive session.
- Symlinks inside `~/.claude` cannot be created by a sandboxed session. Give the user the exact `ln -s` commands to run with `!`.

## 5. Verify and report
- Verify the result from this session with read-only commands (e.g. `cmp`, `git -C <dir> show --stat`).
- Report to the user: what the other session did, what you verified, anything it could not do.
