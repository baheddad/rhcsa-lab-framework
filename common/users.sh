#!/usr/bin/env bash
# users.sh - Helpers for user, group and password-aging management.
#
# Depends on: functions.sh. Source functions.sh first.

if [[ -n "${__RHCSA_USERS_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_USERS_SH_LOADED=1

# Create a group if it does not already exist.
user_make_group() {
    local name="$1" gid="${2:-}"
    if getent group "${name}" >/dev/null 2>&1; then
        log_debug "Group ${name} already exists"
        return 0
    fi
    if [[ -n "${gid}" ]]; then
        groupadd -g "${gid}" "${name}"
    else
        groupadd "${name}"
    fi
    log_info "Created group ${name}"
}

# Create a user with optional uid, primary group, shell and home.
# Usage: user_make_user <name> [uid] [primary_group] [shell] [home]
user_make_user() {
    local name="$1" uid="${2:-}" pgroup="${3:-}" shell="${4:-/bin/bash}" home="${5:-}"
    if id "${name}" >/dev/null 2>&1; then
        log_debug "User ${name} already exists"
        return 0
    fi
    local args=()
    [[ -n "${uid}" ]]    && args+=(-u "${uid}")
    [[ -n "${pgroup}" ]] && args+=(-g "${pgroup}")
    [[ -n "${shell}" ]]  && args+=(-s "${shell}")
    [[ -n "${home}" ]]   && args+=(-d "${home}" -m) || args+=(-m)
    useradd "${args[@]}" "${name}"
    log_info "Created user ${name}"
}

# Add a user to one or more supplementary groups.
user_add_to_groups() {
    local name="$1"; shift
    local grp
    for grp in "$@"; do
        usermod -aG "${grp}" "${name}"
        log_debug "Added ${name} to ${grp}"
    done
}

# Set a user's password from plaintext (lab use only).
user_set_password() {
    local name="$1" password="$2"
    echo "${name}:${password}" | chpasswd
    log_debug "Set password for ${name}"
}

# Configure password aging.
# Usage: user_set_aging <name> <max_days> <min_days> <warn_days>
user_set_aging() {
    local name="$1" maxd="$2" mind="${3:-0}" warn="${4:-7}"
    chage -M "${maxd}" -m "${mind}" -W "${warn}" "${name}"
    log_debug "Aging for ${name}: max=${maxd} min=${mind} warn=${warn}"
}

# Force a password to expire immediately (user must change at next login).
user_expire_password() {
    chage -d 0 "$1"
}

# Lock / unlock an account.
user_lock()   { usermod -L "$1"; }
user_unlock() { usermod -U "$1"; }

# Delete a user (and home) if it exists.
user_delete() {
    local name="$1"
    if id "${name}" >/dev/null 2>&1; then
        userdel -r "${name}" 2>/dev/null || userdel "${name}" 2>/dev/null || true
        log_info "Deleted user ${name}"
    fi
}

# Delete a group if it exists.
user_delete_group() {
    local name="$1"
    if getent group "${name}" >/dev/null 2>&1; then
        groupdel "${name}" 2>/dev/null || true
        log_info "Deleted group ${name}"
    fi
}

# ----- Verification helpers -----
user_exists()  { id "$1" >/dev/null 2>&1; }
group_exists() { getent group "$1" >/dev/null 2>&1; }

user_has_uid() {
    local name="$1" uid="$2"
    [[ "$(id -u "${name}" 2>/dev/null)" == "${uid}" ]]
}

user_in_group() {
    local name="$1" grp="$2"
    id -nG "${name}" 2>/dev/null | tr ' ' '\n' | grep -qx "${grp}"
}

user_shell_is() {
    local name="$1" shell="$2"
    [[ "$(getent passwd "${name}" | cut -d: -f7)" == "${shell}" ]]
}

user_aging_max_is() {
    local name="$1" maxd="$2"
    chage -l "${name}" 2>/dev/null | grep -qE "Maximum.*: *${maxd}\$"
}
