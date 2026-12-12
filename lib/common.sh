# shellcheck shell=bash
#
# common.sh - output helpers shared by all modules.

# Colors are only used when the output is a terminal that supports them.
# Setting NO_COLOR=1 turns them off.
setup_colors() {
    BOLD=""
    CYAN=""
    YELLOW=""
    RESET=""

    if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && has_cmd tput; then
        local ncolors
        ncolors="$(tput colors 2>/dev/null)"
        if [ "${ncolors:-0}" -ge 8 ] 2>/dev/null; then
            BOLD="$(tput bold)"
            CYAN="$(tput setaf 6)"
            # shellcheck disable=SC2034  # used in disk.sh
            YELLOW="$(tput setaf 3)"
            RESET="$(tput sgr0)"
        fi
    fi
}

has_cmd() {
    command -v "$1" >/dev/null 2>&1
}

# line [length] [char]
line() {
    local len="${1:-46}" char="${2:--}"
    printf '%*s\n' "$len" '' | tr ' ' "$char"
}

print_section() {
    printf '\n%s%s%s\n' "$BOLD$CYAN" "$1" "$RESET"
    line 46
}

# print_field "Label" "value"
print_field() {
    printf '  %-18s %s\n' "$1:" "$2"
}

clear_screen() {
    [ -t 1 ] || return 0
    clear 2>/dev/null || printf '\033[H\033[2J'
}
