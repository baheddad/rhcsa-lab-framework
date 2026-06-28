# dnf Repository

**Lab ID:** `30-dnf-repo`
**Objective area:** Software management with dnf

## Task

Configure a custom dnf repository.

Using the package name and repository name recorded by `./create.sh`:

1. Install the required package with `dnf`.
2. Create an **enabled** dnf repository definition with the required name under
   `/etc/yum.repos.d/`.

## Workflow

```bash
sudo ./create.sh
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
```

> This README contains only the exam task. No solution is provided.
