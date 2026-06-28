#!/usr/bin/env bash
# generate-exam.sh - Mock RHCSA exam generator.
#
# Randomly selects between 10 and 20 labs, prints a professional exam sheet
# with numbered tasks, optionally creates the selected labs, and starts a
# countdown-style timer banner. After the exam, grade everything with:
#   ./verify.sh all
#
# Usage:
#   ./mock-exams/generate-exam.sh            # print sheet only
#   sudo ./mock-exams/generate-exam.sh --create   # also create the labs
#   ./mock-exams/generate-exam.sh --count 15      # force a specific count
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../scripts/lab-engine.sh
source "${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode

DO_CREATE=false
FORCED_COUNT=""
EXAM_MINUTES=150   # RHCSA exam duration: 2.5 hours.

while [[ $# -gt 0 ]]; do
    case "$1" in
        --create) DO_CREATE=true; shift ;;
        --count)  FORCED_COUNT="${2:-}"; shift 2 ;;
        --minutes) EXAM_MINUTES="${2:-150}"; shift 2 ;;
        -h|--help)
            grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) log_error "Unknown option: $1"; exit 1 ;;
    esac
done

# Gather all labs into an array.
mapfile -t ALL_LABS < <(list_labs)
TOTAL_AVAILABLE="${#ALL_LABS[@]}"
if [[ "${TOTAL_AVAILABLE}" -lt 10 ]]; then
    log_error "Need at least 10 labs to build an exam (found ${TOTAL_AVAILABLE})."
    exit 1
fi

# Decide how many tasks: forced, or random in [10, min(20, available)].
if [[ -n "${FORCED_COUNT}" ]]; then
    COUNT="${FORCED_COUNT}"
else
    MAXC=20
    [[ "${TOTAL_AVAILABLE}" -lt 20 ]] && MAXC="${TOTAL_AVAILABLE}"
    COUNT="$(rand_int 10 "${MAXC}")"
fi

# Shuffle and take COUNT labs.
mapfile -t SHUFFLED < <(printf '%s\n' "${ALL_LABS[@]}" | shuf)
SELECTED=("${SHUFFLED[@]:0:${COUNT}}")

# Build the exam sheet.
EXAM_ID="EXAM-$(date '+%Y%m%d')-$(rand_name 4 | tr '[:lower:]' '[:upper:]')"
SHEET="${PROJECT_ROOT}/mock-exams/${EXAM_ID}.txt"

{
    printf '====================================================\n'
    printf '  RHCSA MOCK EXAM\n'
    printf '  Exam ID : %s\n' "${EXAM_ID}"
    printf '  Date    : %s\n' "$(date '+%Y-%m-%d %H:%M')"
    printf '  Tasks   : %d\n' "${COUNT}"
    printf '  Time    : %d minutes\n' "${EXAM_MINUTES}"
    printf '====================================================\n\n'
    printf 'Instructions:\n'
    printf '  * Complete every task on the system under test.\n'
    printf '  * Make all changes persistent across reboots.\n'
    printf '  * When finished, grade with:  sudo ./verify.sh all\n'
    printf '  * Each task directory is labs/<lab-id>/ with full details.\n\n'

    local_n=1
    for lab in "${SELECTED[@]}"; do
        readme="${LABS_DIR}/${lab}/README.md"
        title="$(grep -m1 '^# ' "${readme}" 2>/dev/null | sed 's/^# //')"
        desc="$(awk '/^## Task/{flag=1;next}/^[^[:space:]]/&&flag&&NF{print;exit}flag&&NF{print;exit}' "${readme}" 2>/dev/null)"
        printf 'Task %d  [%s]\n' "${local_n}" "${lab}"
        printf '  %s\n' "${title}"
        [[ -n "${desc}" ]] && printf '  %s\n' "${desc}"
        printf '\n'
        local_n=$(( local_n + 1 ))
    done
    printf '====================================================\n'
    printf '  END OF EXAM SHEET\n'
    printf '====================================================\n'
} > "${SHEET}"

# Print the sheet to the console.
cat "${SHEET}"
log_success "Exam sheet saved to ${SHEET}"

# Optionally create the selected labs now.
if [[ "${DO_CREATE}" == "true" ]]; then
    require_root || { log_error "--create requires root."; exit 1; }
    log_banner "Provisioning ${COUNT} exam labs"
    for lab in "${SELECTED[@]}"; do
        log_info "Creating ${lab}"
        run_lab_action "${lab}" create || log_warn "Create failed for ${lab}"
    done
fi

# Start the timer banner.
END_EPOCH=$(( $(date +%s) + EXAM_MINUTES * 60 ))
printf '\n%bTIMER STARTED%b - exam ends at %s\n' \
    "${C_BOLD}${C_BRIGHT_GREEN}" "${C_RESET}" \
    "$(date -d "@${END_EPOCH}" '+%H:%M:%S' 2>/dev/null || date '+%H:%M:%S')"
printf 'Run this to watch the countdown:\n'
# shellcheck disable=SC2016  # intentional literal snippet for the user to copy
printf '  while [ $(date +%%s) -lt %d ]; do printf "\\rTime left: %%s " "$(date -u -d @$(( %d - $(date +%%s) )) +%%H:%%M:%%S)"; sleep 1; done; echo\n' \
    "${END_EPOCH}" "${END_EPOCH}"
