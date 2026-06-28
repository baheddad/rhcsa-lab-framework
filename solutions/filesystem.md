# Solutions — Filesystem, ACLs & Permissions

Applies to labs of kind `filesystem` (ACL, permissions, special permissions,
collaborative directories, links, find-by-permission, permission
troubleshooting). Substitute your randomized paths, users, groups and modes.

## Standard permissions and ownership

```bash
sudo chown USER:GROUP /path/to/file
sudo chmod 0644 /path/to/file
sudo chmod 0750 /path/to/dir
# recursive, directory tree:
sudo chown -R USER:GROUP /path/to/dir
```

Verify:

```bash
stat -c '%U %G %a %n' /path/to/file
ls -l /path/to/file
```

## POSIX ACLs

```bash
# grant a user rwx on a directory:
sudo setfacl -m u:USER:rwx /path/to/dir
# grant a group read+execute:
sudo setfacl -m g:GROUP:rx /path/to/dir
# default ACL so new files inherit it:
sudo setfacl -m d:u:USER:rwx /path/to/dir
# review:
getfacl /path/to/dir
```

Remove an ACL entry / wipe all ACLs:

```bash
sudo setfacl -x u:USER /path/to/dir
sudo setfacl -b /path/to/dir
```

## Special permission bits

```bash
sudo chmod u+s /path/to/binary     # setuid
sudo chmod g+s /path/to/dir        # setgid (new files inherit the group)
sudo chmod +t  /path/to/dir        # sticky bit (shared/world-writable dirs)
# or numerically (leading digit): 2 setgid, 1 sticky, 4 setuid
sudo chmod 2770 /path/to/dir
```

## Collaborative directory (common exam pattern)

```bash
sudo groupadd GROUP
sudo mkdir -p /path/to/shared
sudo chown root:GROUP /path/to/shared
sudo chmod 2770 /path/to/shared    # setgid + group rwx, no others
```

## Links

```bash
ln -s /target /path/to/symlink     # symbolic
ln /target /path/to/hardlink       # hard
ls -li                              # compare inode numbers for hard links
readlink -f /path/to/symlink       # resolve a symlink
```

## Finding files by permission / ownership

```bash
find / -perm -4000 -type f 2>/dev/null      # all setuid files
find /path -perm 0644 -type f
find / -user USER 2>/dev/null
find / -group GROUP 2>/dev/null
```

## Troubleshooting a broken-permissions lab

```bash
stat -c '%U %G %a %n' /path        # what is it now?
getfacl /path                      # any unexpected ACL entries?
sudo -u USER test -r /path && echo readable || echo DENIED
namei -l /path                     # walk every component's permissions
```
