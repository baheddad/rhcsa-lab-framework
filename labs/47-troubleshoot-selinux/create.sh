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
    WEBDIR="${BASE}/web_$(rand_name 5)"
else
    WEBDIR="${BASE}/web_fixed"
fi
SETYPE="httpd_sys_content_t"

state_set "${STATE_FILE}" WEBDIR "${WEBDIR}"
state_set "${STATE_FILE}" SETYPE "${SETYPE}"

ensure_dir "${WEBDIR}"
# Give it a deliberately wrong context to be corrected by the student.
if se_available; then
    semanage fcontext -a -t default_t "${WEBDIR}(/.*)?" 2>/dev/null || true
    restorecon -R "${WEBDIR}" >/dev/null 2>&1 || true
fi
echo "rhcsa selinux lab" > "${WEBDIR}/index.html"

log_info "Directory needing context ${SETYPE}: ${WEBDIR}"
log_success "Lab ready. Read README.md for your task."
