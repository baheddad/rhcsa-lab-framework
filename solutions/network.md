# Solutions — Networking

Applies to labs of kind `network` (hostname, `/etc/hosts` entries, DNS
resolver, chrony/NTP, routes). Substitute your randomized hostname, IPs and
sources.

## Hostname

```bash
sudo hostnamectl set-hostname HOSTNAME
hostnamectl status
hostname
```

## /etc/hosts entry

```bash
echo "IP_ADDRESS  HOSTNAME" | sudo tee -a /etc/hosts
getent hosts HOSTNAME
```

## DNS resolver

On a NetworkManager-managed system, set DNS on the active connection so it
survives reboots:

```bash
nmcli connection show                       # find the connection name
sudo nmcli connection modify "CONN" ipv4.dns "DNS_IP"
sudo nmcli connection up "CONN"
# verify:
cat /etc/resolv.conf
resolvectl status 2>/dev/null || true
```

(If a lab checks `/etc/resolv.conf` directly, confirm the `nameserver DNS_IP`
line is present after bringing the connection up.)

## Chrony / NTP source

```bash
# add a source:
echo "server NTP_SOURCE iburst" | sudo tee -a /etc/chrony.conf
sudo systemctl enable --now chronyd
sudo systemctl restart chronyd
# verify:
chronyc sources
grep NTP_SOURCE /etc/chrony.conf
```

## Static route (where a lab requires one)

```bash
sudo nmcli connection modify "CONN" +ipv4.routes "DEST_CIDR GATEWAY"
sudo nmcli connection up "CONN"
ip route show
```

## Diagnostic commands

```bash
hostnamectl
ip addr; ip route
getent hosts HOSTNAME
cat /etc/resolv.conf
chronyc sources; chronyc tracking
nmcli connection show --active
```
