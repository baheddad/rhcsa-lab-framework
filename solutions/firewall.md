# Solutions — firewalld

Applies to labs of kind `firewall` (services, ports, firewall
troubleshooting). Substitute your randomized service names, ports and zones.

## State

```bash
sudo systemctl enable --now firewalld
sudo firewall-cmd --state
firewall-cmd --get-default-zone
firewall-cmd --list-all
```

## Allow a service

```bash
# runtime + permanent:
sudo firewall-cmd --add-service=SERVICE
sudo firewall-cmd --permanent --add-service=SERVICE
sudo firewall-cmd --reload
# verify:
firewall-cmd --list-services
firewall-cmd --permanent --list-services
```

## Allow a port

```bash
sudo firewall-cmd --add-port=PORT/tcp
sudo firewall-cmd --permanent --add-port=PORT/tcp
sudo firewall-cmd --reload
firewall-cmd --list-ports
```

## Remove a rule

```bash
sudo firewall-cmd --permanent --remove-service=SERVICE
sudo firewall-cmd --permanent --remove-port=PORT/tcp
sudo firewall-cmd --reload
```

## Make runtime match permanent (or vice versa)

```bash
# write the current runtime rules to permanent:
sudo firewall-cmd --runtime-to-permanent
# discard runtime changes and reload permanent:
sudo firewall-cmd --reload
```

## Troubleshooting workflow

```bash
firewall-cmd --list-all                 # what is actually allowed now?
firewall-cmd --permanent --list-all     # what persists across reboot?
sudo systemctl status firewalld         # is the service even running?
```

The classic deliberate breakage is a rule added to **runtime only** (lost on
reload/reboot) or to the wrong zone. Re-add it with `--permanent` in the
correct zone and `--reload`, then confirm it appears in both the runtime and
permanent listings.
