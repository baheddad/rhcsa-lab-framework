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

if [[ "${RANDOMIZATION:-true}" == "true" ]]; then
    HOSTALIAS="node$(rand_name 4)"
    HOSTIP="192.168.$(rand_int 100 200).$(rand_int 2 254)"
else
    HOSTALIAS="labnode"; HOSTIP="192.168.150.10"
fi

state_set "${STATE_FILE}" HOSTALIAS "${HOSTALIAS}"
state_set "${STATE_FILE}" HOSTIP "${HOSTIP}"

log_info "Target host alias: ${HOSTALIAS}  IP: ${HOSTIP}"
log_success "Lab ready. Read README.md for your task."
