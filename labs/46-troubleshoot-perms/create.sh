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

BASE="${LAB_ROOT}/${LAB_ID}"
if [[ "${RANDOMIZATION:-true}" == "true" ]]; then
    TARGET_DIR="${BASE}/data_$(rand_name 5)"
    OWNER_USER="$(rand_username fs)"
    OWNER_GROUP="fsg$(rand_name 4)"
    MODE="$(rand_choice 2770 0750 0755 0700)"
else
    TARGET_DIR="${BASE}/data_fixed"; OWNER_USER="fsuser"; OWNER_GROUP="fsgroup"; MODE=0750
fi

state_set "${STATE_FILE}" TARGET_DIR "${TARGET_DIR}"
state_set "${STATE_FILE}" OWNER_USER "${OWNER_USER}"
state_set "${STATE_FILE}" OWNER_GROUP "${OWNER_GROUP}"
state_set "${STATE_FILE}" MODE "${MODE}"

user_make_group "${OWNER_GROUP}"
user_make_user "${OWNER_USER}"
user_add_to_groups "${OWNER_USER}" "${OWNER_GROUP}"
ensure_dir "${BASE}"
# Seed a directory with deliberately wrong ownership/mode for the student.
fs_make_dir "${TARGET_DIR}" root root 0777
fs_make_file "${TARGET_DIR}/sample.txt" "rhcsa practice" root root 0666

log_success "Lab ready. Read README.md for your task."
