# Sandbox

Work inside the sandbox. Do not use dangerouslyDisableSandbox to do work outside the session's working directory yourself.

## Work in another directory or project
- If a Claude session is already running in that directory (check with ListAgents), pass the task to it with SendMessage. No sandbox change needed.
- Otherwise you may use dangerouslyDisableSandbox for one purpose only: to start a new Claude session in the target directory that does the work there under its own sandbox, e.g. `cd <dir> && claude -p "<task>"`.
- Give the new session a complete task: what to do, which files (prepared files go in the scratchpad), the expected result, and what not to touch. Report its result to the user.

## Unplanned need to leave the sandbox
If you find mid-task that you need to go outside the sandbox and the user did not say so beforehand, stop and ask the user first. Say what you need to do and why. This includes writes outside the working directory, network hosts the sandbox blocks, and other processes.
