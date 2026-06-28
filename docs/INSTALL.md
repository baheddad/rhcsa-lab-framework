# Installation Guide

This guide walks you through installing **rhcsa-lab-framework** on a RHEL 10
(or compatible) system.

## 1. Requirements

| Requirement | Minimum |
|-------------|---------|
| OS          | RHEL 10 / CentOS Stream 10 / Rocky 10 / AlmaLinux 10 |
| Shell       | Bash 4.0 or newer |
| Privileges  | `root` (most labs provision real system objects) |
| Disk        | ~2 GB free under `LAB_ROOT` for loopback disk images |

The installer pulls the following packages (via `dnf`):

```
util-linux lvm2 xfsprogs e2fsprogs parted
policycoreutils-python-utils firewalld chrony acl
```

> **Why root?** Labs create users, partitions, LVM volumes, SELinux contexts,
> firewall rules and systemd units. These require administrative privileges.
> All block-device work is done on **loopback sparse files**, never on real
> disks, so your physical storage is never touched.

## 2. Get the code

```bash
git clone https://github.com/OWNER/rhcsa-lab-framework.git
cd rhcsa-lab-framework
```

Replace `OWNER` with the GitHub account hosting the repository.

## 3. Run the installer

```bash
sudo ./install.sh
```

The installer will:

1. Confirm you are on a RHEL-family distribution.
2. Confirm Bash is new enough.
3. Install the required packages.
4. Create the runtime directories (`LAB_ROOT`, disk dir, state dir, log dir).
5. Make every script executable.

## 4. Configure (optional)

Defaults live in `config/config.conf`. Every value can be overridden by an
environment variable of the same name, so you rarely need to edit the file:

```bash
# Example: use a different lab root and enable verbose logging for one run
LAB_ROOT=/srv/rhcsa VERBOSE=true sudo ./lab.sh create 01-users
```

See the [Lab Guide](LAB_GUIDE.md) for the full configuration reference.

## 5. Verify the install

```bash
./lab.sh list
```

You should see the catalog of 52 labs. If you do, you are ready to start
practising — head to the [Lab Guide](LAB_GUIDE.md).

## 6. Uninstall

The framework is self-contained inside the cloned directory. To remove it:

```bash
sudo ./reset.sh          # clean all labs + runtime state
cd ..
rm -rf rhcsa-lab-framework
```

`reset.sh` detaches any loopback devices, removes the disk images and runtime
state, and truncates the log so nothing is left behind on the host.
