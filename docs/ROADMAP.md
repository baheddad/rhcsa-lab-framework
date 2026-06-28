# Roadmap

Planned direction for **rhcsa-lab-framework**. Items are aspirational and may
change; contributions toward any of them are welcome.

## v1.0.0 — current

- 52 labs covering every RHCSA objective.
- 11 reusable common libraries with zero duplicated code.
- Catalog-driven lab generator (reproducible `labs/`).
- Verification engine with per-objective PASS/FAIL and scoring.
- Per-attempt randomization across users, UIDs, groups, ports, LVs, sizes,
  mount points, hostnames and filesystem labels.
- Mock exam generator with timer and exam sheets.
- Installer, central config, logging, colored output.
- ShellCheck-clean; strict mode everywhere.
- GitHub Actions CI, issue/PR templates, MIT license.

## v1.1 — quality of life

- `lab.sh status` to show which labs are currently provisioned.
- A study tracker that records attempts and scores over time.
- Per-lab hint system (progressive hints, still no full solution in README).
- JSON output mode for `verify` so results can feed dashboards.
- Bats-core test suite around the common libraries.

## v1.2 — coverage and realism

- VDO labs gated on hardware/feature availability.
- Stratis storage labs.
- More multi-objective "exam-style" labs combining several domains.
- Network-team / bonding scenarios where the environment allows.
- Container management labs (Podman) aligned with current objectives.

## v1.3 — experience

- Optional TUI front-end over `lab.sh`.
- Containerised practice environment (rootless Podman / Vagrant box) so the
  framework can run without a dedicated VM.
- Localised task descriptions.

## Longer term

- Difficulty ratings and adaptive exam generation.
- Community lab pack format so third parties can publish lab bundles.
- Integration hooks for classroom/cohort use (aggregate scoring).

## How to influence the roadmap

Open a feature request using the issue template, or pick up an item above and
send a pull request. See [CONTRIBUTING.md](../CONTRIBUTING.md) and the
[Developer Guide](DEVELOPER.md) for how to add labs and kinds.
