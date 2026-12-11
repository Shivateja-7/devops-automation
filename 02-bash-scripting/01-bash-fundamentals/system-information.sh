#!/usr/bin/env bash

# Enable strict error handling:
# -E : Inherit ERR traps in functions, command substitutions, and subshells.
# -e : Exit when a command fails in applicable contexts.
# -u : Treat references to unset variables as errors.
# -o pipefail : Make a pipeline fail if any command within it fails.
set -Eeuo pipefail

echo "=========================================="
echo "         LINUX SYSTEM INFORMATION"
echo "=========================================="

# $( )     : Executes a command and captures its output.

echo " "
echo " Hostanme:            $(hostname)"
echo " Current User:        $(whoami)"
echo " Current Directory:   $(pwd)"

# Display the operating system distribution information.
# /etc/os-release : Contains identification information about the Linux distribution.
# cat             : Reads and displays the contents of a file.
# grep            : Searches for lines matching a specified pattern.
# -E              : Enables extended regular expressions.
# ^               : Matches the beginning of a line.
# NAME=|VERSION=  : Matches lines beginning with NAME= or VERSION=.
# |               : Sends the output of cat to grep through a pipeline.
echo ""
echo "Operating System:"
grep -E '^(NAME|VERSION)=' /etc/os-release


# Display the Linux kernel version.
# uname : Displays system and kernel information.
# -r    : Displays the kernel release version.
echo ""
echo "Kernel Version  : $(uname -r)"


# Display the system architecture.
# uname -m : Displays the machine hardware architecture.
# Examples: x86_64, aarch64.
echo "Architecture    : $(uname -m)"


# Display CPU information.
# lscpu : Displays detailed information about the system CPU.
# grep  : Filters the output to show selected CPU information.
# -E    : Enables extended regular expressions.
# ^     : Matches the beginning of a line.
# 'CPU\(s\)|Model name' :
# Matches the CPU count and CPU model name fields.
#
# || true : Prevents a non-zero grep exit status from terminating the script
#           when no matching information is found.
echo ""
echo "CPU Information:"
lscpu | grep -E '^CPU\(s\)|Model name' || true


# Display memory utilization.
# free : Displays information about physical memory and swap space.
# -h   : Displays memory values in human-readable units such as MiB and GiB.
echo ""
echo "Memory Information:"
free -h


# Display filesystem disk utilization.
# df : Displays filesystem disk space utilization.
# -h : Displays sizes in human-readable units such as GB and MB.
echo ""
echo "Disk Information:"
df -h


# Display system uptime.
# uptime : Shows how long the system has been running.
# -p     : Displays uptime in a human-readable format.
echo ""
echo "System Uptime   : $(uptime -p)"


# Display the current system date and time.
# date : Displays the current system date and time.
echo "Current Date    : $(date)"


# Display the script completion message.
echo ""
echo "=========================================="
echo "    SYSTEM INFORMATION COLLECTION DONE"
echo "=========================================="
