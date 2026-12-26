#!/system/bin/sh

RUNTIME_DIR=/data/local/chroot-distro
INSTALLED_ROOTFS_DIR="${RUNTIME_DIR}/installed-rootfs"

cleanup_distro() {
    distro_name="$1"
    rootfs="${INSTALLED_ROOTFS_DIR}/${distro_name}"

    if [ -z "$distro_name" ] || [ ! -d "$rootfs" ]; then
        echo "  ! Distro '$distro_name' not found or invalid"
        return 1
    fi

    echo "  - Cleaning up distro: $distro_name"
    busybox fuser -k "$rootfs" 2>/dev/null || true

    busybox grep " ${rootfs}" /proc/mounts 2>/dev/null |
        busybox awk '{print $2}' |
        busybox sort -r |
        while IFS= read -r mount_point; do
            echo "  - Unmounting: $mount_point"
            busybox umount "$mount_point" 2>/dev/null ||
                busybox umount -l "$mount_point" 2>/dev/null || true
        done

    return 0
}

echo "- Removing module data"
if command -v busybox >/dev/null 2>&1; then
    if [ -d "$INSTALLED_ROOTFS_DIR" ]; then
        for distro_dir in "$INSTALLED_ROOTFS_DIR"/*; do
            if [ -d "$distro_dir" ]; then
                distro_name="${distro_dir##*/}"
                cleanup_distro "$distro_name"
            fi
        done
    fi
fi

if grep -q " ${INSTALLED_ROOTFS_DIR}/" /proc/mounts 2>/dev/null; then
    echo "! Active mounts detected under $INSTALLED_ROOTFS_DIR. Reboot and remove manually."
    exit 1
fi

rm -rf "$RUNTIME_DIR"
echo "- Module data removal completed"
