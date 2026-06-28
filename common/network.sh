#!/usr/bin/env bash
# network.sh - Helpers for hostname, /etc/hosts, DNS, chrony and NetworkManager.
#
# Depends on: functions.sh. Source functions.sh first.

if [[ -n "${__RHCSA_NETWORK_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_NETWORK_SH_LOADED=1

# Set the static hostname.
net_set_hostname() {
    local name="$1"
    hostnamectl set-hostname "${name}"
    log_info "Hostname set to ${name}"
}

# Add a host entry to /etc/hosts (idempotent).
net_add_host_entry() {
    local ip="$1" name="$2"
    backup_once /etc/hosts
    if ! grep -qE "[[:space:]]${name}(\$|[[:space:]])" /etc/hosts; then
        printf '%s %s\n' "${ip}" "${name}" >> /etc/hosts
        log_debug "Added /etc/hosts entry ${ip} ${name}"
    fi
}

# Remove a host entry by name.
net_remove_host_entry() {
    local name="$1"
    [[ -f /etc/hosts ]] && sed -i "\#[[:space:]]${name}\(\$\|[[:space:]]\)#d" /etc/hosts
}

# Configure a DNS server in /etc/resolv.conf (lab-level; NM may manage this).
net_set_dns() {
    local server="$1"
    backup_once /etc/resolv.conf
    if ! grep -q "nameserver ${server}" /etc/resolv.conf 2>/dev/null; then
        printf 'nameserver %s\n' "${server}" >> /etc/resolv.conf
        log_debug "Added nameserver ${server}"
    fi
}

# Add an extra chrony NTP source.
net_add_chrony_source() {
    local server="$1" conf="/etc/chrony.conf"
    [[ -f "${conf}" ]] || { log_warn "chrony not installed"; return 0; }
    backup_once "${conf}"
    if ! grep -qE "^(server|pool)[[:space:]]+${server}" "${conf}"; then
        printf 'server %s iburst\n' "${server}" >> "${conf}"
        log_debug "Added chrony source ${server}"
    fi
}

# ----- Verification helpers -----
net_hostname_is() { [[ "$(hostnamectl --static 2>/dev/null)" == "$1" ]]; }
net_host_entry_exists() {
    local name="$1"
    grep -qE "[[:space:]]${name}(\$|[[:space:]])" /etc/hosts 2>/dev/null
}
net_dns_configured() {
    grep -qE "nameserver[[:space:]]+$1" /etc/resolv.conf 2>/dev/null
}
net_chrony_source_exists() {
    grep -qE "^(server|pool)[[:space:]]+$1" /etc/chrony.conf 2>/dev/null
}
