#!/usr/bin/env bash
# firewall.sh - Helpers for firewalld zones, services and ports.
#
# Depends on: functions.sh. Source functions.sh first.

if [[ -n "${__RHCSA_FIREWALL_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_FIREWALL_SH_LOADED=1

fw_available() { command_exists firewall-cmd && systemctl is-active --quiet firewalld 2>/dev/null; }

# Ensure firewalld is installed and running (best-effort).
fw_ensure_running() {
    command_exists firewall-cmd || pkg_install firewalld
    systemctl enable --now firewalld >/dev/null 2>&1 || true
}

# Add a service permanently to a zone and reload.
fw_add_service() {
    local service="$1" zone="${2:-public}"
    fw_available || { log_warn "firewalld not active; skipping"; return 0; }
    firewall-cmd --permanent --zone="${zone}" --add-service="${service}" >/dev/null
    firewall-cmd --reload >/dev/null
    log_debug "firewalld: +service ${service} (zone ${zone})"
}

# Add a port permanently to a zone and reload.
fw_add_port() {
    local port="$1" proto="${2:-tcp}" zone="${3:-public}"
    fw_available || { log_warn "firewalld not active; skipping"; return 0; }
    firewall-cmd --permanent --zone="${zone}" --add-port="${port}/${proto}" >/dev/null
    firewall-cmd --reload >/dev/null
    log_debug "firewalld: +port ${port}/${proto} (zone ${zone})"
}

# Remove a service / port.
fw_remove_service() {
    local service="$1" zone="${2:-public}"
    fw_available || return 0
    firewall-cmd --permanent --zone="${zone}" --remove-service="${service}" >/dev/null 2>&1 || true
    firewall-cmd --reload >/dev/null 2>&1 || true
}
fw_remove_port() {
    local port="$1" proto="${2:-tcp}" zone="${3:-public}"
    fw_available || return 0
    firewall-cmd --permanent --zone="${zone}" --remove-port="${port}/${proto}" >/dev/null 2>&1 || true
    firewall-cmd --reload >/dev/null 2>&1 || true
}

# ----- Verification helpers -----
fw_service_enabled() {
    local service="$1" zone="${2:-public}"
    firewall-cmd --permanent --zone="${zone}" --query-service="${service}" >/dev/null 2>&1
}
fw_port_enabled() {
    local port="$1" proto="${2:-tcp}" zone="${3:-public}"
    firewall-cmd --permanent --zone="${zone}" --query-port="${port}/${proto}" >/dev/null 2>&1
}
