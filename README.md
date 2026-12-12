# Linux System Information Tool

A small command-line tool for Linux that shows basic information about the
current user and the system it runs on. Written in Bash as a group project
for our Operating Systems course.

The tool is **read-only**. It does not create, change or delete user
accounts, groups or files.

## Group members

- Munkhbold Bilguun
- Bayartsogt Khuslen
- Mashbat Temuulen

## Features

- Current username and computer hostname
- Operating system name and version, kernel version and architecture
- Groups the current user belongs to (primary and supplementary)
- System uptime, boot time and load average
- Disk space of each mounted partition, with a warning when one is over 90% full
- Interactive menu, or a full dashboard printed at once with `--all`

## Requirements

- Linux (tested on Ubuntu 24.04, should also work on Debian, Fedora, Arch and WSL)
- Bash 4 or newer
- Standard tools: `id`, `uname`, `df`, `awk` (installed by default on almost every distribution)

Root or `sudo` is **not** needed.

## Getting started

```bash
git clone https://github.com/ArKooDie/operating.git
cd operating
chmod +x sysinfo.sh
./sysinfo.sh
```

## Usage

```
./sysinfo.sh             start the interactive menu
./sysinfo.sh --all       print all information once and exit
./sysinfo.sh --help      show help
./sysinfo.sh --version   show version
```

Colors are turned off automatically when the output is not a terminal.
To turn them off manually, run `NO_COLOR=1 ./sysinfo.sh`.

### Menu

```
==============================================
  Linux System Information Tool  v1.0.0
==============================================
  Logged in as student on ubuntu-vm
----------------------------------------------
  1) User and host name
  2) Operating system
  3) Group membership
  4) System uptime
  5) Disk space
  6) Show everything (dashboard)
  0) Exit
----------------------------------------------
Choose an option [0-6]:
```

### Example: option 3

```
Group Membership
----------------------------------------------
  Primary group:     student (GID 1000)
  Number of groups:  4

  GID      GROUP NAME             TYPE
  1000     student                primary
  4        adm                    supplementary
  27       sudo                   supplementary
  100      users                  supplementary

  Admin rights:      yes (member of sudo)
```

## Where the information comes from

| Information          | Source                                         |
|----------------------|------------------------------------------------|
| Username             | `id -un`                                       |
| Hostname             | `hostname` (or `/proc/sys/kernel/hostname`)    |
| OS name and version  | `/etc/os-release`                              |
| Kernel, architecture | `uname -sr`, `uname -m`                        |
| Groups               | `id -g`, `id -G`, `id -Gn`                     |
| Uptime, boot time    | `/proc/uptime`                                 |
| Load average         | `/proc/loadavg`                                |
| Disk space           | `df -h -P`                                     |

## Project structure

```
operating/
├── sysinfo.sh      main script: options and menu
└── lib/
    ├── common.sh   output helpers (colors, section headers)
    ├── user.sh     username, hostname, groups
    ├── system.sh   OS release, uptime
    └── disk.sh     disk space
```
