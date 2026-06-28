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
USERNAME="$(state_get "${STATE_FILE}" USERNAME || echo svcuser)"
UID_VAL="$(state_get "${STATE_FILE}" UID_VAL || echo 4100)"
GROUPNAME="$(state_get "${STATE_FILE}" GROUPNAME || echo svcteam)"
MAXDAYS="$(state_get "${STATE_FILE}" MAXDAYS || echo 60)"

check "User ${USERNAME} exists"            user_exists "${USERNAME}"
check "User ${USERNAME} has UID ${UID_VAL}" user_has_uid "${USERNAME}" "${UID_VAL}"
check "Group ${GROUPNAME} exists"          group_exists "${GROUPNAME}"
check "User in group ${GROUPNAME}"         user_in_group "${USERNAME}" "${GROUPNAME}"
check "Login shell is /bin/bash"           user_shell_is "${USERNAME}" "/bin/bash"
check "Password max age is ${MAXDAYS}"     user_aging_max_is "${USERNAME}" "${MAXDAYS}"

report_score
