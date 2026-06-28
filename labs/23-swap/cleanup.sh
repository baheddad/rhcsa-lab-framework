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

DISKNAME="$(state_get "${STATE_FILE}" DISKNAME || true)"
MOUNTPT="$(state_get "${STATE_FILE}" MOUNTPT || true)"
LOOP_DEV="$(state_get "${STATE_FILE}" LOOP_DEV || true)"

[[ -n "${MOUNTPT}" ]] && storage_umount "${MOUNTPT}"
# Tear down any LVM that may have been created on the loop device.
if [[ -n "${LOOP_DEV}" ]]; then
    while read -r vg; do
        if [[ -n "${vg}" ]]; then
            vgchange -an "${vg}" >/dev/null 2>&1 || true
            vgremove -f "${vg}" >/dev/null 2>&1 || true
        fi
    done < <(pvs --noheadings -o vg_name "${LOOP_DEV}" 2>/dev/null | tr -d ' ')
    pvremove -ff -y "${LOOP_DEV}" >/dev/null 2>&1 || true
    swapoff "${LOOP_DEV}" >/dev/null 2>&1 || true
fi
if [[ -n "${MOUNTPT}" && -d "${MOUNTPT}" ]]; then rmdir "${MOUNTPT}" 2>/dev/null || true; fi
[[ -n "${DISKNAME}" ]] && storage_destroy_loop "${DISKNAME}"
rm -f "${STATE_FILE}"
log_success "Lab ${LAB_ID} cleaned."
