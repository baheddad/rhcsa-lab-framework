#!/usr/bin/env bash
# selinux.sh - Helpers for SELinux modes, file contexts and booleans.
#
# Depends on: functions.sh. Source functions.sh first.

if [[ -n "${__RHCSA_SELINUX_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_SELINUX_SH_LOADED=1

# Whether SELinux is present and enforcing/permissive (not disabled).
se_available() { command_exists getenforce && [[ "$(getenforce 2>/dev/null)" != "Disabled" ]]; }

# Add a permanent file-context rule and apply it.
# Usage: se_set_fcontext <type e.g. httpd_sys_content_t> <path-regex>
se_set_fcontext() {
    local setype="$1" path="$2"
    se_available || { log_warn "SELinux disabled; skipping fcontext"; return 0; }
    semanage fcontext -a -t "${setype}" "${path}(/.*)?" 2>/dev/null \
        || semanage fcontext -m -t "${setype}" "${path}(/.*)?"
    restorecon -Rv "${path}" >/dev/null 2>&1 || true
    log_debug "SELinux fcontext ${setype} on ${path}"
}

# Remove a file-context rule.
se_del_fcontext() {
    local path="$1"
    se_available || return 0
    semanage fcontext -d "${path}(/.*)?" 2>/dev/null || true
}

# Set an SELinux boolean persistently.
se_set_boolean() {
    local name="$1" value="$2"  # value: on|off
    se_available || return 0
    setsebool -P "${name}" "${value}"
    log_debug "SELinux boolean ${name}=${value}"
}

# Set an SELinux port label.
se_set_port() {
    local setype="$1" proto="$2" port="$3"
    se_available || return 0
    semanage port -a -t "${setype}" -p "${proto}" "${port}" 2>/dev/null \
        || semanage port -m -t "${setype}" -p "${proto}" "${port}" 2>/dev/null || true
    log_debug "SELinux port ${port}/${proto} -> ${setype}"
}

# Set global mode (Enforcing/Permissive) at runtime.
se_set_mode() {
    local mode="$1"  # enforcing|permissive
    se_available || return 0
    case "${mode}" in
        enforcing)  setenforce 1 2>/dev/null || true ;;
        permissive) setenforce 0 2>/dev/null || true ;;
    esac
}

# ----- Verification helpers -----
se_context_is() {
    local path="$1" setype="$2"
    local ctx
    ctx="$(stat -c '%C' "${path}" 2>/dev/null)" || return 1
    [[ "${ctx}" == *":${setype}:"* ]]
}
se_boolean_is() {
    local name="$1" value="$2"  # on|off
    [[ "$(getsebool "${name}" 2>/dev/null | awk '{print $3}')" == "${value}" ]]
}
se_port_labeled() {
    local setype="$1" port="$2"
    semanage port -l 2>/dev/null | grep -E "^${setype}\b" | grep -qw "${port}"
}
se_mode_is() {
    [[ "$(getenforce 2>/dev/null)" == "$1" ]]
}
