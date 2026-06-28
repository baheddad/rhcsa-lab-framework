# Scheduled Job

**Lab ID:** `34-cron-job`
**Objective area:** systemd services, timers and targets

## Task

Schedule a recurring task with a systemd timer.

Using the service name and marker path recorded by `./create.sh`:

1. Create a systemd **service unit** with the required name.
2. Its `ExecStart` must create the required marker file.
3. **Enable** the service so it starts at boot, and start it now.

## Workflow

```bash
sudo ./create.sh
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
```

> This README contains only the exam task. No solution is provided.
