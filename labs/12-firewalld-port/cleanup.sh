#!/usr/bin/env bash
# cleanup.sh - Auto-generated lab script. Part of rhcsa-lab-framework.
#
# This script follows the universal lab interface. It sources the shared lab
# engine, which loads configuration and every common library, then performs
# the cleanup phase for this lab.
set -Eeuo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB_ID="$(basename "${LAB_DIR}")"
PROJECT_ROOT="$(cd "${LAB_DIR}/../.." && pwd)"
# shellcheck source=/dev/null
source "${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode

STATE_FILE="$(lab_state_file "${LAB_ID}")"

log_banner "Cleaning up lab: ${LAB_ID}"
require_root || exit 1

SERVICE="$(state_get "${STATE_FILE}" SERVICE || true)"
PORTNUM="$(state_get "${STATE_FILE}" PORTNUM || true)"
[[ -n "${SERVICE}" ]] && fw_remove_service "${SERVICE}" public
[[ -n "${PORTNUM}" ]] && fw_remove_port "${PORTNUM}" tcp public
rm -f "${STATE_FILE}"
log_success "Lab ${LAB_ID} cleaned."
