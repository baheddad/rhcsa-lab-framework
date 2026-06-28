#!/usr/bin/env bash
# reset.sh - Restore the host to a clean state.
#
# Runs cleanup for every lab, tears down any leftover loopback devices, removes
# framework state, and truncates logs. Use this between practice sessions.
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lab-engine.sh
source "${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode

require_root || { log_error "reset.sh must be run as root."; exit 1; }

log_banner "Resetting rhcsa-lab-framework to a clean state"

# 1. Clean up every lab using its own cleanup logic.
while read -r lab; do
    log_info "Cleanup: ${lab}"
    run_lab_action "${lab}" cleanup || log_warn "Cleanup issue for ${lab}"
done < <(list_labs)

# 2. Detach any stray loopback devices backed by our disk directory.
if [[ -d "${LAB_DISK_DIR:-}" ]]; then
    for img in "${LAB_DISK_DIR}"/*.img; do
        [[ -e "${img}" ]] || continue
        while read -r loop; do
            [[ -n "${loop}" ]] || continue
            losetup -d "${loop}" 2>/dev/null || true
        done < <(losetup -j "${img}" 2>/dev/null | cut -d: -f1)
        rm -f "${img}"
    done
fi

# 3. Remove framework runtime state.
if [[ -n "${LAB_STATE_DIR:-}" && -d "${LAB_STATE_DIR}" ]]; then
    rm -rf "${LAB_STATE_DIR:?}/"* 2>/dev/null || true
fi
if [[ -n "${LAB_ROOT:-}" && -d "${LAB_ROOT}" ]]; then
    find "${LAB_ROOT}" -mindepth 1 -maxdepth 1 -type d -name '[0-9]*' -exec rm -rf {} + 2>/dev/null || true
fi

# 4. Truncate the log file.
: > "${LOG_FILE}" 2>/dev/null || true

log_success "Reset complete. The system is back to a clean state."
