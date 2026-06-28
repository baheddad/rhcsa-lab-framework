#!/usr/bin/env bash
# storage.sh - Helpers for loopback disks, partitions, LVM, swap, filesystems.
#
# To remain safe and self-contained, the framework operates on loopback-backed
# block devices created from sparse files under ${LAB_DISK_DIR}. This means a
# student can practice partitioning, LVM and filesystems without risking real
# disks. The interface mirrors real RHCSA tasks (parted, pvcreate, lvcreate,
# mkfs.xfs, mount, /etc/fstab).
#
# Depends on: functions.sh. Source functions.sh first.

if [[ -n "${__RHCSA_STORAGE_SH_LOADED:-}" ]]; then
    return 0 2>/dev/null || exit 0
fi
__RHCSA_STORAGE_SH_LOADED=1

: "${LAB_DISK_DIR:=/var/lib/rhcsa-lab/disks}"

# Create a sparse backing file and attach it as a loop device.
# Echoes the loop device path (e.g. /dev/loop7) on success.
storage_create_loop() {
    local name="$1" size_mb="${2:-1024}"
    ensure_dir "${LAB_DISK_DIR}"
    local img="${LAB_DISK_DIR}/${name}.img"
    if [[ ! -f "${img}" ]]; then
        dd if=/dev/zero of="${img}" bs=1M count=0 seek="${size_mb}" status=none
        log_debug "Created backing file ${img} (${size_mb} MiB)"
    fi
    local loop
    loop="$(losetup --find --show "${img}")"
    log_info "Attached ${img} as ${loop}"
    echo "${loop}"
}

# Detach a loop device and remove its backing file.
storage_destroy_loop() {
    local name="$1"
    local img="${LAB_DISK_DIR}/${name}.img"
    local loop
    # Detach any loop device pointing at this image.
    while read -r loop; do
        [[ -n "${loop}" ]] || continue
        losetup -d "${loop}" 2>/dev/null || true
        log_debug "Detached ${loop}"
    done < <(losetup -j "${img}" 2>/dev/null | cut -d: -f1)
    [[ -f "${img}" ]] && rm -f "${img}" && log_debug "Removed ${img}"
}

# Create a single primary partition spanning the device using parted.
storage_partition_whole() {
    local dev="$1" label="${2:-gpt}"
    parted -s "${dev}" mklabel "${label}"
    parted -s "${dev}" mkpart primary 1MiB 100%
    partprobe "${dev}" 2>/dev/null || true
    udevadm settle 2>/dev/null || true
    log_debug "Partitioned ${dev} (${label}, whole disk)"
}

# LVM: create physical volume, volume group, logical volume.
storage_pvcreate()  { pvcreate -ff -y "$1" >/dev/null; log_debug "pvcreate $1"; }
storage_vgcreate()  { vgcreate "$1" "$2" >/dev/null; log_debug "vgcreate $1 on $2"; }
storage_lvcreate()  {
    local vg="$1" lv="$2" size="$3"  # size e.g. 256M or 1G
    lvcreate -y -L "${size}" -n "${lv}" "${vg}" >/dev/null
    log_debug "lvcreate ${lv} (${size}) in ${vg}"
}

# Make an XFS or ext4 filesystem with an optional label.
storage_mkfs() {
    local fstype="$1" dev="$2" label="${3:-}"
    case "${fstype}" in
        xfs)
            if [[ -n "${label}" ]]; then mkfs.xfs -f -L "${label}" "${dev}" >/dev/null
            else mkfs.xfs -f "${dev}" >/dev/null; fi ;;
        ext4)
            if [[ -n "${label}" ]]; then mkfs.ext4 -F -L "${label}" "${dev}" >/dev/null
            else mkfs.ext4 -F "${dev}" >/dev/null; fi ;;
        *) log_error "Unsupported filesystem ${fstype}"; return 1 ;;
    esac
    log_debug "mkfs.${fstype} on ${dev} (label=${label:-none})"
}

# Mount a device and optionally persist to /etc/fstab by UUID.
# Usage: storage_mount <dev> <mountpoint> [fstab:yes|no] [fstype]
storage_mount() {
    local dev="$1" mp="$2" fstab="${3:-no}" fstype="${4:-xfs}"
    ensure_dir "${mp}"
    mount "${dev}" "${mp}"
    log_info "Mounted ${dev} at ${mp}"
    if [[ "${fstab}" == "yes" ]]; then
        local uuid
        uuid="$(blkid -s UUID -o value "${dev}")"
        backup_once /etc/fstab
        # Remove any stale entry for this mountpoint, then append.
        sed -i "\#[[:space:]]${mp}[[:space:]]#d" /etc/fstab
        printf 'UUID=%s %s %s defaults 0 0\n' "${uuid}" "${mp}" "${fstype}" >> /etc/fstab
        log_debug "Added fstab entry for ${mp} (UUID=${uuid})"
    fi
}

# Unmount a mountpoint and remove any fstab entry for it.
storage_umount() {
    local mp="$1"
    if mountpoint -q "${mp}" 2>/dev/null; then
        umount "${mp}" 2>/dev/null || umount -l "${mp}" 2>/dev/null || true
        log_debug "Unmounted ${mp}"
    fi
    if [[ -f /etc/fstab ]]; then
        sed -i "\#[[:space:]]${mp}[[:space:]]#d" /etc/fstab
    fi
}

# Swap helpers.
storage_make_swap() {
    local dev="$1" fstab="${2:-no}"
    mkswap "${dev}" >/dev/null
    swapon "${dev}"
    log_info "Enabled swap on ${dev}"
    if [[ "${fstab}" == "yes" ]]; then
        local uuid
        uuid="$(blkid -s UUID -o value "${dev}")"
        backup_once /etc/fstab
        sed -i "\#UUID=${uuid}#d" /etc/fstab
        printf 'UUID=%s none swap defaults 0 0\n' "${uuid}" >> /etc/fstab
    fi
}

storage_remove_swap() {
    local dev="$1"
    swapoff "${dev}" 2>/dev/null || true
    local uuid
    uuid="$(blkid -s UUID -o value "${dev}" 2>/dev/null || true)"
    if [[ -n "${uuid}" ]]; then sed -i "\#UUID=${uuid}#d" /etc/fstab 2>/dev/null || true; fi
}

# ----- Verification helpers -----
storage_is_mounted()     { mountpoint -q "$1"; }
storage_fstype_is() {
    local mp="$1" fstype="$2"
    [[ "$(findmnt -no FSTYPE "${mp}" 2>/dev/null)" == "${fstype}" ]]
}
storage_in_fstab()       { grep -qE "[[:space:]]$1[[:space:]]" /etc/fstab; }
storage_lv_exists() {
    local vg="$1" lv="$2"
    lvs --noheadings -o lv_name,vg_name 2>/dev/null | grep -qE "[[:space:]]*${lv}[[:space:]]+${vg}\$"
}
storage_vg_exists()      { vgs --noheadings -o vg_name 2>/dev/null | grep -qw "$1"; }
storage_label_is() {
    local dev="$1" label="$2"
    [[ "$(blkid -s LABEL -o value "${dev}" 2>/dev/null)" == "${label}" ]]
}
storage_swap_active()    { swapon --show=NAME --noheadings 2>/dev/null | grep -q .; }
