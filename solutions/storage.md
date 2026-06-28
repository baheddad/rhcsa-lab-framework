# Solutions — Storage, LVM & Swap

Applies to labs of kind `storage` (partitions, mounts, LVM create/extend,
swap, XFS/ext4, filesystem labels, storage troubleshooting). These labs use a
**loopback disk image**; the device node is printed by `create.sh` and stored
in the lab state (e.g. `/dev/loopN`). Use *your* device, names, sizes and
mount points.

> Find your device: `cat /var/lib/rhcsa-lab/state/<lab-id>.state`

## Partition a disk

```bash
sudo parted -s /dev/loopN mklabel gpt
sudo parted -s /dev/loopN mkpart primary 1MiB 100%
sudo partprobe /dev/loopN
lsblk /dev/loopN
```

## LVM: create

```bash
sudo pvcreate /dev/loopNp1            # or the whole device
sudo vgcreate VG /dev/loopNp1
sudo lvcreate -n LV -L SIZEM VG       # e.g. -L 256M
# filesystem + mount:
sudo mkfs.xfs /dev/VG/LV
sudo mkdir -p /mnt/MOUNT
sudo mount /dev/VG/LV /mnt/MOUNT
```

## LVM: extend a logical volume and its filesystem

```bash
sudo lvextend -L +SIZEM /dev/VG/LV
# XFS grows online by mount point:
sudo xfs_growfs /mnt/MOUNT
# ext4 grows by device:
sudo resize2fs /dev/VG/LV
```

## Make a filesystem with a label

```bash
sudo mkfs.xfs -L LABEL /dev/VG/LV       # XFS
sudo mkfs.ext4 -L LABEL /dev/loopNp1    # ext4
# change a label later:
sudo xfs_admin -L LABEL /dev/VG/LV
sudo e2label /dev/loopNp1 LABEL
blkid                                   # confirm LABEL and UUID
```

## Persistent mount in /etc/fstab (by UUID)

```bash
UUID=$(sudo blkid -s UUID -o value /dev/VG/LV)
echo "UUID=$UUID  /mnt/MOUNT  xfs  defaults  0 0" | sudo tee -a /etc/fstab
sudo systemctl daemon-reload
sudo mount -a            # must succeed with no error
findmnt /mnt/MOUNT
```

## Swap

```bash
sudo mkswap /dev/VG/LV          # or a partition
sudo swapon /dev/VG/LV
swapon --show
# persist it:
UUID=$(sudo blkid -s UUID -o value /dev/VG/LV)
echo "UUID=$UUID  none  swap  defaults  0 0" | sudo tee -a /etc/fstab
```

## Troubleshooting a broken-storage lab

```bash
lsblk -f                 # devices, filesystems, labels, mountpoints
sudo blkid               # UUIDs and types
findmnt --verify         # validate fstab
sudo mount -a            # reproduce the boot-time mount failure
journalctl -xe           # mount/systemd errors
cat /etc/fstab           # look for wrong UUID, type, or options
```

Common deliberate breakage: a wrong UUID, a wrong filesystem type, or a typo
in the options column of `/etc/fstab`. Fix the offending line, then
`sudo mount -a` must complete silently.
