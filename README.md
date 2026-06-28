# rhcsa-lab-framework

> The free, hands-on RHCSA practice framework for **RHEL 10** — create labs,
> break them, reset, practice, verify automatically, and generate random mock
> exams. Written entirely in production-quality Bash.

[![ShellCheck](https://github.com/OWNER/rhcsa-lab-framework/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/OWNER/rhcsa-lab-framework/actions/workflows/shellcheck.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## Why this exists

Passing the RHCSA is about doing tasks under time pressure, not memorizing
answers. This framework gives you an endless supply of randomized, automatically
graded practice tasks that mirror the real exam objectives — so every run is
different and you can't simply memorize values.

## Features

- **52 labs** covering every official RHCSA objective area.
- **Identical interface** for every lab: `create.sh`, `cleanup.sh`, `verify.sh`, `README.md`.
- **Automatic verification** with clear `PASS`/`FAIL` output and a score.
- **Randomization** of usernames, UIDs, groups, directories, ports, hostnames,
  LV names, sizes, filesystem labels and mount points on every run.
- **Mock exam generator** that selects 10–20 tasks, prints a professional exam
  sheet, and starts a timer.
- **Safe storage labs** using loopback-backed devices — never touches real disks.
- **One-command reset** to return the host to a clean state.
- **ShellCheck-clean**, strict-mode (`set -Eeuo pipefail`) Bash throughout.

## Quick start

```bash
git clone https://github.com/OWNER/rhcsa-lab-framework.git
cd rhcsa-lab-framework
sudo ./install.sh            # check OS/Bash, install deps, create runtime

./lab.sh list               # browse all labs
sudo ./lab.sh create 21-lvm-create
#   ... perform the task by hand on the system ...
sudo ./lab.sh verify 21-lvm-create   # grade your work
sudo ./lab.sh cleanup 21-lvm-create  # tidy up
```

Generate a full mock exam:

```bash
sudo ./mock-exams/generate-exam.sh --create   # provisions 10–20 random labs
#   ... work through the printed exam sheet ...
sudo ./verify.sh all                          # grade everything
sudo ./reset.sh                               # clean slate
```

## Repository layout

```
rhcsa-lab-framework/
├── README.md                # this file
├── LICENSE                  # MIT
├── CONTRIBUTING.md          # how to add labs / contribute
├── CHANGELOG.md             # version history
├── install.sh               # installer / bootstrapper
├── lab.sh                   # main entry point (list/create/verify/cleanup)
├── reset.sh                 # restore the host to a clean state
├── cleanup.sh               # clean one lab or all labs
├── verify.sh                # grade one lab or all labs
├── config/
│   └── config.conf          # central configuration
├── common/                  # reusable Bash libraries (no duplicated code)
│   ├── colors.sh  logger.sh  functions.sh  filesystem.sh  users.sh
│   ├── storage.sh network.sh packages.sh  selinux.sh     firewall.sh
│   └── systemd.sh
├── scripts/
│   ├── lab-engine.sh        # shared engine sourced by everything
│   ├── generate-labs.sh     # reproducible lab generator
│   └── _catalog.txt         # lab catalog definition
├── labs/                    # 52 labs, each with the identical interface
│   └── NN-name/{create,cleanup,verify}.sh + README.md
├── mock-exams/
│   └── generate-exam.sh     # random exam generator + timer
├── solutions/               # worked solutions (study aid; not in READMEs)
├── docs/                    # installation, lab, developer, architecture, roadmap
├── assets/                  # diagrams and shared assets
└── .github/                 # CI, issue/PR templates
```

## Lab interface contract

Every lab directory exposes exactly three executable scripts plus a README:

| Script        | Purpose                                                        |
|---------------|---------------------------------------------------------------|
| `create.sh`   | Provisions (and randomizes) the lab; prints a task summary.    |
| `verify.sh`   | Grades each objective; prints `PASS`/`FAIL` and `Score N / M`. |
| `cleanup.sh`  | Removes everything the lab created.                            |
| `README.md`   | Contains **only** the exam task — never the solution.          |

## Documentation

- [Installation Guide](docs/INSTALL.md)
- [Lab Guide](docs/LAB_GUIDE.md)
- [Developer Guide](docs/DEVELOPER.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Roadmap](docs/ROADMAP.md)
- [Contributing](CONTRIBUTING.md)

## Safety

Storage labs operate **only** on sparse loopback images under
`${LAB_DISK_DIR}` — your real disks are never touched. All system changes are
reversible via each lab's `cleanup.sh` or the global `reset.sh`. Run inside a
disposable VM (the intended environment) for total peace of mind.

## License

MIT — see [LICENSE](LICENSE).
# rhcsa-lab-framework
