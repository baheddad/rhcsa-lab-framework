# Solutions

Worked solutions are provided here as a **study aid** — use them only after you
have attempted a lab and run `./verify.sh`. The lab `README.md` files
themselves never contain answers, by design.

Solutions are organised **by lab kind** rather than one file per lab, because
every lab of a given kind is solved with the same procedure — only the
randomized targets (names, UIDs, ports, sizes, mount points, …) change. Each
attempt prints its specific targets and stores them in the lab state file, so
you apply the procedure below to *your* values.

| Kind         | Solution guide                                   | Example labs |
|--------------|--------------------------------------------------|--------------|
| users        | [users.md](users.md)                             | 01, 02, 03, user-lock |
| filesystem   | [filesystem.md](filesystem.md)                   | 04 ACL, 05 permissions, special perms, links |
| storage      | [storage.md](storage.md)                         | partitions, LVM, swap, XFS/ext4 |
| network      | [network.md](network.md)                         | hostname, hosts, DNS, chrony |
| selinux      | [selinux.md](selinux.md)                         | context, boolean, port |
| firewall     | [firewall.md](firewall.md)                       | firewalld service, port |
| systemd      | [systemd.md](systemd.md)                         | service, timer, target |
| packages     | [packages.md](packages.md)                       | dnf install, repo, group |

## How to find your randomized targets

```bash
sudo ./lab.sh create <lab-id>     # prints the targets for this attempt
# targets are also saved here:
ls /var/lib/rhcsa-lab/state/      # one file per lab
cat /var/lib/rhcsa-lab/state/<lab-id>.state
```

Substitute those values into the commands in the relevant guide.

## A note on the troubleshooting labs

The `troubleshoot-*` labs (and several filesystem/SELinux/firewall/packages
labs) start in a **deliberately broken** state. The solution is diagnosis:
read the task, inspect the system, identify what is wrong, and repair it. The
kind guides below include the diagnostic commands you will reach for.
