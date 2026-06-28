# Contributing to rhcsa-lab-framework

Thank you for helping make this the best free RHCSA practice framework. This
guide explains how the project is structured and how to add a new lab.

## Ground rules

- All code is **Bash** and must pass `shellcheck` with the repository's
  `.shellcheckrc`.
- Every script uses strict mode: `set -Eeuo pipefail`.
- Reuse the libraries in `common/`. **Do not duplicate code.**
- Lab `README.md` files contain the **task only** — never a solution.
- Keep functions small, named meaningfully, and commented.

## Development setup

```bash
git clone https://github.com/OWNER/rhcsa-lab-framework.git
cd rhcsa-lab-framework
sudo dnf install -y ShellCheck   # or: sudo apt-get install shellcheck
shellcheck -x common/*.sh scripts/*.sh ./*.sh labs/*/*.sh
```

## The lab interface contract

Every lab lives in `labs/NN-name/` and must provide:

| File         | Responsibility                                              |
|--------------|-------------------------------------------------------------|
| `create.sh`  | Provision + randomize; persist parameters to a state file.  |
| `verify.sh`  | Grade objectives with `check`/`report_score`.               |
| `cleanup.sh` | Reverse everything `create.sh` did; remove the state file.  |
| `README.md`  | The exam task, no solution.                                 |

All four use the shared engine:

```bash
source "${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode
STATE_FILE="$(lab_state_file "${LAB_ID}")"
```

## Adding a lab the easy way

1. Add a line to `scripts/_catalog.txt`:

   ```
   53-my-lab|My Lab Title|filesystem|One-sentence task description.
   ```

   The third field is the **kind** (one of: `users`, `filesystem`, `storage`,
   `network`, `selinux`, `firewall`, `systemd`, `packages`). It selects the
   generator template.

2. Regenerate:

   ```bash
   bash scripts/generate-labs.sh
   ```

3. Verify it round-trips:

   ```bash
   sudo ./lab.sh create 53-my-lab
   sudo ./lab.sh verify 53-my-lab
   sudo ./lab.sh cleanup 53-my-lab
   ```

## Adding a brand-new lab *kind*

If your lab does not fit an existing kind, add a `body_<kind>()` function to
`scripts/generate-labs.sh` following the existing patterns, then reference it
from a catalog line. Each body writer must emit `create.sh`, `cleanup.sh`,
`verify.sh` and `README.md`.

## Randomization

Use the helpers in `common/functions.sh` (`rand_int`, `rand_choice`,
`rand_name`, `rand_username`, `rand_uid`, `rand_port`, `rand_size_mb`) and store
every chosen value with `state_set` so `verify.sh` and `cleanup.sh` can read it
back with `state_get`.

## Commit + PR checklist

- [ ] `shellcheck -x` passes on every changed script.
- [ ] `create → verify → cleanup` round-trips on a RHEL 10 VM.
- [ ] `README.md` contains the task only (no solution).
- [ ] `CHANGELOG.md` updated under *Unreleased*.

## Code of conduct

Be respectful and constructive. We welcome contributors of every experience
level — this project exists to help people learn.
