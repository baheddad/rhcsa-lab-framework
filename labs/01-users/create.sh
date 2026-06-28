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
    USERNAME="$(rand_username svc)"
    UID_VAL="$(rand_uid)"
    GROUPNAME="grp$(rand_name 4)"
    MAXDAYS="$(rand_int 30 90)"
else
    USERNAME="svcuser"; UID_VAL=4100; GROUPNAME="svcteam"; MAXDAYS=60
fi

state_set "${STATE_FILE}" USERNAME "${USERNAME}"
state_set "${STATE_FILE}" UID_VAL "${UID_VAL}"
state_set "${STATE_FILE}" GROUPNAME "${GROUPNAME}"
state_set "${STATE_FILE}" MAXDAYS "${MAXDAYS}"

user_make_group "${GROUPNAME}"
user_make_user  "${USERNAME}" "${UID_VAL}" "" "/bin/bash"
user_add_to_groups "${USERNAME}" "${GROUPNAME}"
user_set_aging "${USERNAME}" "${MAXDAYS}"

log_success "Lab ready. Read README.md for your task."
cat << LABTASK

  TASK SUMMARY
  ------------
  A starting account environment has been prepared.
  Open README.md in this lab directory for the exact objectives,
  then run ./verify.sh to grade your work.

LABTASK
