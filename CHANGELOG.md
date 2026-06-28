# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-06-28

### Added
- Initial public release of **rhcsa-lab-framework** targeting RHEL 10.
- 52 labs spanning every RHCSA objective area: users, groups, password aging,
  ACLs, permissions, special permissions, collaborative directories, SELinux
  (context/boolean/port/troubleshooting), firewalld (service/port/troubleshooting),
  SSH, hostname, hosts, DNS, chrony, networking, storage (partitions, LVM, swap,
  XFS, ext4, labels), systemd (services, timers, targets), software management
  (dnf, repositories), logs, processes, scheduling, resource limits, kernel
  parameters, file search, compression, archives, links, environment variables,
  and recovery/troubleshooting scenarios.
- Eleven reusable common libraries: `colors`, `logger`, `functions`,
  `filesystem`, `users`, `storage`, `network`, `packages`, `selinux`,
  `firewall`, `systemd`.
- Shared lab engine (`scripts/lab-engine.sh`) with lab discovery and dispatch.
- Reproducible lab generator (`scripts/generate-labs.sh`) driven by a catalog.
- Automatic verification engine with `PASS`/`FAIL` output and scoring.
- Per-run randomization of names, UIDs, ports, sizes, labels and mount points.
- Mock exam generator selecting 10–20 random tasks with a professional sheet
  and timer.
- Safe loopback-backed storage labs that never touch real disks.
- One-command `reset.sh` to restore a clean state.
- Installer (`install.sh`) verifying OS/Bash and installing dependencies.
- Documentation set: install, lab, developer, architecture and roadmap guides.
- Worked solution guides under `solutions/` (organised by lab kind) as a study
  aid, plus a committed SVG architecture diagram under `assets/`.
- GitHub Actions ShellCheck CI, issue templates, and a PR template.
- MIT license.

[Unreleased]: https://github.com/OWNER/rhcsa-lab-framework/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/OWNER/rhcsa-lab-framework/releases/tag/v1.0.0
