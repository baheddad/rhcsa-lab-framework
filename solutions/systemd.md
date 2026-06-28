# Solutions — systemd

Applies to labs of kind `systemd` (services, timers, default target, service
troubleshooting). Substitute your randomized unit names and target.

## Enable and start a unit

```bash
sudo systemctl enable --now UNIT
systemctl status UNIT
systemctl is-enabled UNIT
systemctl is-active UNIT
```

## Disable and stop a unit

```bash
sudo systemctl disable --now UNIT
```

## Create a simple oneshot service

```bash
sudo tee /etc/systemd/system/UNIT.service >/dev/null <<'EOF'
[Unit]
Description=Lab oneshot service

[Service]
Type=oneshot
ExecStart=/usr/local/bin/lab-task.sh

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now UNIT.service
```

## Create a timer

```bash
# UNIT.service (what runs) + UNIT.timer (when):
sudo tee /etc/systemd/system/UNIT.timer >/dev/null <<'EOF'
[Unit]
Description=Lab timer

[Timer]
OnCalendar=*-*-* *:00:00
Persistent=true

[Install]
WantedBy=timers.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now UNIT.timer
systemctl list-timers UNIT.timer
```

## Default target (runlevel)

```bash
systemctl get-default
sudo systemctl set-default TARGET     # e.g. multi-user.target or graphical.target
```

## Troubleshooting workflow

```bash
systemctl status UNIT
journalctl -u UNIT -xe
systemctl is-enabled UNIT             # enabled but not active? check ExecStart
systemd-analyze verify /etc/systemd/system/UNIT.service
sudo systemctl daemon-reload          # after editing any unit file
```

Common deliberate breakage: a unit that is enabled but fails to start because
of a bad `ExecStart` path, or a missing `daemon-reload` after an edit. Fix the
unit file, reload, and restart until `is-active` reports `active`.
