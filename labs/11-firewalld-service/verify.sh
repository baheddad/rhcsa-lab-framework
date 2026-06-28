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
SERVICE="$(state_get "${STATE_FILE}" SERVICE)"
PORTNUM="$(state_get "${STATE_FILE}" PORTNUM)"

if fw_available; then
    check "firewalld permits service ${SERVICE}" fw_service_enabled "${SERVICE}" public
    check "firewalld permits port ${PORTNUM}/tcp" fw_port_enabled "${PORTNUM}" tcp public
else
    log_warn "firewalld is not active; objective cannot be graded."
    check "firewalld active" false
fi

report_score
