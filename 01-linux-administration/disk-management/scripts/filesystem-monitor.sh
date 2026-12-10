#!/bin/bash

# Specify the file system type to monnitor
Filesystem="${1:-all}"

# $1 represents the first argument passed to the script.
# :-all means use all as the default value if no argument is provided.

echo "=====File system Monitoring Report====="

echo "Hostname: $(hostname)"

echo "Date: $(date)"

# Print an empty line for better readability.
echo ""

# Display the selected filesystem type.
echo "Filesystem Filter: $Filesystem"

###
# Mount Command Explanation:
#
# findmnt
#   Displays mounted filesystems in Linux.
#
# -r
#   Displays raw output without tree formatting.
#
# -n
#   Hides column headings.
#
# -o
#   Specifies which columns to display.
#
# SOURCE
#   Device or source associated with the filesystem.
#
# TARGET
#   Mount point where the filesystem is accessible.
#
# FSTYPE
#   Filesystem type such as ext4, xfs or tmpfs.
#
# OPTIONS
#   Mount options associated with the filesystem.
#
# column -t
#   Formats output into aligned columns.
###

# Check whether the user requested all filesystem types.
if [[ "$Filesystem" == "all" ]]; then

    # Display all mounted filesystem information.
    findmnt -r -o SOURCE,TARGET,FSTYPE,OPTIONS | column -t

else

    # Display only filesystems matching the specified type.
    # -t filters the output based on filesystem type.
    findmnt -r -t "$Filesystem" -o SOURCE,TARGET,FSTYPE,OPTIONS | column -t

fi

# Display filesystem utilization information.
echo "===== Filesystem Disk Utilization ====="

# df -hT displays disk usage and filesystem types.
# -h displays sizes in human-readable format.
# -T displays filesystem type.
df -hT

# Print an empty line.
echo ""

# Display the completion message.
echo "===== Filesystem Monitoring Completed ====="


###
# Real-World DevOps Use Case:
#
# As a DevOps Engineer, we manage multiple Linux servers.
#
# We need to understand:
# - Which storage devices are mounted.
# - Where each filesystem is mounted.
# - Which filesystem type is being used.
# - How much disk space is available.
#
# This script helps us quickly inspect filesystem
# configuration and disk utilization.
#
# Execution Examples:
#
# ./filesystem-monitor.sh
# Displays all mounted filesystem types.
#
# ./filesystem-monitor.sh ext4
# Displays only ext4 filesystems.
#
# ./filesystem-monitor.sh xfs
# Displays only XFS filesystems.
#
# ./filesystem-monitor.sh tmpfs
# Displays only tmpfs filesystems.
#
# Important:
# This script only displays filesystem information.
# It does not mount, unmount or modify any filesystem.
###
