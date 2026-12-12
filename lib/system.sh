# shellcheck shell=bash
#
# system.sh - operating system details and uptime.

# Read one key from os-release without sourcing the file.
# Example: os_release_value PRETTY_NAME
os_release_value() {
    local file
    for file in /etc/os-release /usr/lib/os-release; do
        if [ -r "$file" ]; then
            grep -m1 "^$1=" "$file" | cut -d= -f2- | sed -e 's/^["'\'']//' -e 's/["'\'']$//'
            return
        fi
    done
}

show_os_info() {
    local name version

    name="$(os_release_value NAME)"
    version="$(os_release_value VERSION)"
    [ -z "$version" ] && version="$(os_release_value VERSION_ID)"
    [ -z "$version" ] && version="$(os_release_value BUILD_ID)"

    # Very old systems may not have os-release at all.
    if [ -z "$name" ] && has_cmd lsb_release; then
        name="$(lsb_release -si 2>/dev/null)"
        version="$(lsb_release -sr 2>/dev/null)"
    fi

    print_section "Operating System"
    print_field "OS name" "${name:-$(uname -s)}"
    print_field "Version" "${version:-unknown}"
    print_field "Kernel" "$(uname -sr)"
    print_field "Architecture" "$(uname -m)"
}

# plural 3 hour -> "3 hours"
plural() {
    if [ "$1" -eq 1 ]; then
        printf '%s %s' "$1" "$2"
    else
        printf '%s %ss' "$1" "$2"
    fi
}

# format_duration SECONDS -> "2 days, 4 hours, 10 minutes"
format_duration() {
    local total=$1
    local days=$((total / 86400))
    local hours=$((total % 86400 / 3600))
    local mins=$((total % 3600 / 60))

    if [ "$days" -gt 0 ]; then
        printf '%s, %s, %s\n' "$(plural "$days" day)" "$(plural "$hours" hour)" "$(plural "$mins" minute)"
    elif [ "$hours" -gt 0 ]; then
        printf '%s, %s\n' "$(plural "$hours" hour)" "$(plural "$mins" minute)"
    elif [ "$mins" -eq 0 ]; then
        printf 'less than a minute\n'
    else
        printf '%s\n' "$(plural "$mins" minute)"
    fi
}

show_uptime() {
    local seconds boot_time

    print_section "System Uptime"

    if [ -r /proc/uptime ]; then
        # First field of /proc/uptime is seconds since boot, e.g. "5321.47"
        seconds="$(cut -d. -f1 /proc/uptime)"
        boot_time="$(date -d "@$(($(date +%s) - seconds))" '+%Y-%m-%d %H:%M' 2>/dev/null)"
        print_field "Uptime" "$(format_duration "$seconds")"
        print_field "Running since" "${boot_time:-unknown}"
    elif has_cmd uptime; then
        print_field "Uptime" "$(uptime)"
    else
        print_field "Uptime" "Not available on this system"
        return
    fi

    if [ -r /proc/loadavg ]; then
        print_field "Load average" "$(cut -d' ' -f1-3 /proc/loadavg) (1, 5, 15 min)"
    fi
}
