# Lab Guide

Everything you need to practise effectively with **rhcsa-lab-framework**.

## The workflow

The whole framework is driven by one entry point: `lab.sh`.

```bash
./lab.sh list              # show every available lab
./lab.sh create <lab-id>   # build a randomized lab
./lab.sh verify <lab-id>   # grade your work (PASS/FAIL + score)
./lab.sh cleanup <lab-id>  # remove everything the lab created
```

A typical practice loop:

```bash
sudo ./lab.sh create 18-lvm-create   # provision a fresh, randomized lab
cat labs/18-lvm-create/README.md     # read ONLY the task (no solution)
# ... do the work on the system yourself ...
sudo ./lab.sh verify 18-lvm-create   # see what passed and what failed
sudo ./lab.sh cleanup 18-lvm-create  # reset and try again
```

Because every lab is **randomized at create time** (usernames, UIDs, group
names, ports, LV names, sizes, mount points, hostnames, filesystem labels),
you cannot memorise a fixed answer — you have to learn the actual procedure.

## Reading the task

Each lab directory contains:

| File         | Purpose                                              |
|--------------|------------------------------------------------------|
| `README.md`  | The exam task **only** — never the solution.         |
| `create.sh`  | Provisions and randomizes the lab.                   |
| `verify.sh`  | Grades each objective and prints a score.            |
| `cleanup.sh` | Removes everything the lab created.                  |

The randomized values for the current attempt are printed by `create.sh` and
also written to a state file, so `README.md` stays generic while the task
banner shows your specific targets.

> Some labs (filesystem, SELinux, firewall, packages and the dedicated
> *troubleshoot-* labs) intentionally provision a **broken** starting state.
> Your job is to diagnose and repair it, exactly like the real exam.

## Verifying

`verify.sh` prints a line per objective and a final score:

```
PASS  User 'g…' exists
PASS  Group 'devs' exists
PASS  ACL configured on /…
FAIL  SELinux context is httpd_sys_content_t
PASS  Mount is present
Score
4 / 5
```

Exit status is `0` only when every objective passes, so you can use it in
scripts or a study tracker.

You can grade everything at once:

```bash
./verify.sh all     # prints "N / M labs fully passed"
```

## Mock exams

Simulate the real thing with a timed, multi-task exam sheet:

```bash
# Generate a random 10–20 task exam sheet
./mock-exams/generate-exam.sh

# Pick the number of tasks and the time budget
./mock-exams/generate-exam.sh --count 15 --minutes 150

# Also provision every selected lab on the system (root)
sudo ./mock-exams/generate-exam.sh --count 15 --create
```

Each exam is saved as `mock-exams/EXAM-YYYYMMDD-XXXX.txt`. The default time
budget (150 minutes) matches the real RHCSA exam duration. The generator
prints a copy-paste countdown snippet so you can keep an eye on the clock.

When you are done, verify each task and then clean up:

```bash
sudo ./verify.sh all
sudo ./cleanup.sh all     # or ./reset.sh for a full clean slate
```

## Resetting

```bash
sudo ./cleanup.sh <lab-id>   # one lab
sudo ./cleanup.sh all        # every lab
sudo ./reset.sh              # every lab + loopback devices + state + log
```

`reset.sh` is the nuclear option: it cleans every lab, detaches any stray
loopback devices under the disk directory, removes runtime state and
truncates the log.

## Configuration reference

Defaults are in `config/config.conf`. Override any of them with an environment
variable of the same name.

| Variable        | Default                    | Meaning                                   |
|-----------------|----------------------------|-------------------------------------------|
| `LAB_ROOT`      | `/var/lib/rhcsa-lab`       | Base runtime directory.                   |
| `LAB_DISK_DIR`  | `$LAB_ROOT/disks`          | Where loopback `.img` files live.         |
| `LAB_STATE_DIR` | `$LAB_ROOT/state`          | Per-lab randomized-value state files.     |
| `LOG_PATH`      | `logs`                     | Directory for the log file.               |
| `LOG_FILE`      | `$LOG_PATH/framework.log`  | Combined log of every operation.          |
| `LOG_LEVEL`     | `info`                     | `debug`, `info`, `warn`, or `error`.      |
| `DEFAULT_USER`  | `student`                  | Fallback username when randomization off. |
| `NETWORK`       | `192.168.56.0/24`          | Network used by networking labs.          |
| `DEFAULT_DNS`   | `192.168.56.1`             | DNS server used by resolver labs.         |
| `DEFAULT_NTP`   | `pool.ntp.org`             | NTP source used by chrony labs.           |
| `DISK_SIZE`     | `1024`                     | Loopback image size in MB.                |
| `RANDOMIZATION` | `true`                     | Toggle per-attempt randomization.         |
| `VERBOSE`       | `false`                    | Verbose (debug-level) logging.            |
| `FORCE_COLOR`   | `false`                    | Force ANSI color even when not a TTY.     |

## Tips

- Run as `root`. Most labs cannot provision system objects otherwise.
- Practise the *troubleshoot-* labs late in your prep — they assume you
  already know the happy path.
- Use `./verify.sh all` as a quick self-assessment before exam day.
- If a storage lab reports missing tools in a minimal environment, run
  `sudo ./install.sh` again to pull `xfsprogs`/`parted`.
