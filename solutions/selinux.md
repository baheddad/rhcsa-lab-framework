# Solutions — SELinux

Applies to labs of kind `selinux` (file contexts, booleans, ports, SELinux
troubleshooting). Several of these start in a broken state. Substitute your
randomized paths, types, booleans and port numbers.

## Mode and current state

```bash
getenforce
sestatus
# the labs expect Enforcing for grading; set it if needed:
sudo setenforce 1
```

## File / directory context

```bash
# add a persistent fcontext rule, then apply it:
sudo semanage fcontext -a -t TYPE_T "/path(/.*)?"
sudo restorecon -Rv /path
# verify:
ls -Zd /path
ls -Z /path
```

Common types you will meet: `httpd_sys_content_t`, `public_content_t`,
`samba_share_t`, `user_home_t`.

Delete a rule you added:

```bash
sudo semanage fcontext -d "/path(/.*)?"
sudo restorecon -Rv /path
```

## Booleans

```bash
# set persistently (-P) so it survives reboot:
sudo setsebool -P BOOLEAN on
getsebool BOOLEAN
semanage boolean -l | grep BOOLEAN
```

## Port labelling

```bash
sudo semanage port -a -t TYPE_T -p tcp PORT
# if the port type already exists, modify instead of add:
sudo semanage port -m -t TYPE_T -p tcp PORT
semanage port -l | grep PORT
```

## Troubleshooting workflow

```bash
sudo ausearch -m AVC -ts recent          # recent denials
sudo journalctl -t setroubleshoot        # human-readable hints
ls -Z /path                              # is the context wrong?
sudo restorecon -Rv /path                # reset to policy default
getsebool -a | grep something            # is a boolean off?
```

The typical fixes are: restore a mislabelled file context with `restorecon`
(or add the right `fcontext` rule first), flip a required boolean with
`setsebool -P`, or label a non-standard port with `semanage port`.
