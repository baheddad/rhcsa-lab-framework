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
HOSTALIAS="$(state_get "${STATE_FILE}" HOSTALIAS)"
HOSTIP="$(state_get "${STATE_FILE}" HOSTIP)"

check "Host entry for ${HOSTALIAS} exists" net_host_entry_exists "${HOSTALIAS}"
check "Resolves to ${HOSTIP}"              grep -qE "^${HOSTIP}[[:space:]]+.*${HOSTALIAS}" /etc/hosts

report_score
