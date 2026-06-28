#!/usr/bin/env bash
# functions.sh - General-purpose helper functions shared by all scripts.
#
# This is the central utility library. It bootstraps strict mode, loads the
# other common libraries, exposes randomization helpers used by lab engines,
# and provides verification primitives (check / report_score).
#
# Depends on: colors.sh, logger.sh

if [[ -n "${__RHCSA_FUNCTIONS_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_FUNCTIONS_SH_LOADED=1

# ---------------------------------------------------------------------------
# Path resolution
# ---------------------------------------------------------------------------
# COMMON_DIR is the directory containing this file.
COMMON_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# PROJECT_ROOT is one level up from common/.
PROJECT_ROOT="$(cd "${COMMON_DIR}/.." && pwd)"
export COMMON_DIR PROJECT_ROOT

# ---------------------------------------------------------------------------
# Load sibling libraries
# ---------------------------------------------------------------------------
# shellcheck source=colors.sh
source "${COMMON_DIR}/colors.sh"
# shellcheck source=logger.sh
source "${COMMON_DIR}/logger.sh"

# ---------------------------------------------------------------------------
# Configuration loading
# ---------------------------------------------------------------------------
# Load the project configuration file if present. Values already set in the
# environment take precedence (config uses ":=" style defaults).
load_config() {
    local cfg="${1:-${PROJECT_ROOT}/config/config.conf}"
    if [[ -f "${cfg}" ]]; then
        # shellcheck disable=SC1090
        source "${cfg}"
        log_debug "Loaded configuration from ${cfg}"
    else
        log_debug "No configuration file at ${cfg}; using defaults"
    fi
}

# ---------------------------------------------------------------------------
# Strict mode + error trapping
# ---------------------------------------------------------------------------
# Call once at the top of an executable script (after sourcing this file).
enable_strict_mode() {
    set -Eeuo pipefail
    trap '__on_error $? $LINENO "${BASH_COMMAND}"' ERR
}

__on_error() {
    local exit_code="$1" line="$2" cmd="$3"
    log_error "Command failed (exit ${exit_code}) at line ${line}: ${cmd}"
}

# ---------------------------------------------------------------------------
# Privilege + environment checks
# ---------------------------------------------------------------------------
require_root() {
    if [[ "${EUID}" -ne 0 ]]; then
        log_error "This operation requires root privileges. Re-run with sudo."
        return 1
    fi
    return 0
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

require_commands() {
    local missing=()
    local cmd
    for cmd in "$@"; do
        command_exists "${cmd}" || missing+=("${cmd}")
    done
    if [[ "${#missing[@]}" -gt 0 ]]; then
        log_error "Missing required commands: ${missing[*]}"
        return 1
    fi
    return 0
}

# Confirm we are on a supported RHEL-family platform.
is_rhel_family() {
    [[ -f /etc/redhat-release ]] || grep -qiE 'rhel|centos|rocky|almalinux|fedora' /etc/os-release 2>/dev/null
}

# ---------------------------------------------------------------------------
# Randomization helpers (used to prevent memorization across lab runs)
# ---------------------------------------------------------------------------
# Return a random integer in [min, max].
rand_int() {
    local min="$1" max="$2" range
    range=$(( max - min + 1 ))
    echo $(( (RANDOM % range) + min ))
}

# Pick one element from the supplied arguments at random.
rand_choice() {
    local count=$#
    local idx
    idx=$(( RANDOM % count ))
    eval "echo \"\${$(( idx + 1 ))}\""
}

# Generate a random lowercase alphabetic string of given length (default 6).
rand_name() {
    local length="${1:-6}"
    local chars="abcdefghijklmnopqrstuvwxyz"
    local out="" i c
    for (( i = 0; i < length; i++ )); do
        c="${chars:$(( RANDOM % ${#chars} )):1}"
        out+="${c}"
    done
    echo "${out}"
}

# Generate a random username with a recognizable prefix.
rand_username() {
    local prefix="${1:-user}"
    echo "${prefix}$(rand_name 4)"
}

# Generate a random unprivileged UID/GID in a safe high range.
rand_uid() {
    rand_int 3000 6000
}

# Random TCP port in the registered/dynamic-safe range, avoiding common ones.
rand_port() {
    rand_int 10000 19999
}

# Random size in MiB for volumes.
rand_size_mb() {
    local min="${1:-256}" max="${2:-1024}"
    rand_int "${min}" "${max}"
}

# Persist a key=value pair into a lab state file for later cleanup/verify.
# Usage: state_set <state_file> KEY VALUE
state_set() {
    local file="$1" key="$2" value="$3"
    [[ -d "$(dirname "${file}")" ]] || mkdir -p "$(dirname "${file}")"
    # Remove any existing entry for this key, then append.
    if [[ -f "${file}" ]]; then
        grep -v "^${key}=" "${file}" > "${file}.tmp" 2>/dev/null || true
        mv "${file}.tmp" "${file}"
    fi
    printf '%s=%s\n' "${key}" "${value}" >> "${file}"
}

# Read a value from a lab state file. Usage: state_get <state_file> KEY
state_get() {
    local file="$1" key="$2"
    [[ -f "${file}" ]] || return 1
    local line
    line="$(grep "^${key}=" "${file}" | tail -n1)" || return 1
    [[ -n "${line}" ]] || return 1
    echo "${line#*=}"
}

# ---------------------------------------------------------------------------
# Verification primitives
# ---------------------------------------------------------------------------
# These globals accumulate results across check() calls within a verify.sh.
VERIFY_PASS_COUNT=0
VERIFY_TOTAL_COUNT=0

verify_reset() {
    VERIFY_PASS_COUNT=0
    VERIFY_TOTAL_COUNT=0
}

# check <description> <command...>
# Runs the command; prints PASS/FAIL with the description; updates counters.
check() {
    local desc="$1"; shift
    VERIFY_TOTAL_COUNT=$(( VERIFY_TOTAL_COUNT + 1 ))
    if "$@" >/dev/null 2>&1; then
        VERIFY_PASS_COUNT=$(( VERIFY_PASS_COUNT + 1 ))
        printf '%bPASS%b %s\n' "${C_BRIGHT_GREEN}" "${C_RESET}" "${desc}"
        return 0
    else
        printf '%bFAIL%b %s\n' "${C_BRIGHT_RED}" "${C_RESET}" "${desc}"
        return 1
    fi
}

# check_eval <description> <bash-expression-string>
# Like check() but evaluates a shell expression (useful for pipelines/tests).
check_eval() {
    local desc="$1" expr="$2"
    VERIFY_TOTAL_COUNT=$(( VERIFY_TOTAL_COUNT + 1 ))
    if eval "${expr}" >/dev/null 2>&1; then
        VERIFY_PASS_COUNT=$(( VERIFY_PASS_COUNT + 1 ))
        printf '%bPASS%b %s\n' "${C_BRIGHT_GREEN}" "${C_RESET}" "${desc}"
        return 0
    else
        printf '%bFAIL%b %s\n' "${C_BRIGHT_RED}" "${C_RESET}" "${desc}"
        return 1
    fi
}

# Print the final score line and set the exit status accordingly.
report_score() {
    printf '\n%bScore%b\n' "${C_BOLD}" "${C_RESET}"
    if [[ "${VERIFY_PASS_COUNT}" -eq "${VERIFY_TOTAL_COUNT}" && "${VERIFY_TOTAL_COUNT}" -gt 0 ]]; then
        printf '%b%d / %d%b\n' "${C_BRIGHT_GREEN}" "${VERIFY_PASS_COUNT}" "${VERIFY_TOTAL_COUNT}" "${C_RESET}"
        return 0
    else
        printf '%b%d / %d%b\n' "${C_BRIGHT_YELLOW}" "${VERIFY_PASS_COUNT}" "${VERIFY_TOTAL_COUNT}" "${C_RESET}"
        return 1
    fi
}

# ---------------------------------------------------------------------------
# Misc helpers
# ---------------------------------------------------------------------------
# Safely create a directory and log it.
ensure_dir() {
    local dir="$1"
    if [[ ! -d "${dir}" ]]; then
        mkdir -p "${dir}"
        log_debug "Created directory ${dir}"
    fi
}

# Backup a file once (keeps a .orig the first time it is touched).
backup_once() {
    local file="$1"
    if [[ -f "${file}" && ! -f "${file}.rhcsa.orig" ]]; then
        cp -a "${file}" "${file}.rhcsa.orig"
        log_debug "Backed up ${file} -> ${file}.rhcsa.orig"
    fi
}

# Restore a file previously backed up with backup_once.
restore_backup() {
    local file="$1"
    if [[ -f "${file}.rhcsa.orig" ]]; then
        mv -f "${file}.rhcsa.orig" "${file}"
        log_debug "Restored ${file} from backup"
    fi
}

export -f rand_int rand_choice rand_name rand_username rand_uid rand_port rand_size_mb 2>/dev/null || true
