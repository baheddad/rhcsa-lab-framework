# File Search

**Lab ID:** `38-file-search`
**Objective area:** Files, directories, permissions and ownership

## Task

Find files matching criteria and collect them.

A directory has been created with **incorrect** ownership and permissions.
After running `./create.sh`, inspect the state file referenced in the logs to
learn the required target directory path, owner user, owner group and octal
mode, then:

1. Set the directory's owner and group to the required values.
2. Set the directory's permissions to the required octal mode.

## Workflow

```bash
sudo ./create.sh
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
```

> This README contains only the exam task. No solution is provided.
