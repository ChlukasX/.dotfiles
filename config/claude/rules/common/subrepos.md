# Subrepos
In larger projects, check for subrepos before editing: git submodules, git-subrepo dirs (contain a `.gitrepo` file, e.g. bitbots_main/src/lib/*), nested git repos, vendored third-party code under any name (signs: own setup.py/pyproject.toml, own LICENSE or licenses/ dir, e.g. AMP_mjlab/rsl_rl), and patch dirs for installed packages (e.g. AMP_mjlab/mjlab_patch). Detect with `git submodule status --recursive` and `find . -mindepth 2 \( -name .git -o -name .gitrepo \)`.
- Prefer making changes in the parent repo.
- Before editing any file inside a subrepo, say which subrepo and why, and ask for confirmation.
- Never edit a `.gitrepo` file by hand; it is maintained by the git-subrepo tool.
- Keep subrepo changes in commits separate from parent-repo changes, so `git subrepo push` upstreams them cleanly.
- After editing a subrepo, show the diff for that path (`git -C <subrepo> diff` for submodules/nested repos) and note the follow-up: submodule pointer update, or `git subrepo push <dir>` to upstream.
