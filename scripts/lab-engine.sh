#!/usr/bin/env bash
# lab-engine.sh - Shared engine sourced by every top-level command and lab.
#
# Responsibilities:
#   * Resolve project paths.
#   * Load configuration and all common libraries in the right order.
#   * Provide lab discovery (list_labs) and dispatch (run_lab_action).
#
# Source this near the top of any script:
#   source "${PROJECT_ROOT}/scripts/lab-engine.sh"

if [[ -n "${__RHCSA_LAB_ENGINE_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_LAB_ENGINE_LOADED=1

# Resolve PROJECT_ROOT from this file's location (scripts/ is one level down).
__ENGINE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${__ENGINE_DIR}/.." && pwd)"
COMMON_DIR="${PROJECT_ROOT}/common"
LABS_DIR="${PROJECT_ROOT}/labs"
export PROJECT_ROOT COMMON_DIR LABS_DIR

# Load the core library (which itself loads colors + logger).
# shellcheck source=../common/functions.sh
source "${COMMON_DIR}/functions.sh"

# Load configuration before the remaining libraries so paths are set.
load_config "${PROJECT_ROOT}/config/config.conf"

# Point logging at the configured file now that config is loaded.
LOG_FILE="${LOG_PATH:-${PROJECT_ROOT}/logs/framework.log}"
export LOG_FILE

# Load the rest of the domain libraries.
for __lib in filesystem users storage network packages selinux firewall systemd; do
    # shellcheck disable=SC1090
    source "${COMMON_DIR}/${__lib}.sh"
done
unset __lib

# Ensure runtime directories exist.
ensure_dir "${LAB_ROOT:-/var/lib/rhcsa-lab}"
ensure_dir "${LAB_STATE_DIR:-${LAB_ROOT}/state}"
ensure_dir "$(dirname "${LOG_FILE}")"

# ---------------------------------------------------------------------------
# Lab discovery and dispatch
# ---------------------------------------------------------------------------
# Print all available lab IDs (directory names), sorted.
list_labs() {
    find "${LABS_DIR}" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | sort
}

# Return 0 if a lab directory exists.
lab_exists() {
    [[ -d "${LABS_DIR}/$1" ]]
}

# Path to a lab's state file.
lab_state_file() {
    echo "${LAB_STATE_DIR:-${LAB_ROOT}/state}/$1.state"
}

# Run an action (create|cleanup|verify) for a given lab id.
run_lab_action() {
    local lab="$1" action="$2"
    if ! lab_exists "${lab}"; then
        log_error "Unknown lab: ${lab}"
        return 1
    fi
    local script="${LABS_DIR}/${lab}/${action}.sh"
    if [[ ! -x "${script}" && ! -f "${script}" ]]; then
        log_error "Lab ${lab} has no ${action}.sh"
        return 1
    fi
    log_debug "Dispatching ${action} for lab ${lab}"
    bash "${script}"
}

# Pretty-print the catalog of labs with their titles (from README first line).
print_catalog() {
    local lab title readme
    log_banner "Available RHCSA Labs"
    while read -r lab; do
        readme="${LABS_DIR}/${lab}/README.md"
        if [[ -f "${readme}" ]]; then
            title="$(grep -m1 '^# ' "${readme}" | sed 's/^# //')"
        else
            title=""
        fi
        printf '%b%-28s%b %s\n' "${C_CYAN}" "${lab}" "${C_RESET}" "${title}"
    done < <(list_labs)
}
