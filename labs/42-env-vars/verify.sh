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
TARGET_DIR="$(state_get "${STATE_FILE}" TARGET_DIR)"
OWNER_USER="$(state_get "${STATE_FILE}" OWNER_USER)"
OWNER_GROUP="$(state_get "${STATE_FILE}" OWNER_GROUP)"
MODE="$(state_get "${STATE_FILE}" MODE)"

check "Directory ${TARGET_DIR} exists"   test -d "${TARGET_DIR}"
check "Owner is ${OWNER_USER}:${OWNER_GROUP}" fs_check_owner "${TARGET_DIR}" "${OWNER_USER}" "${OWNER_GROUP}"
check "Mode is ${MODE}"                   fs_check_mode "${TARGET_DIR}" "${MODE}"

report_score
