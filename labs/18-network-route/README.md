# Network Host Mapping

**Lab ID:** `18-network-route`
**Objective area:** Networking, name resolution and time

## Task

Map a hostname to an IP for lab connectivity.

Using the host alias and IP address recorded by `./create.sh`:

1. Add a static name-resolution entry mapping the IP to the host alias in
   `/etc/hosts`.
2. Confirm the alias resolves to the correct address.

## Workflow

```bash
sudo ./create.sh
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
```

> This README contains only the exam task. No solution is provided.
