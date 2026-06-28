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
MOUNTPT="$(state_get "${STATE_FILE}" MOUNTPT)"

check "Mount point ${MOUNTPT} exists"   test -d "${MOUNTPT}"
check "Filesystem mounted at ${MOUNTPT}" storage_is_mounted "${MOUNTPT}"
check "Filesystem type is XFS"           storage_fstype_is "${MOUNTPT}" xfs
check "Mount is persistent in fstab"     storage_in_fstab "${MOUNTPT}"

report_score
