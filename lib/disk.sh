# shellcheck shell=bash
#
# disk.sh - disk space of mounted file systems.

# File systems above this usage (in %) get a warning.
DISK_WARN_PERCENT=90

show_disk_space() {
    local rows home_free

    print_section "Disk Space"

    if ! has_cmd df; then
        print_field "Disk space" "Not available (df command not found)"
        return
    fi

    # Keep real partitions (/dev/...) and the root file system. tmpfs, proc
    # and similar virtual file systems and snap loop devices are skipped.
    # Root is matched by mount point because containers and WSL often
    # mount it from overlay or another non-/dev source.
    rows="$(df -h -P 2>/dev/null | awk 'NR > 1 && (($1 ~ /^\/dev\// && $1 !~ /^\/dev\/loop/) || $6 == "/")')"

    if [ -z "$rows" ]; then
        print_field "Disk space" "Not available"
        return
    fi

    printf '  %-22s %6s %6s %6s %5s  %s\n' "FILESYSTEM" "SIZE" "USED" "AVAIL" "USE%" "MOUNTED ON"
    printf '%s\n' "$rows" | awk -v limit="$DISK_WARN_PERCENT" -v warn="$YELLOW" -v reset="$RESET" '
    {
        # mount points may contain spaces, so join the remaining fields
        mount = $6
        for (i = 7; i <= NF; i++) mount = mount " " $i
        printf "  %-22s %6s %6s %6s %5s  %s\n", $1, $2, $3, $4, $5, mount

        use = $5
        sub(/%/, "", use)
        if (use + 0 >= limit) full[++n] = mount
    }
    END {
        for (i = 1; i <= n; i++)
            printf "  %sWarning: %s is almost full (over %s%% used).%s\n", warn, full[i], limit, reset
    }'

    home_free="$(df -h -P "${HOME:-/}" 2>/dev/null | awk 'NR == 2 { print $4 " free of " $2 " (" $5 " used)" }')"
    printf '\n'
    print_field "Your home folder" "${home_free:-unknown}"
}
