# firewalld Service

**Lab ID:** `11-firewalld-service`
**Objective area:** firewalld

## Task

Permit a service permanently through firewalld.

Using the service name and port recorded by `./create.sh`, in the **public**
zone:

1. Permit the named service **permanently**.
2. Open the given **TCP port** permanently.
3. Reload firewalld so the changes take effect.

## Workflow

```bash
sudo ./create.sh
sudo firewall-cmd --list-all
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
```

> This README contains only the exam task. No solution is provided.
