#!/usr/bin/env bash
# verify.sh - Top-level convenience wrapper to grade a lab (or all labs).
#
# Usage:
#   ./verify.sh <lab-id>     Grade a single lab.
#   ./verify.sh all          Grade every lab and print an aggregate summary.
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lab-engine.sh
source "${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode

target="${1:-}"

if [[ -z "${target}" ]]; then
    log_error "Usage: ./verify.sh <lab-id|all>"
    exit 1
fi

if [[ "${target}" == "all" ]]; then
    total=0; passed=0
    while read -r lab; do
        log_banner "Verifying ${lab}"
        if run_lab_action "${lab}" verify; then
            passed=$(( passed + 1 ))
        fi
        total=$(( total + 1 ))
    done < <(list_labs)
    printf '\n%bAggregate:%b %d / %d labs fully passed\n' \
        "${C_BOLD}" "${C_RESET}" "${passed}" "${total}"
else
    run_lab_action "${target}" verify
fi
