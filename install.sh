#!/usr/bin/env bash
# install.sh - Installer / environment bootstrapper for rhcsa-lab-framework.
#
# Verifies the operating system and Bash version, installs the packages the
# labs rely on, creates the runtime directories and configuration, and makes
# all scripts executable.
#
# Usage: sudo ./install.sh
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lab-engine.sh
source "${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode

# Packages required by the labs (storage, SELinux, firewall, networking).
REQUIRED_PKGS=(
    util-linux       # losetup, mount, blkid
    lvm2             # pvcreate, vgcreate, lvcreate
    xfsprogs         # mkfs.xfs
    e2fsprogs        # mkfs.ext4
    parted           # partitioning
    policycoreutils-python-utils   # semanage
    firewalld        # firewall-cmd
    chrony           # NTP labs
    acl              # setfacl/getfacl
)

check_os() {
    log_info "Checking operating system..."
    if is_rhel_family; then
        local pretty
        pretty="$(grep -E '^PRETTY_NAME=' /etc/os-release 2>/dev/null | cut -d'"' -f2)"
        log_success "Detected RHEL-family OS: ${pretty:-unknown}"
    else
        log_warn "Non-RHEL system detected. The framework targets RHEL 10."
        log_warn "It may still run, but some objectives can't be graded."
    fi
}

check_bash() {
    log_info "Checking Bash version..."
    if (( BASH_VERSINFO[0] < 4 )); then
        log_error "Bash 4.0+ is required (found ${BASH_VERSION})."
        exit 1
    fi
    log_success "Bash ${BASH_VERSION} is sufficient."
}

install_packages() {
    log_info "Installing required packages..."
    if ! require_root; then
        log_warn "Not root; skipping package installation."
        return 0
    fi
    local pm
    pm="$(pkg_manager)"
    if [[ -z "${pm}" ]]; then
        log_warn "No dnf/yum found; skipping package installation."
        return 0
    fi
    pkg_install "${REQUIRED_PKGS[@]}" || log_warn "Some packages could not be installed."
}

create_runtime() {
    log_info "Creating runtime directories..."
    ensure_dir "${LAB_ROOT}"
    ensure_dir "${LAB_DISK_DIR}"
    ensure_dir "${LAB_STATE_DIR}"
    ensure_dir "${PROJECT_ROOT}/logs"
    log_success "Runtime directories ready under ${LAB_ROOT}"
}

set_permissions() {
    log_info "Setting executable permissions on scripts..."
    chmod +x "${PROJECT_ROOT}"/*.sh 2>/dev/null || true
    chmod +x "${PROJECT_ROOT}"/scripts/*.sh 2>/dev/null || true
    chmod +x "${PROJECT_ROOT}"/mock-exams/*.sh 2>/dev/null || true
    find "${PROJECT_ROOT}/labs" -name '*.sh' -exec chmod +x {} + 2>/dev/null || true
    log_success "Permissions set."
}

main() {
    log_banner "Installing rhcsa-lab-framework"
    check_os
    check_bash
    install_packages
    create_runtime
    set_permissions
    log_banner "Installation complete"
    cat << DONE

  Next steps:
    ./lab.sh list                     # see all labs
    sudo ./lab.sh create 01-users     # start a lab
    sudo ./lab.sh verify 01-users     # grade your work
    sudo ./mock-exams/generate-exam.sh # build a random mock exam

DONE
}

main "$@"
