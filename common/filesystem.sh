#!/usr/bin/env bash
# filesystem.sh - Helpers for files, directories, permissions, ACLs, links.
#
# Depends on: functions.sh (for logging). Source functions.sh first.

if [[ -n "${__RHCSA_FILESYSTEM_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_FILESYSTEM_SH_LOADED=1

# Create a directory tree with a given owner, group and mode.
fs_make_dir() {
    local path="$1" owner="${2:-root}" group="${3:-root}" mode="${4:-0755}"
    mkdir -p "${path}"
    chown "${owner}:${group}" "${path}"
    chmod "${mode}" "${path}"
    log_debug "Directory ${path} (${owner}:${group} ${mode})"
}

# Create a file with content, owner, group and mode.
fs_make_file() {
    local path="$1" content="$2" owner="${3:-root}" group="${4:-root}" mode="${5:-0644}"
    printf '%s\n' "${content}" > "${path}"
    chown "${owner}:${group}" "${path}"
    chmod "${mode}" "${path}"
    log_debug "File ${path} (${owner}:${group} ${mode})"
}

# Set a POSIX ACL entry on a path.
# Usage: fs_set_acl <path> u|g <name> <perms e.g. rwx>
fs_set_acl() {
    local path="$1" type="$2" name="$3" perms="$4"
    setfacl -m "${type}:${name}:${perms}" "${path}"
    log_debug "ACL ${type}:${name}:${perms} on ${path}"
}

# Verify an ACL entry exists. Returns 0 if present.
fs_check_acl() {
    local path="$1" type="$2" name="$3" perms="$4"
    getfacl -p "${path}" 2>/dev/null | grep -qE "^${type}:${name}:${perms}\$"
}

# Verify a path has a specific octal mode.
fs_check_mode() {
    local path="$1" expected="$2"
    local actual
    actual="$(stat -c '%a' "${path}" 2>/dev/null)" || return 1
    # Normalize leading zeros for comparison.
    [[ "$(( 8#${actual} ))" -eq "$(( 8#${expected} ))" ]]
}

# Verify owner:group of a path.
fs_check_owner() {
    local path="$1" owner="$2" group="$3"
    local o g
    o="$(stat -c '%U' "${path}" 2>/dev/null)" || return 1
    g="$(stat -c '%G' "${path}" 2>/dev/null)" || return 1
    [[ "${o}" == "${owner}" && "${g}" == "${group}" ]]
}

# Create a symbolic link.
fs_symlink() {
    local target="$1" link="$2"
    ln -sfn "${target}" "${link}"
    log_debug "Symlink ${link} -> ${target}"
}

# Create a hard link.
fs_hardlink() {
    local target="$1" link="$2"
    ln -f "${target}" "${link}"
    log_debug "Hardlink ${link} => ${target}"
}

# Set the sticky bit / setgid on a directory (common in collaborative dirs).
fs_set_setgid() { chmod g+s "$1"; }
fs_set_sticky() { chmod +t "$1"; }
