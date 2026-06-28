# Solutions — Software Management (dnf)

Applies to labs of kind `packages` (install packages, configure repositories,
install package groups, package troubleshooting). Substitute your randomized
package names, repository names and URLs.

## Install / remove a package

```bash
sudo dnf install -y PACKAGE
rpm -q PACKAGE                # confirm installed
sudo dnf remove -y PACKAGE
```

## Configure a repository

```bash
sudo tee /etc/yum.repos.d/REPO.repo >/dev/null <<'EOF'
[REPO]
name=REPO repository
baseurl=BASEURL
enabled=1
gpgcheck=0
EOF

dnf repolist                 # REPO should be listed and enabled
dnf repolist --all           # see enabled/disabled state
```

Enable or disable an existing repo:

```bash
sudo dnf config-manager --set-enabled REPO
sudo dnf config-manager --set-disabled REPO
```

## Package groups

```bash
dnf group list
sudo dnf group install -y "GROUP NAME"
dnf group info "GROUP NAME"
```

## Inspect / verify

```bash
rpm -q PACKAGE
rpm -qa | grep PACKAGE
dnf repolist
dnf list installed PACKAGE
cat /etc/yum.repos.d/REPO.repo
```

## Troubleshooting workflow

```bash
dnf repolist --all                       # is the repo enabled?
cat /etc/yum.repos.d/*.repo              # wrong baseurl / enabled=0?
sudo dnf clean all && sudo dnf makecache # refresh metadata
rpm -q PACKAGE                           # is it actually installed?
```

Common deliberate breakage: a repo file with `enabled=0` or a wrong
`baseurl`, so the target package will not install. Correct the repo
definition, refresh the cache, then install the package and confirm with
`rpm -q`.
