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

OWNER_USER="$(state_get "${STATE_FILE}" OWNER_USER || true)"
OWNER_GROUP="$(state_get "${STATE_FILE}" OWNER_GROUP || true)"
BASE="${LAB_ROOT}/${LAB_ID}"

[[ -d "${BASE}" ]] && rm -rf "${BASE}"
[[ -n "${OWNER_USER}" ]] && user_delete "${OWNER_USER}"
[[ -n "${OWNER_GROUP}" ]] && user_delete_group "${OWNER_GROUP}"
rm -f "${STATE_FILE}"
log_success "Lab ${LAB_ID} cleaned."
