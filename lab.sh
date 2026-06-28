#!/usr/bin/env bash
# lab.sh - Primary entry point for driving the framework.
#
# Usage:
#   ./lab.sh list                 List all available labs.
#   ./lab.sh create <lab-id>      Create (and randomize) a lab.
#   ./lab.sh verify <lab-id>      Grade a lab (PASS/FAIL + score).
#   ./lab.sh cleanup <lab-id>     Remove everything a lab created.
#   ./lab.sh create-all           Create every lab.
#   ./lab.sh cleanup-all          Clean up every lab.
#   ./lab.sh help                 Show this help.
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lab-engine.sh
source "${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode

usage() {
    cat << USAGE
${C_BOLD}rhcsa-lab-framework${C_RESET} - hands-on RHCSA practice

Usage: ./lab.sh <command> [lab-id]

Commands:
  list                 List all available labs
  create   <lab-id>    Create and randomize a lab
  verify   <lab-id>    Grade a lab (prints PASS/FAIL and a score)
  cleanup  <lab-id>    Remove everything a lab created
  create-all           Create every lab
  cleanup-all          Clean up every lab
  help                 Show this help

Examples:
  ./lab.sh list
  sudo ./lab.sh create 21-lvm-create
  sudo ./lab.sh verify 21-lvm-create
  sudo ./lab.sh cleanup 21-lvm-create
USAGE
}

cmd="${1:-help}"
target="${2:-}"

case "${cmd}" in
    list)
        print_catalog
        ;;
    create)
        [[ -n "${target}" ]] || { log_error "Specify a lab id."; usage; exit 1; }
        run_lab_action "${target}" create
        ;;
    verify)
        [[ -n "${target}" ]] || { log_error "Specify a lab id."; usage; exit 1; }
        run_lab_action "${target}" verify
        ;;
    cleanup)
        [[ -n "${target}" ]] || { log_error "Specify a lab id."; usage; exit 1; }
        run_lab_action "${target}" cleanup
        ;;
    create-all)
        while read -r lab; do
            log_info "Creating ${lab}"
            run_lab_action "${lab}" create || log_warn "Create failed for ${lab}"
        done < <(list_labs)
        ;;
    cleanup-all)
        while read -r lab; do
            log_info "Cleaning ${lab}"
            run_lab_action "${lab}" cleanup || log_warn "Cleanup failed for ${lab}"
        done < <(list_labs)
        ;;
    help|-h|--help)
        usage
        ;;
    *)
        log_error "Unknown command: ${cmd}"
        usage
        exit 1
        ;;
esac
