#!/usr/bin/env bash
# packages.sh - Helpers for dnf package and repository management.
#
# Depends on: functions.sh. Source functions.sh first.

if [[ -n "${__RHCSA_PACKAGES_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_PACKAGES_SH_LOADED=1

# Detect the available package manager (dnf preferred, yum fallback).
pkg_manager() {
    if command_exists dnf; then echo dnf
    elif command_exists yum; then echo yum
    else echo ""; fi
}

# Install one or more packages (best-effort; logs failures).
pkg_install() {
    local pm; pm="$(pkg_manager)"
    [[ -n "${pm}" ]] || { log_error "No package manager found"; return 1; }
    if "${pm}" install -y "$@" >/dev/null 2>&1; then
        log_info "Installed: $*"
    else
        log_warn "Could not install (offline?): $*"
    fi
}

# Remove one or more packages.
pkg_remove() {
    local pm; pm="$(pkg_manager)"
    [[ -n "${pm}" ]] || return 1
    "${pm}" remove -y "$@" >/dev/null 2>&1 || true
    log_info "Removed: $*"
}

# Create a (dummy) local repository definition file for repo-management labs.
pkg_make_repo() {
    local name="$1" baseurl="$2"
    local file="/etc/yum.repos.d/${name}.repo"
    backup_once "${file}"
    cat > "${file}" << REPO
[${name}]
name=${name}
baseurl=${baseurl}
enabled=1
gpgcheck=0
REPO
    log_info "Created repository ${name} (${file})"
}

pkg_remove_repo() {
    local name="$1"
    local file="/etc/yum.repos.d/${name}.repo"
    [[ -f "${file}" ]] && rm -f "${file}" && log_info "Removed repository ${name}"
}

# ----- Verification helpers -----
pkg_is_installed()   { rpm -q "$1" >/dev/null 2>&1; }
pkg_repo_exists()    { [[ -f "/etc/yum.repos.d/$1.repo" ]]; }
pkg_repo_enabled() {
    local name="$1"
    grep -A10 "^\[${name}\]" "/etc/yum.repos.d/${name}.repo" 2>/dev/null | grep -qE '^enabled=1'
}
