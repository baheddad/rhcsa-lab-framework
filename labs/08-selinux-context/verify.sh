#!/usr/bin/env bash
# verify.sh - Auto-generated lab script. Part of rhcsa-lab-framework.
#
# This script follows the universal lab interface. It sources the shared lab
# engine, which loads configuration and every common library, then performs
# the verify phase for this lab.
set -Eeuo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB_ID="$(basename "${LAB_DIR}")"
PROJECT_ROOT="$(cd "${LAB_DIR}/../.." && pwd)"
# shellcheck source=/dev/null
source "${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode

STATE_FILE="$(lab_state_file "${LAB_ID}")"

verify_reset
WEBDIR="$(state_get "${STATE_FILE}" WEBDIR)"
SETYPE="$(state_get "${STATE_FILE}" SETYPE)"

if se_available; then
    check "Directory exists"                  test -d "${WEBDIR}"
    check "SELinux context is ${SETYPE}"      se_context_is "${WEBDIR}" "${SETYPE}"
else
    log_warn "SELinux is disabled on this host; objective cannot be graded."
    check "SELinux available"                 false
fi

report_score
