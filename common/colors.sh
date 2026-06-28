#!/usr/bin/env bash
# colors.sh - Centralized ANSI color and styling definitions.
#
# Colour-aware: if stdout is not a TTY or NO_COLOR is set, all escape
# sequences collapse to empty strings so that piped output and logs stay clean.
#
# Usage:
#   source "${COMMON_DIR}/colors.sh"
#   printf '%bHello%b\n' "${C_GREEN}" "${C_RESET}"

if [[ -n "${__RHCSA_COLORS_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_COLORS_SH_LOADED=1

__colors_enabled() {
    [[ -n "${NO_COLOR:-}" ]] && return 1
    [[ "${FORCE_COLOR:-}" == "1" ]] && return 0
    [[ -t 1 ]] && return 0
    return 1
}

if __colors_enabled; then
    C_RESET=$'\033[0m';       C_BOLD=$'\033[1m'
    C_DIM=$'\033[2m';         C_UNDERLINE=$'\033[4m'
    C_BLACK=$'\033[0;30m';    C_RED=$'\033[0;31m'
    C_GREEN=$'\033[0;32m';    C_YELLOW=$'\033[0;33m'
    C_BLUE=$'\033[0;34m';     C_MAGENTA=$'\033[0;35m'
    C_CYAN=$'\033[0;36m';     C_WHITE=$'\033[0;37m'
    C_BRIGHT_RED=$'\033[1;31m';   C_BRIGHT_GREEN=$'\033[1;32m'
    C_BRIGHT_YELLOW=$'\033[1;33m';C_BRIGHT_BLUE=$'\033[1;34m'
    C_BRIGHT_CYAN=$'\033[1;36m'
else
    C_RESET="";C_BOLD="";C_DIM="";C_UNDERLINE=""
    C_BLACK="";C_RED="";C_GREEN="";C_YELLOW="";C_BLUE="";C_MAGENTA="";C_CYAN="";C_WHITE=""
    C_BRIGHT_RED="";C_BRIGHT_GREEN="";C_BRIGHT_YELLOW="";C_BRIGHT_BLUE="";C_BRIGHT_CYAN=""
fi

export C_RESET C_BOLD C_DIM C_UNDERLINE
export C_BLACK C_RED C_GREEN C_YELLOW C_BLUE C_MAGENTA C_CYAN C_WHITE
export C_BRIGHT_RED C_BRIGHT_GREEN C_BRIGHT_YELLOW C_BRIGHT_BLUE C_BRIGHT_CYAN
