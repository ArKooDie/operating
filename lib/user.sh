# shellcheck shell=bash
#
# user.sh - current user, host name and group membership.

get_username() {
    id -un 2>/dev/null || printf '%s\n' "${USER:-unknown}"
}

get_hostname() {
    if has_cmd hostname; then
        hostname
    elif [ -r /proc/sys/kernel/hostname ]; then
        cat /proc/sys/kernel/hostname
    else
        uname -n
    fi
}

get_login_shell() {
    local shell=""
    if has_cmd getent; then
        shell="$(getent passwd "$1" | cut -d: -f7)"
    fi
    printf '%s\n' "${shell:-${SHELL:-unknown}}"
}

show_user_host() {
    local user
    user="$(get_username)"

    print_section "User and Host"
    print_field "Username" "$user"
    print_field "User ID (UID)" "$(id -u 2>/dev/null || echo unknown)"
    print_field "Home directory" "${HOME:-unknown}"
    print_field "Login shell" "$(get_login_shell "$user")"
    print_field "Hostname" "$(get_hostname)"
}

show_group_info() {
    local -a gids names
    local primary_gid count i type admin_group=""

    print_section "Group Membership"

    read -r -a gids <<< "$(id -G 2>/dev/null)"
    read -r -a names <<< "$(id -Gn 2>/dev/null)"
    count=${#gids[@]}

    if [ "$count" -eq 0 ]; then
        print_field "Groups" "Not available on this system"
        return
    fi

    primary_gid="$(id -g)"
    print_field "Primary group" "$(id -gn 2>/dev/null) (GID $primary_gid)"
    print_field "Number of groups" "$count"

    printf '\n  %-8s %-22s %s\n' "GID" "GROUP NAME" "TYPE"
    for ((i = 0; i < count; i++)); do
        if [ "${gids[i]}" = "$primary_gid" ]; then
            type="primary"
        else
            type="supplementary"
        fi
        printf '  %-8s %-22s %s\n' "${gids[i]}" "${names[i]:-?}" "$type"

        # sudo (Debian/Ubuntu), wheel (Fedora/Arch) and admin (old Ubuntu)
        # are the usual groups that give administrator rights.
        case "${names[i]:-}" in
            sudo | wheel | admin) admin_group="${names[i]}" ;;
        esac
    done

    printf '\n'
    if [ "$(id -u)" -eq 0 ]; then
        print_field "Admin rights" "yes (running as root)"
    elif [ -n "$admin_group" ]; then
        print_field "Admin rights" "yes (member of $admin_group)"
    else
        print_field "Admin rights" "no"
    fi
}
