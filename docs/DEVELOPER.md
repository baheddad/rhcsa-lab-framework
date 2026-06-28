# Developer Guide

This guide explains how the framework is built and how to extend it.

## Mental model

Everything is layered so there is **no duplicated code**:

```
config/config.conf        ← central, env-overridable settings
        │
common/*.sh               ← reusable libraries (one concern each)
        │
scripts/lab-engine.sh     ← sources functions.sh, loads config + every library
        │
lab.sh / verify.sh / …    ← thin top-level commands
labs/*/{create,cleanup,verify}.sh  ← generated, all source the engine
```

A lab script never re-implements a primitive. If it needs to make a user, it
calls `user_make_user`; if it needs a loopback disk, it calls
`storage_create_loop`. Those primitives live in the common libraries.

## The common libraries

| File             | Responsibility                                                |
|------------------|---------------------------------------------------------------|
| `colors.sh`      | TTY/`NO_COLOR`-aware ANSI color variables.                    |
| `logger.sh`      | `log_debug/info/warn/error/success`, `log_banner`.            |
| `functions.sh`   | Core: config loading, strict mode, root checks, randomization helpers, state helpers, and the verification primitives (`check`, `report_score`). |
| `filesystem.sh`  | Directories, files, ACLs, modes, ownership, special bits, links. |
| `users.sh`       | Users, groups, membership, passwords, aging, lock/unlock.     |
| `storage.sh`     | Loopback disks, partitions, LVM, mkfs, mount, fstab, swap.    |
| `network.sh`     | Hostname, `/etc/hosts`, DNS, chrony sources.                  |
| `packages.sh`    | dnf/yum install/remove, repository files.                     |
| `selinux.sh`     | File contexts, booleans, ports, mode.                         |
| `firewall.sh`    | firewalld services and ports.                                 |
| `systemd.sh`     | Enable/disable units, oneshot services, timers, targets.      |

Every library uses a **source guard** so it can be loaded many times safely:

```bash
[[ -n "${__RHCSA_USERS_SH_LOADED:-}" ]] && return 0 2>/dev/null || true
__RHCSA_USERS_SH_LOADED=1
```

Each library exposes two kinds of functions:

- **Mutators** — `user_make_user`, `storage_mkfs`, `fw_add_service` …
- **Verifiers** — `user_exists`, `storage_fstype_is`, `fw_service_enabled` …

Verifiers return `0`/`1` so they can be fed straight into `check`.

## The verification primitives

From `functions.sh`:

```bash
verify_reset                       # zero the counters
check "Description" <command...>   # run command; print PASS/FAIL; tally
check_eval "Description" 'expr'    # same, but eval a string expression
report_score                       # print "Score\nN / M"; exit nonzero if not all passed
```

A lab's `verify.sh` is therefore just a list of `check` calls followed by
`report_score`:

```bash
verify_reset
check "User '$LAB_USER' exists"      user_exists "$LAB_USER"
check "Group '$LAB_GROUP' exists"    group_exists "$LAB_GROUP"
check "User is in group"             user_in_group "$LAB_USER" "$LAB_GROUP"
report_score
```

## Randomization

To stop students memorising fixed answers, `create.sh` randomizes its targets
using helpers from `functions.sh`:

```bash
rand_username   # e.g. gk7t3
rand_name       # generic random token
rand_uid        # 3000–6000
rand_port       # 10000–19999
rand_size_mb    # sensible LV/disk sizes
rand_choice a b c   # pick one argument at random
rand_int LOW HIGH
```

The chosen values are persisted with `state_set` and read back by `verify.sh`
and `cleanup.sh` with `state_get`, so all three scripts agree on the same
targets. Randomization honours the `RANDOMIZATION` config flag.

## Adding a new lab (the easy way)

Labs are generated from a catalog, so adding one is a two-step change:

1. Append a line to `scripts/_catalog.txt`:

   ```
   id|title|kind|description
   53-my-new-lab|My New Lab|users|Short description of the task.
   ```

   `kind` must be one of the supported kinds:
   `users`, `filesystem`, `storage`, `network`, `selinux`, `firewall`,
   `systemd`, `packages`.

2. Regenerate:

   ```bash
   ./scripts/generate-labs.sh
   ```

This writes a fresh `labs/53-my-new-lab/` with a fully-implemented
`create.sh`, `cleanup.sh`, `verify.sh` and a task-only `README.md`.

## Adding a new lab *kind*

If your lab does not fit an existing kind, add one in
`scripts/generate-labs.sh`:

1. Write a `body_<kind>()` function that `cat`s the four files. Reuse the
   shared `emit_header` preamble so the new scripts source the engine and
   enable strict mode like every other lab.
2. Add a `case` branch mapping the new `kind` to your `body_<kind>`.
3. If you need new primitives, add them to the appropriate `common/*.sh`
   library — never inline them in the generator.

## Coding standards

- `set -Eeuo pipefail` (via `enable_strict_mode`) in every executable.
- An `ERR` trap reports the failing command and line.
- Meaningful names, comments on non-obvious logic, functions over copy-paste.
- All output goes through the logger / color helpers — no raw `echo` for
  status messages.
- **ShellCheck-clean.** Run before every commit:

  ```bash
  shellcheck -x lab.sh verify.sh cleanup.sh reset.sh install.sh \
                 scripts/*.sh common/*.sh labs/*/*.sh \
                 mock-exams/*.sh
  ```

  The project `.shellcheckrc` disables only `SC2317` (unreachable code — a
  false positive from the source-guard idiom) and `SC1090/SC1091` (dynamic
  `source` paths that ShellCheck cannot follow). Everything else must pass.

## Repository regeneration

Because `labs/` is generated, the source of truth is `_catalog.txt` plus
`generate-labs.sh`. You can delete and rebuild every lab at any time:

```bash
rm -rf labs/*
./scripts/generate-labs.sh
```

This guarantees the 52 labs always match the generator and stay consistent.
