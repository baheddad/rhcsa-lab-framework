# Storage Troubleshooting

**Lab ID:** `49-troubleshoot-storage`
**Objective area:** Local storage, partitions, LVM and filesystems

## Task

Recover a mount removed from fstab.

`./create.sh` provisions a dedicated loopback block device for you and prints
its path (e.g. `/dev/loopN`). Using **only that device**, and the mount point
and label recorded in the lab state file:

1. Create a filesystem (XFS) on the device or a logical volume built from it.
2. Mount it at the required mount point.
3. Make the mount **persistent** across reboots via `/etc/fstab` (use UUID).

> Never touch real disks. Use only the loopback device this lab created.

## Workflow

```bash
sudo ./create.sh
lsblk                 # find the loop device path from the logs
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
```

> This README contains only the exam task. No solution is provided.
