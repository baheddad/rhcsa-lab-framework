#!/usr/bin/env bash
# create.sh - Auto-generated lab script. Part of rhcsa-lab-framework.
#
# This script follows the universal lab interface. It sources the shared lab
# engine, which loads configuration and every common library, then performs
# the create phase for this lab.
set -Eeuo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB_ID="$(basename "${LAB_DIR}")"
PROJECT_ROOT="$(cd "${LAB_DIR}/../.." && pwd)"
# shellcheck source=/dev/null
source "${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode

STATE_FILE="$(lab_state_file "${LAB_ID}")"

log_banner "Creating lab: ${LAB_ID}"
require_root || exit 1
fw_ensure_running

if [[ "${RANDOMIZATION:-true}" == "true" ]]; then
    SERVICE="$(rand_choice http https ftp ntp dns)"
    PORTNUM="$(rand_port)"
else
    SERVICE="http"; PORTNUM=11000
fi

state_set "${STATE_FILE}" SERVICE "${SERVICE}"
state_set "${STATE_FILE}" PORTNUM "${PORTNUM}"

# Ensure they start CLOSED so the student must open them.
fw_remove_service "${SERVICE}" public 2>/dev/null || true
fw_remove_port "${PORTNUM}" tcp public 2>/dev/null || true

log_info "Open service '${SERVICE}' and TCP port ${PORTNUM} in the public zone."
log_success "Lab ready. Read README.md for your task."
