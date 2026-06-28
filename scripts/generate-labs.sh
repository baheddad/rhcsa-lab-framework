#!/usr/bin/env bash
# generate-labs.sh - One-time generator that materializes every lab directory.
#
# Reads scripts/_catalog.txt and emits, for each lab, a complete set of:
#   create.sh  cleanup.sh  verify.sh  README.md
# Every lab shares the identical interface; the body is selected by the lab's
# "kind" column. This generator is committed so the repository is reproducible.
#
# Usage: bash scripts/generate-labs.sh
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
CATALOG="${SCRIPT_DIR}/_catalog.txt"
LABS="${ROOT}/labs"

# Common header used by every generated lab script.
emit_header() {
    local action="$1"
    cat << HDR
#!/usr/bin/env bash
# ${action}.sh - Auto-generated lab script. Part of rhcsa-lab-framework.
#
# This script follows the universal lab interface. It sources the shared lab
# engine, which loads configuration and every common library, then performs
# the ${action} phase for this lab.
set -Eeuo pipefail

LAB_DIR="\$(cd "\$(dirname "\${BASH_SOURCE[0]}")" && pwd)"
LAB_ID="\$(basename "\${LAB_DIR}")"
PROJECT_ROOT="\$(cd "\${LAB_DIR}/../.." && pwd)"
# shellcheck source=/dev/null
source "\${PROJECT_ROOT}/scripts/lab-engine.sh"
enable_strict_mode

STATE_FILE="\$(lab_state_file "\${LAB_ID}")"
HDR
}

# Generate one lab given its fields.
generate_lab() {
    local id="$1" title="$2" kind="$3" desc="$4"
    local dir="${LABS}/${id}"
    mkdir -p "${dir}"

    # Dispatch to the per-kind body writer. Each writer defines three shell
    # functions inline (create/cleanup/verify bodies) and a task description.
    "body_${kind}" "${dir}" "${id}" "${title}" "${desc}"
    chmod +x "${dir}"/create.sh "${dir}"/cleanup.sh "${dir}"/verify.sh
}

