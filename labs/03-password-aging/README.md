# Password Aging

**Lab ID:** `03-password-aging`
**Objective area:** User and group administration

## Task

Configure password aging policy for an account.

Complete the following objectives. Values shown by `./create.sh` (and stored
for grading) define the exact names and numbers you must use. Inspect the lab
state if you need a reminder:

```bash
cat $(./create.sh >/dev/null 2>&1; echo)  # state path printed in logs
```

1. Ensure the required group exists.
2. Ensure the required user exists with the specified **UID** and a Bash login shell.
3. Make the user a member of the required group.
4. Configure the account's password **maximum age** to the specified number of days.

## Workflow

```bash
sudo ./create.sh     # prepare / randomize the lab
# ... perform the task by hand ...
sudo ./verify.sh     # grade: prints PASS/FAIL per objective and a score
sudo ./cleanup.sh    # remove everything this lab created
```

> This README contains only the exam task. No solution is provided.
