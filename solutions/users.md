# Solutions — Users & Groups

Applies to labs of kind `users` (e.g. `01-users`, `02-groups`,
`03-password-aging`, the user-lock lab). Replace the placeholder values with
the randomized targets your attempt printed / stored in the state file.

## Create a group

```bash
sudo groupadd GROUP
# with a specific GID:
sudo groupadd -g GID GROUP
```

## Create a user with a specific UID and login shell

```bash
sudo useradd -u UID -s /bin/bash USER
sudo passwd USER          # set a password if the task requires one
```

Verify:

```bash
id USER
getent passwd USER        # confirm UID and shell field
```

## Add a user to a group

```bash
# secondary (supplementary) group, without dropping existing memberships:
sudo usermod -aG GROUP USER
# primary group:
sudo usermod -g GROUP USER
id USER
```

## Password aging

```bash
# maximum age (days before password must change):
sudo chage -M MAX_DAYS USER
# minimum age / warning period / expiry date:
sudo chage -m MIN_DAYS -W WARN_DAYS USER
sudo chage -E YYYY-MM-DD USER
# review:
sudo chage -l USER
```

Force a password change at next login:

```bash
sudo chage -d 0 USER
```

## Lock / unlock an account

```bash
sudo usermod -L USER      # lock (also: passwd -l USER)
sudo usermod -U USER      # unlock (also: passwd -u USER)
# inspect the lock flag (second field starts with ! when locked):
sudo passwd -S USER
```

## Diagnostic commands

```bash
getent passwd USER
getent group  GROUP
sudo chage -l USER
grep "^USER:" /etc/passwd /etc/shadow
```
