#!/usr/bin/env bash
# cleanup.sh - Top-level convenience wrapper to clean up labs.
#
# Usage:
#   ./cleanup.sh <lab-id>    Clean a single lab.
#   ./cleanup.sh all         Clean every lab.
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lab-engine.sh
source "${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode

target="${1:-all}"

if [[ "${target}" == "all" ]]; then
    while read -r lab; do
        log_info "Cleaning ${lab}"
        run_lab_action "${lab}" cleanup || log_warn "Cleanup issue for ${lab}"
    done < <(list_labs)
    log_success "All labs cleaned."
else
    run_lab_action "${target}" cleanup
fi
