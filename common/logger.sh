#!/usr/bin/env bash
# logger.sh - Structured, levelled logging for the framework.
#
# Provides log_info / log_warn / log_error / log_success / log_debug.
# Every message is timestamped, colourized on the console, and appended in
# plain text to ${LOG_FILE} (default: logs/framework.log).
#
# Depends on: colors.sh
#
# Configuration (read from environment / config.conf):
#   LOG_FILE   - absolute path to the log file.
#   LOG_LEVEL  - one of DEBUG INFO WARN ERROR (default INFO).
#   VERBOSE    - when "true", lowers effective level to DEBUG.

if [[ -n "${__RHCSA_LOGGER_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_LOGGER_SH_LOADED=1

# Ensure colour variables exist even if colors.sh was not pre-sourced.
if [[ -z "${__RHCSA_COLORS_SH_LOADED:-}" ]]; then
    # shellcheck source=colors.sh
    source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/colors.sh"
fi

: "${LOG_FILE:=${LOG_PATH:-${PWD}/logs/framework.log}}"
: "${LOG_LEVEL:=INFO}"

# Map a level name to a numeric priority.
__log_level_value() {
    case "${1^^}" in
        DEBUG)   echo 10 ;;
        INFO)    echo 20 ;;
        WARN|WARNING) echo 30 ;;
        ERROR)   echo 40 ;;
        *)       echo 20 ;;
    esac
}

# Determine whether a message at the given level should be emitted.
__log_should_emit() {
    local msg_level="$1"
    local effective="${LOG_LEVEL}"
    if [[ "${VERBOSE:-false}" == "true" ]]; then
        effective="DEBUG"
    fi
    [[ "$(__log_level_value "${msg_level}")" -ge "$(__log_level_value "${effective}")" ]]
}

# Ensure the directory for the log file exists.
__log_ensure_dir() {
    local dir
    dir="$(dirname "${LOG_FILE}")"
    [[ -d "${dir}" ]] || mkdir -p "${dir}" 2>/dev/null || true
}

# Core logging function.
# Arguments: <LEVEL> <COLOR> <MESSAGE...>
__log_emit() {
    local level="$1"; shift
    local color="$1"; shift
    local message="$*"
    local ts
    ts="$(date '+%Y-%m-%d %H:%M:%S')"

    __log_should_emit "${level}" || return 0

    # Console (stderr so stdout stays parseable for callers).
    printf '%b[%s]%b %b%-7s%b %s\n' \
        "${C_DIM}" "${ts}" "${C_RESET}" \
        "${color}" "${level}" "${C_RESET}" \
        "${message}" >&2

    # Plain-text file log.
    __log_ensure_dir
    printf '[%s] %-7s %s\n' "${ts}" "${level}" "${message}" >> "${LOG_FILE}" 2>/dev/null || true
}

log_debug()   { __log_emit "DEBUG"   "${C_DIM}"          "$@"; }
log_info()    { __log_emit "INFO"    "${C_BRIGHT_BLUE}"  "$@"; }
log_warn()    { __log_emit "WARNING" "${C_BRIGHT_YELLOW}" "$@"; }
log_error()   { __log_emit "ERROR"   "${C_BRIGHT_RED}"   "$@"; }
log_success() { __log_emit "SUCCESS" "${C_BRIGHT_GREEN}" "$@"; }

# Print a visual section banner to stdout (not logged at INFO noise level).
log_banner() {
    local title="$*"
    printf '%b%s%b\n' "${C_BOLD}${C_CYAN}" "============================================================" "${C_RESET}"
    printf '%b %s%b\n'  "${C_BOLD}${C_CYAN}" "${title}" "${C_RESET}"
    printf '%b%s%b\n' "${C_BOLD}${C_CYAN}" "============================================================" "${C_RESET}"
}

export LOG_FILE LOG_LEVEL
