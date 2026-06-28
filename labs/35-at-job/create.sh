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
    SVCNAME="labsvc$(rand_name 4)"
    MARKER="${LAB_ROOT}/${LAB_ID}/marker_$(rand_name 5)"
else
    SVCNAME="labsvcfixed"; MARKER="${LAB_ROOT}/${LAB_ID}/marker_fixed"
fi
ensure_dir "$(dirname "${MARKER}")"

state_set "${STATE_FILE}" SVCNAME "${SVCNAME}"
state_set "${STATE_FILE}" MARKER "${MARKER}"

log_info "Create, enable and start a service named '${SVCNAME}'"
log_info "Its ExecStart must create the marker file: ${MARKER}"
log_success "Lab ready. Read README.md for your task."
