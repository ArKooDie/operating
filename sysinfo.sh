#!/usr/bin/env bash
#
# sysinfo.sh - Linux System Information Tool
#
# Shows basic information about the current user and the system:
#   - username and hostname
#   - operating system name and version
#   - group membership of the current user
#   - system uptime and disk space
#
# The tool only reads information. It never creates, changes or deletes
# users, groups or files.
#
# Usage: ./sysinfo.sh [-a | --all] [-h | --help] [-v | --version]

set -u

VERSION="1.0.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for module in common user system disk; do
    # shellcheck source=/dev/null
    if ! . "$SCRIPT_DIR/lib/$module.sh"; then
        echo "Error: could not load lib/$module.sh" >&2
        exit 1
    fi
done

usage() {
    cat <<EOF
Linux System Information Tool $VERSION

Usage: ./sysinfo.sh [option]

Options:
  (none)          start the interactive menu
  -a, --all       print all information once and exit
  -h, --help      show this help
  -v, --version   show the version

Set NO_COLOR=1 to disable colored output.
EOF
}

show_dashboard() {
    printf '%s' "$BOLD"
    line 46 '='
    printf '  LINUX SYSTEM INFORMATION\n'
    printf '  Generated: %s\n' "$(date '+%Y-%m-%d %H:%M:%S')"
    line 46 '='
    printf '%s' "$RESET"

    show_user_host
    show_os_info
    show_group_info
    show_uptime
    show_disk_space
    printf '\n'
}

print_menu() {
    printf '%s' "$BOLD"
    line 46 '='
    printf '  Linux System Information Tool  v%s\n' "$VERSION"
    line 46 '='
    printf '%s' "$RESET"
    printf '  Logged in as %s on %s\n' "$(get_username)" "$(get_hostname)"
    line 46
    cat <<EOF
  1) User and host name
  2) Operating system
  3) Group membership
  4) System uptime
  5) Disk space
  6) Show everything (dashboard)
  0) Exit
EOF
    line 46
}

pause() {
    printf '\n'
    read -r -p "Press Enter to return to the menu..." _ || exit 0
}

main_menu() {
    local choice

    while true; do
        clear_screen
        print_menu
        # read fails on Ctrl+D (end of input), treat it like Exit
        if ! read -r -p "Choose an option [0-6]: " choice; then
            printf '\n'
            exit 0
        fi

        # just Enter: show the menu again
        [ -z "$choice" ] && continue

        case "$choice" in
            1) show_user_host ;;
            2) show_os_info ;;
            3) show_group_info ;;
            4) show_uptime ;;
            5) show_disk_space ;;
            6) clear_screen; show_dashboard ;;
            0 | q | Q)
                echo "Goodbye."
                exit 0
                ;;
            *) echo "Invalid option '$choice'. Please enter a number from 0 to 6." ;;
        esac
        pause
    done
}

main() {
    if [ "$(uname -s)" != "Linux" ]; then
        echo "This tool only works on Linux." >&2
        exit 1
    fi

    setup_colors
    trap 'printf "\n"; exit 0' INT

    case "${1:-}" in
        "") main_menu ;;
        -a | --all) show_dashboard ;;
        -h | --help) usage ;;
        -v | --version) echo "sysinfo $VERSION" ;;
        *)
            echo "Unknown option: $1" >&2
            echo "Run './sysinfo.sh --help' for usage." >&2
            exit 1
            ;;
    esac
}

main "$@"
