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
require_commands losetup mkfs.xfs parted blkid || {
    log_error "Storage tooling missing; install util-linux, xfsprogs, parted."
    exit 1
}

if [[ "${RANDOMIZATION:-true}" == "true" ]]; then
    DISKNAME="${LAB_ID}-$(rand_name 4)"
    SIZE_MB="$(rand_size_mb 512 1536)"
    MOUNTPT="/mnt/lab_$(rand_name 5)"
    FSLABEL="LAB$(rand_name 3 | tr '[:lower:]' '[:upper:]')"
else
    DISKNAME="${LAB_ID}-disk"; SIZE_MB=768; MOUNTPT="/mnt/lab_fixed"; FSLABEL="LABDATA"
fi

LOOP_DEV="$(storage_create_loop "${DISKNAME}" "${SIZE_MB}")"

state_set "${STATE_FILE}" DISKNAME "${DISKNAME}"
state_set "${STATE_FILE}" LOOP_DEV "${LOOP_DEV}"
state_set "${STATE_FILE}" MOUNTPT "${MOUNTPT}"
state_set "${STATE_FILE}" FSLABEL "${FSLABEL}"
state_set "${STATE_FILE}" SIZE_MB "${SIZE_MB}"

log_info "Backing device for this lab: ${LOOP_DEV} (${SIZE_MB} MiB)"
log_success "Lab ready. Read README.md for your task."
