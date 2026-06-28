# SELinux Context

**Lab ID:** `08-selinux-context`
**Objective area:** SELinux

## Task

Set and persist an SELinux file context on a directory.

A directory has been created with an incorrect SELinux type. Using the
directory path and required type recorded by `./create.sh`:

1. Add a **persistent** SELinux file-context rule assigning the required type
   to the directory and everything beneath it.
2. Apply the new context to the existing files.

## Workflow

```bash
sudo ./create.sh
ls -Zd <directory>     # observe the current (wrong) context
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
```

> This README contains only the exam task. No solution is provided.
