# Pull Request

## What does this change?

<!-- A short summary of the change and why it is needed. -->

## Type of change

- [ ] New lab
- [ ] New lab kind
- [ ] Bug fix
- [ ] Library / engine improvement
- [ ] Documentation
- [ ] CI / tooling

## Related issues

<!-- e.g. Closes #123 -->

## Checklist

- [ ] `shellcheck -x` passes for every script
      (`lab.sh verify.sh cleanup.sh reset.sh install.sh scripts/*.sh
      common/*.sh labs/*/*.sh mock-exams/*.sh`).
- [ ] `bash -n` parses every changed script cleanly.
- [ ] New/changed scripts use `enable_strict_mode` and source the engine.
- [ ] No duplicated code — shared logic lives in `common/`.
- [ ] New labs were added via `_catalog.txt` + `generate-labs.sh`
      (not hand-written under `labs/`).
- [ ] New lab `README.md` contains the **task only**, no solution.
- [ ] Randomized values are persisted with `state_set` and read with
      `state_get` so create/verify/cleanup agree.
- [ ] `cleanup.sh` fully reverses everything `create.sh` does.
- [ ] Storage work uses loopback images only — no real block devices.
- [ ] Docs / CHANGELOG updated where relevant.

## Testing performed

<!-- Describe how you tested: which labs, create/verify/cleanup cycle, OS. -->