############################################################################
# KIND: users
############################################################################
body_users() {
    local dir="$1" id="$2" title="$3" desc="$4"
    {
        emit_header create
        cat << 'BODY'

log_banner "Creating lab: ${LAB_ID}"
require_root || exit 1

if [[ "${RANDOMIZATION:-true}" == "true" ]]; then
    USERNAME="$(rand_username svc)"
    UID_VAL="$(rand_uid)"
    GROUPNAME="grp$(rand_name 4)"
    MAXDAYS="$(rand_int 30 90)"
else
    USERNAME="svcuser"; UID_VAL=4100; GROUPNAME="svcteam"; MAXDAYS=60
fi

state_set "${STATE_FILE}" USERNAME "${USERNAME}"
state_set "${STATE_FILE}" UID_VAL "${UID_VAL}"
state_set "${STATE_FILE}" GROUPNAME "${GROUPNAME}"
state_set "${STATE_FILE}" MAXDAYS "${MAXDAYS}"

user_make_group "${GROUPNAME}"
user_make_user  "${USERNAME}" "${UID_VAL}" "" "/bin/bash"
user_add_to_groups "${USERNAME}" "${GROUPNAME}"
user_set_aging "${USERNAME}" "${MAXDAYS}"

log_success "Lab ready. Read README.md for your task."
cat << LABTASK

  TASK SUMMARY
  ------------
  A starting account environment has been prepared.
  Open README.md in this lab directory for the exact objectives,
  then run ./verify.sh to grade your work.

LABTASK
BODY
    } > "${dir}/create.sh"

    {
        emit_header cleanup
        cat << 'BODY'

log_banner "Cleaning up lab: ${LAB_ID}"
require_root || exit 1

USERNAME="$(state_get "${STATE_FILE}" USERNAME || true)"
GROUPNAME="$(state_get "${STATE_FILE}" GROUPNAME || true)"

[[ -n "${USERNAME}" ]] && user_delete "${USERNAME}"
[[ -n "${GROUPNAME}" ]] && user_delete_group "${GROUPNAME}"
rm -f "${STATE_FILE}"
log_success "Lab ${LAB_ID} cleaned."
BODY
    } > "${dir}/cleanup.sh"

    {
        emit_header verify
        cat << 'BODY'

verify_reset
USERNAME="$(state_get "${STATE_FILE}" USERNAME || echo svcuser)"
UID_VAL="$(state_get "${STATE_FILE}" UID_VAL || echo 4100)"
GROUPNAME="$(state_get "${STATE_FILE}" GROUPNAME || echo svcteam)"
MAXDAYS="$(state_get "${STATE_FILE}" MAXDAYS || echo 60)"

check "User ${USERNAME} exists"            user_exists "${USERNAME}"
check "User ${USERNAME} has UID ${UID_VAL}" user_has_uid "${USERNAME}" "${UID_VAL}"
check "Group ${GROUPNAME} exists"          group_exists "${GROUPNAME}"
check "User in group ${GROUPNAME}"         user_in_group "${USERNAME}" "${GROUPNAME}"
check "Login shell is /bin/bash"           user_shell_is "${USERNAME}" "/bin/bash"
check "Password max age is ${MAXDAYS}"     user_aging_max_is "${USERNAME}" "${MAXDAYS}"

report_score
BODY
    } > "${dir}/verify.sh"

    cat > "${dir}/README.md" << README
# ${title}

**Lab ID:** \`${id}\`
**Objective area:** User and group administration

## Task

${desc}

Complete the following objectives. Values shown by \`./create.sh\` (and stored
for grading) define the exact names and numbers you must use. Inspect the lab
state if you need a reminder:

\`\`\`bash
cat $(printf '%s' "\$(./create.sh >/dev/null 2>&1; echo)")  # state path printed in logs
\`\`\`

1. Ensure the required group exists.
2. Ensure the required user exists with the specified **UID** and a Bash login shell.
3. Make the user a member of the required group.
4. Configure the account's password **maximum age** to the specified number of days.

## Workflow

\`\`\`bash
sudo ./create.sh     # prepare / randomize the lab
# ... perform the task by hand ...
sudo ./verify.sh     # grade: prints PASS/FAIL per objective and a score
sudo ./cleanup.sh    # remove everything this lab created
\`\`\`

> This README contains only the exam task. No solution is provided.
README
}

############################################################################
# KIND: filesystem
############################################################################
body_filesystem() {
    local dir="$1" id="$2" title="$3" desc="$4"
    {
        emit_header create
        cat << 'BODY'

log_banner "Creating lab: ${LAB_ID}"
require_root || exit 1

BASE="${LAB_ROOT}/${LAB_ID}"
if [[ "${RANDOMIZATION:-true}" == "true" ]]; then
    TARGET_DIR="${BASE}/data_$(rand_name 5)"
    OWNER_USER="$(rand_username fs)"
    OWNER_GROUP="fsg$(rand_name 4)"
    MODE="$(rand_choice 2770 0750 0755 0700)"
else
    TARGET_DIR="${BASE}/data_fixed"; OWNER_USER="fsuser"; OWNER_GROUP="fsgroup"; MODE=0750
fi

state_set "${STATE_FILE}" TARGET_DIR "${TARGET_DIR}"
state_set "${STATE_FILE}" OWNER_USER "${OWNER_USER}"
state_set "${STATE_FILE}" OWNER_GROUP "${OWNER_GROUP}"
state_set "${STATE_FILE}" MODE "${MODE}"

user_make_group "${OWNER_GROUP}"
user_make_user "${OWNER_USER}"
user_add_to_groups "${OWNER_USER}" "${OWNER_GROUP}"
ensure_dir "${BASE}"
# Seed a directory with deliberately wrong ownership/mode for the student.
fs_make_dir "${TARGET_DIR}" root root 0777
fs_make_file "${TARGET_DIR}/sample.txt" "rhcsa practice" root root 0666

log_success "Lab ready. Read README.md for your task."
BODY
    } > "${dir}/create.sh"

    {
        emit_header cleanup
        cat << 'BODY'

log_banner "Cleaning up lab: ${LAB_ID}"
require_root || exit 1

OWNER_USER="$(state_get "${STATE_FILE}" OWNER_USER || true)"
OWNER_GROUP="$(state_get "${STATE_FILE}" OWNER_GROUP || true)"
BASE="${LAB_ROOT}/${LAB_ID}"

[[ -d "${BASE}" ]] && rm -rf "${BASE}"
[[ -n "${OWNER_USER}" ]] && user_delete "${OWNER_USER}"
[[ -n "${OWNER_GROUP}" ]] && user_delete_group "${OWNER_GROUP}"
rm -f "${STATE_FILE}"
log_success "Lab ${LAB_ID} cleaned."
BODY
    } > "${dir}/cleanup.sh"

    {
        emit_header verify
        cat << 'BODY'

verify_reset
TARGET_DIR="$(state_get "${STATE_FILE}" TARGET_DIR)"
OWNER_USER="$(state_get "${STATE_FILE}" OWNER_USER)"
OWNER_GROUP="$(state_get "${STATE_FILE}" OWNER_GROUP)"
MODE="$(state_get "${STATE_FILE}" MODE)"

check "Directory ${TARGET_DIR} exists"   test -d "${TARGET_DIR}"
check "Owner is ${OWNER_USER}:${OWNER_GROUP}" fs_check_owner "${TARGET_DIR}" "${OWNER_USER}" "${OWNER_GROUP}"
check "Mode is ${MODE}"                   fs_check_mode "${TARGET_DIR}" "${MODE}"

report_score
BODY
    } > "${dir}/verify.sh"

    cat > "${dir}/README.md" << README
# ${title}

**Lab ID:** \`${id}\`
**Objective area:** Files, directories, permissions and ownership

## Task

${desc}

A directory has been created with **incorrect** ownership and permissions.
After running \`./create.sh\`, inspect the state file referenced in the logs to
learn the required target directory path, owner user, owner group and octal
mode, then:

1. Set the directory's owner and group to the required values.
2. Set the directory's permissions to the required octal mode.

## Workflow

\`\`\`bash
sudo ./create.sh
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
\`\`\`

> This README contains only the exam task. No solution is provided.
README
}

############################################################################
# KIND: storage
############################################################################
body_storage() {
    local dir="$1" id="$2" title="$3" desc="$4"
    {
        emit_header create
        cat << 'BODY'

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
BODY
    } > "${dir}/create.sh"

    {
        emit_header cleanup
        cat << 'BODY'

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
BODY
    } > "${dir}/cleanup.sh"

    {
        emit_header verify
        cat << 'BODY'

verify_reset
MOUNTPT="$(state_get "${STATE_FILE}" MOUNTPT)"

check "Mount point ${MOUNTPT} exists"   test -d "${MOUNTPT}"
check "Filesystem mounted at ${MOUNTPT}" storage_is_mounted "${MOUNTPT}"
check "Filesystem type is XFS"           storage_fstype_is "${MOUNTPT}" xfs
check "Mount is persistent in fstab"     storage_in_fstab "${MOUNTPT}"

report_score
BODY
    } > "${dir}/verify.sh"

    cat > "${dir}/README.md" << README
# ${title}

**Lab ID:** \`${id}\`
**Objective area:** Local storage, partitions, LVM and filesystems

## Task

${desc}

\`./create.sh\` provisions a dedicated loopback block device for you and prints
its path (e.g. \`/dev/loopN\`). Using **only that device**, and the mount point
and label recorded in the lab state file:

1. Create a filesystem (XFS) on the device or a logical volume built from it.
2. Mount it at the required mount point.
3. Make the mount **persistent** across reboots via \`/etc/fstab\` (use UUID).

> Never touch real disks. Use only the loopback device this lab created.

## Workflow

\`\`\`bash
sudo ./create.sh
lsblk                 # find the loop device path from the logs
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
\`\`\`

> This README contains only the exam task. No solution is provided.
README
}

############################################################################
# KIND: network
############################################################################
body_network() {
    local dir="$1" id="$2" title="$3" desc="$4"
    {
        emit_header create
        cat << 'BODY'

log_banner "Creating lab: ${LAB_ID}"
require_root || exit 1

if [[ "${RANDOMIZATION:-true}" == "true" ]]; then
    HOSTALIAS="node$(rand_name 4)"
    HOSTIP="192.168.$(rand_int 100 200).$(rand_int 2 254)"
else
    HOSTALIAS="labnode"; HOSTIP="192.168.150.10"
fi

state_set "${STATE_FILE}" HOSTALIAS "${HOSTALIAS}"
state_set "${STATE_FILE}" HOSTIP "${HOSTIP}"

log_info "Target host alias: ${HOSTALIAS}  IP: ${HOSTIP}"
log_success "Lab ready. Read README.md for your task."
BODY
    } > "${dir}/create.sh"

    {
        emit_header cleanup
        cat << 'BODY'

log_banner "Cleaning up lab: ${LAB_ID}"
require_root || exit 1

HOSTALIAS="$(state_get "${STATE_FILE}" HOSTALIAS || true)"
[[ -n "${HOSTALIAS}" ]] && net_remove_host_entry "${HOSTALIAS}"
rm -f "${STATE_FILE}"
log_success "Lab ${LAB_ID} cleaned."
BODY
    } > "${dir}/cleanup.sh"

    {
        emit_header verify
        cat << 'BODY'

verify_reset
HOSTALIAS="$(state_get "${STATE_FILE}" HOSTALIAS)"
HOSTIP="$(state_get "${STATE_FILE}" HOSTIP)"

check "Host entry for ${HOSTALIAS} exists" net_host_entry_exists "${HOSTALIAS}"
check "Resolves to ${HOSTIP}"              grep -qE "^${HOSTIP}[[:space:]]+.*${HOSTALIAS}" /etc/hosts

report_score
BODY
    } > "${dir}/verify.sh"

    cat > "${dir}/README.md" << README
# ${title}

**Lab ID:** \`${id}\`
**Objective area:** Networking, name resolution and time

## Task

${desc}

Using the host alias and IP address recorded by \`./create.sh\`:

1. Add a static name-resolution entry mapping the IP to the host alias in
   \`/etc/hosts\`.
2. Confirm the alias resolves to the correct address.

## Workflow

\`\`\`bash
sudo ./create.sh
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
\`\`\`

> This README contains only the exam task. No solution is provided.
README
}

############################################################################
# KIND: selinux
############################################################################
body_selinux() {
    local dir="$1" id="$2" title="$3" desc="$4"
    {
        emit_header create
        cat << 'BODY'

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
BODY
    } > "${dir}/create.sh"

    {
        emit_header cleanup
        cat << 'BODY'

log_banner "Cleaning up lab: ${LAB_ID}"
require_root || exit 1

WEBDIR="$(state_get "${STATE_FILE}" WEBDIR || true)"
BASE="${LAB_ROOT}/${LAB_ID}"
if [[ -n "${WEBDIR}" ]]; then
    se_del_fcontext "${WEBDIR}" 2>/dev/null || true
fi
[[ -d "${BASE}" ]] && rm -rf "${BASE}"
rm -f "${STATE_FILE}"
log_success "Lab ${LAB_ID} cleaned."
BODY
    } > "${dir}/cleanup.sh"

    {
        emit_header verify
        cat << 'BODY'

verify_reset
WEBDIR="$(state_get "${STATE_FILE}" WEBDIR)"
SETYPE="$(state_get "${STATE_FILE}" SETYPE)"

if se_available; then
    check "Directory exists"                  test -d "${WEBDIR}"
    check "SELinux context is ${SETYPE}"      se_context_is "${WEBDIR}" "${SETYPE}"
else
    log_warn "SELinux is disabled on this host; objective cannot be graded."
    check "SELinux available"                 false
fi

report_score
BODY
    } > "${dir}/verify.sh"

    cat > "${dir}/README.md" << README
# ${title}

**Lab ID:** \`${id}\`
**Objective area:** SELinux

## Task

${desc}

A directory has been created with an incorrect SELinux type. Using the
directory path and required type recorded by \`./create.sh\`:

1. Add a **persistent** SELinux file-context rule assigning the required type
   to the directory and everything beneath it.
2. Apply the new context to the existing files.

## Workflow

\`\`\`bash
sudo ./create.sh
ls -Zd <directory>     # observe the current (wrong) context
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
\`\`\`

> This README contains only the exam task. No solution is provided.
README
}

############################################################################
# KIND: firewall
############################################################################
body_firewall() {
    local dir="$1" id="$2" title="$3" desc="$4"
    {
        emit_header create
        cat << 'BODY'

log_banner "Creating lab: ${LAB_ID}"
require_root || exit 1
fw_ensure_running

if [[ "${RANDOMIZATION:-true}" == "true" ]]; then
    SERVICE="$(rand_choice http https ftp ntp dns)"
    PORTNUM="$(rand_port)"
else
    SERVICE="http"; PORTNUM=11000
fi

state_set "${STATE_FILE}" SERVICE "${SERVICE}"
state_set "${STATE_FILE}" PORTNUM "${PORTNUM}"

# Ensure they start CLOSED so the student must open them.
fw_remove_service "${SERVICE}" public 2>/dev/null || true
fw_remove_port "${PORTNUM}" tcp public 2>/dev/null || true

log_info "Open service '${SERVICE}' and TCP port ${PORTNUM} in the public zone."
log_success "Lab ready. Read README.md for your task."
BODY
    } > "${dir}/create.sh"

    {
        emit_header cleanup
        cat << 'BODY'

log_banner "Cleaning up lab: ${LAB_ID}"
require_root || exit 1

SERVICE="$(state_get "${STATE_FILE}" SERVICE || true)"
PORTNUM="$(state_get "${STATE_FILE}" PORTNUM || true)"
[[ -n "${SERVICE}" ]] && fw_remove_service "${SERVICE}" public
[[ -n "${PORTNUM}" ]] && fw_remove_port "${PORTNUM}" tcp public
rm -f "${STATE_FILE}"
log_success "Lab ${LAB_ID} cleaned."
BODY
    } > "${dir}/cleanup.sh"

    {
        emit_header verify
        cat << 'BODY'

verify_reset
SERVICE="$(state_get "${STATE_FILE}" SERVICE)"
PORTNUM="$(state_get "${STATE_FILE}" PORTNUM)"

if fw_available; then
    check "firewalld permits service ${SERVICE}" fw_service_enabled "${SERVICE}" public
    check "firewalld permits port ${PORTNUM}/tcp" fw_port_enabled "${PORTNUM}" tcp public
else
    log_warn "firewalld is not active; objective cannot be graded."
    check "firewalld active" false
fi

report_score
BODY
    } > "${dir}/verify.sh"

    cat > "${dir}/README.md" << README
# ${title}

**Lab ID:** \`${id}\`
**Objective area:** firewalld

## Task

${desc}

Using the service name and port recorded by \`./create.sh\`, in the **public**
zone:

1. Permit the named service **permanently**.
2. Open the given **TCP port** permanently.
3. Reload firewalld so the changes take effect.

## Workflow

\`\`\`bash
sudo ./create.sh
sudo firewall-cmd --list-all
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
\`\`\`

> This README contains only the exam task. No solution is provided.
README
}

############################################################################
# KIND: systemd
############################################################################
body_systemd() {
    local dir="$1" id="$2" title="$3" desc="$4"
    {
        emit_header create
        cat << 'BODY'

log_banner "Creating lab: ${LAB_ID}"
require_root || exit 1

if [[ "${RANDOMIZATION:-true}" == "true" ]]; then
    SVCNAME="labsvc$(rand_name 4)"
    MARKER="${LAB_ROOT}/${LAB_ID}/marker_$(rand_name 5)"
else
    SVCNAME="labsvcfixed"; MARKER="${LAB_ROOT}/${LAB_ID}/marker_fixed"
fi
ensure_dir "$(dirname "${MARKER}")"

state_set "${STATE_FILE}" SVCNAME "${SVCNAME}"
state_set "${STATE_FILE}" MARKER "${MARKER}"

log_info "Create, enable and start a service named '${SVCNAME}'"
log_info "Its ExecStart must create the marker file: ${MARKER}"
log_success "Lab ready. Read README.md for your task."
BODY
    } > "${dir}/create.sh"

    {
        emit_header cleanup
        cat << 'BODY'

log_banner "Cleaning up lab: ${LAB_ID}"
require_root || exit 1

SVCNAME="$(state_get "${STATE_FILE}" SVCNAME || true)"
BASE="${LAB_ROOT}/${LAB_ID}"
[[ -n "${SVCNAME}" ]] && sd_remove_unit "${SVCNAME}.service"
[[ -d "${BASE}" ]] && rm -rf "${BASE}"
rm -f "${STATE_FILE}"
log_success "Lab ${LAB_ID} cleaned."
BODY
    } > "${dir}/cleanup.sh"

    {
        emit_header verify
        cat << 'BODY'

verify_reset
SVCNAME="$(state_get "${STATE_FILE}" SVCNAME)"
MARKER="$(state_get "${STATE_FILE}" MARKER)"

check "Unit ${SVCNAME}.service exists"  sd_unit_exists "${SVCNAME}.service"
check "Unit ${SVCNAME} is enabled"      sd_is_enabled "${SVCNAME}.service"
check "Marker file created by service"   test -f "${MARKER}"

report_score
BODY
    } > "${dir}/verify.sh"

    cat > "${dir}/README.md" << README
# ${title}

**Lab ID:** \`${id}\`
**Objective area:** systemd services, timers and targets

## Task

${desc}

Using the service name and marker path recorded by \`./create.sh\`:

1. Create a systemd **service unit** with the required name.
2. Its \`ExecStart\` must create the required marker file.
3. **Enable** the service so it starts at boot, and start it now.

## Workflow

\`\`\`bash
sudo ./create.sh
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
\`\`\`

> This README contains only the exam task. No solution is provided.
README
}

############################################################################
# KIND: packages
############################################################################
body_packages() {
    local dir="$1" id="$2" title="$3" desc="$4"
    {
        emit_header create
        cat << 'BODY'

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
BODY
    } > "${dir}/create.sh"

    {
        emit_header cleanup
        cat << 'BODY'

log_banner "Cleaning up lab: ${LAB_ID}"
require_root || exit 1

PKG="$(state_get "${STATE_FILE}" PKG || true)"
REPONAME="$(state_get "${STATE_FILE}" REPONAME || true)"
[[ -n "${PKG}" ]] && pkg_remove "${PKG}"
[[ -n "${REPONAME}" ]] && pkg_remove_repo "${REPONAME}"
rm -f "${STATE_FILE}"
log_success "Lab ${LAB_ID} cleaned."
BODY
    } > "${dir}/cleanup.sh"

    {
        emit_header verify
        cat << 'BODY'

verify_reset
PKG="$(state_get "${STATE_FILE}" PKG)"
REPONAME="$(state_get "${STATE_FILE}" REPONAME)"

check "Package ${PKG} is installed"   pkg_is_installed "${PKG}"
check "Repository ${REPONAME} defined" pkg_repo_exists "${REPONAME}"
check "Repository ${REPONAME} enabled" pkg_repo_enabled "${REPONAME}"

report_score
BODY
    } > "${dir}/verify.sh"

    cat > "${dir}/README.md" << README
# ${title}

**Lab ID:** \`${id}\`
**Objective area:** Software management with dnf

## Task

${desc}

Using the package name and repository name recorded by \`./create.sh\`:

1. Install the required package with \`dnf\`.
2. Create an **enabled** dnf repository definition with the required name under
   \`/etc/yum.repos.d/\`.

## Workflow

\`\`\`bash
sudo ./create.sh
# ... perform the task ...
sudo ./verify.sh
sudo ./cleanup.sh
\`\`\`

> This README contains only the exam task. No solution is provided.
README
}

# ---------------------------------------------------------------------------
# Main loop
# ---------------------------------------------------------------------------
main() {
    [[ -f "${CATALOG}" ]] || { echo "Catalog not found: ${CATALOG}" >&2; exit 1; }
    local count=0
    while IFS='|' read -r id title kind desc; do
        [[ -z "${id}" || "${id}" == \#* ]] && continue
        generate_lab "${id}" "${title}" "${kind}" "${desc}"
        count=$(( count + 1 ))
    done < "${CATALOG}"
    echo "Generated ${count} labs into ${LABS}"
}

main "$@"
