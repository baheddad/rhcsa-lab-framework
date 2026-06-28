#!/usr/bin/env bash
# systemd.sh - Helpers for managing systemd units, custom services and timers.
#
# Depends on: functions.sh. Source functions.sh first.

if [[ -n "${__RHCSA_SYSTEMD_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_SYSTEMD_SH_LOADED=1

# Enable + start a unit.
sd_enable_now() {
    local unit="$1"
    systemctl enable --now "${unit}" >/dev/null 2>&1
    log_debug "Enabled+started ${unit}"
}

# Disable + stop a unit.
sd_disable_now() {
    local unit="$1"
    systemctl disable --now "${unit}" >/dev/null 2>&1 || true
    log_debug "Disabled+stopped ${unit}"
}

# Create a simple oneshot service unit that writes to a file (for service labs).
# Usage: sd_make_oneshot <name> <command-string>
sd_make_oneshot() {
    local name="$1" cmd="$2"
    local file="/etc/systemd/system/${name}.service"
    cat > "${file}" << UNIT
[Unit]
Description=RHCSA lab oneshot service ${name}

[Service]
Type=oneshot
ExecStart=/bin/bash -c '${cmd}'

[Install]
WantedBy=multi-user.target
UNIT
    systemctl daemon-reload
    log_info "Created service unit ${name}.service"
}

# Create a timer that triggers a service on a schedule.
# Usage: sd_make_timer <name> <OnCalendar-expr e.g. *-*-* *:00:00>
sd_make_timer() {
    local name="$1" oncal="$2"
    local tfile="/etc/systemd/system/${name}.timer"
    cat > "${tfile}" << TIMER
[Unit]
Description=RHCSA lab timer ${name}

[Timer]
OnCalendar=${oncal}
Persistent=true

[Install]
WantedBy=timers.target
TIMER
    systemctl daemon-reload
    log_info "Created timer unit ${name}.timer"
}

# Remove a custom unit file (service or timer).
sd_remove_unit() {
    local unit="$1"  # e.g. foo.service or foo.timer
    systemctl disable --now "${unit}" >/dev/null 2>&1 || true
    rm -f "/etc/systemd/system/${unit}"
    systemctl daemon-reload
    log_debug "Removed unit ${unit}"
}

# Set the default boot target (multi-user / graphical).
sd_set_default_target() {
    systemctl set-default "$1" >/dev/null 2>&1
    log_debug "Default target set to $1"
}

# ----- Verification helpers -----
sd_is_enabled() { systemctl is-enabled --quiet "$1" 2>/dev/null; }
sd_is_active()  { systemctl is-active --quiet "$1" 2>/dev/null; }
sd_unit_exists() { [[ -f "/etc/systemd/system/$1" ]] || systemctl cat "$1" >/dev/null 2>&1; }
sd_default_target_is() {
    [[ "$(systemctl get-default 2>/dev/null)" == "$1" ]]
}
