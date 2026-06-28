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

# Choose a small, universally-available package for the install objective.
if [[ "${RANDOMIZATION:-true}" == "true" ]]; then
    PKG="$(rand_choice tree zip unzip nmap-ncat lsof)"
    REPONAME="labrepo$(rand_name 4)"
else
    PKG="tree"; REPONAME="labrepo"
fi

state_set "${STATE_FILE}" PKG "${PKG}"
state_set "${STATE_FILE}" REPONAME "${REPONAME}"

# Make sure the package is NOT installed yet.
pkg_remove "${PKG}" 2>/dev/null || true
pkg_remove_repo "${REPONAME}" 2>/dev/null || true

log_info "Install package '${PKG}' and define a repository named '${REPONAME}'."
log_success "Lab ready. Read README.md for your task."
