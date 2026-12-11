#!/bin/bash

# Specify the disk usage threshold
Threshold="${1:-90}"

# $1 represents the first argument passed to the script.
# :-90 means use 90 as the default value if no argument is provided.
# 90 means the script will warn when disk usage reaches 90% or above.

# Validate if the thresold contain only numerical values

if [[ ! "$Threshold" =~ ^[0-9]+$ ]]; then

    # =~ is used for regular expression matching.
    # ^[0-9]+$ means the input must contain only digits.
    # ! means NOT.
    # If the input is not numeric, the condition becomes TRUE.(1. ^ — Start checking from the beginning.
                                                              # 2. [0-9] — Accept digits between 0 and 9.
                                                              # 3. + — Accept one or more digits.
                                                              # 4. $ — Stop at the end; don't allow other characters after the digits.)
    echo " Threshold Must be numeric value"

    exit 1

fi

# Check if the threshold is between i and 100

if (( Threshold < 1 || Threshold >100 )); then 

    # (( )) is used for arithmetic operations in Bash.
    # || means OR.
    # Check whether the threshold is less than 1 OR greater than 100.

    echo "Threshold must be in between 1 and 100"

    exit 1

fi



echo "===== Disk Usage Monitoring Report ====="

echo "Hostname: $(hostname)"

echo "Date: $(date)"

# Print an empty line for better readability.
echo ""

echo "Warning Threshold: ${Threshold}%"

echo ""


##EXTRA

###
# Disk Usage Command Explanation:
#
# df
#   Displays disk space usage of mounted filesystems.
#
# -P
#   Uses POSIX output format so each filesystem is displayed
#   on a single line, making it easier to process with awk.
#
# -h
#   Displays sizes in human-readable format (KB, MB, GB).
#
# |
#   Pipe operator sends the output of df to awk.
#
# awk
#   Processes the disk usage information.
#
# -v threshold="$Threshold"
#   Passes the Bash variable Threshold into awk.
#
# NR==1
#   NR represents the current record (line) number.
#   The first line contains the column headings.
#
# print
#   Displays the current line.
#
# next
#   Skips the remaining processing for the current line.
#
# $5
#   Represents the fifth column containing disk usage percentage.
#
# sub(/%$/, "", usage)
#   Removes the % symbol from the usage value.
#
# usage+0
#   Converts the usage value into a number for comparison.
#
# >=
#   Means greater than or equal to.
#
# printf
#   Displays formatted output.
###

# Check disk utilization and display warnings when the threshold is reached.
df -P -h | awk -v threshold="$Threshold" '
NR==1 {
    print
    next
}
{
    print

    # Extract disk utilization percentage from column 5.
    usage=$5

    # Remove the percentage symbol from the usage value.
    sub(/%$/, "", usage)

    # Compare disk usage against the configured threshold.
    if (usage+0 >= threshold) {

        # Display a warning if disk utilization reaches the threshold.
        printf "WARNING: High disk usage on %s - %s used\n", $6, $5
    }
}'

# Display the monitoring completion message.
echo ""
echo "===== Disk Usage Check Completed ====="


###
# Real-World DevOps Use Case:
#
# Imagine an application server is running out of disk space.
#
# High disk utilization can cause:
# - Application failures.
# - Log writing failures.
# - Database issues.
# - Deployment failures.
#
# As a DevOps Engineer, we need to monitor disk utilization
# and identify filesystems that are running out of space.
#
# This script checks all mounted filesystems and generates
# a warning when disk utilization reaches the configured threshold.


# Execution Examples:

# ./disk-usage-check.sh 90
# Generates warnings when disk utilization reaches 90%.

# ./disk-usage-check.sh 105
# Displays an error because the threshold must be between 1 and 100.
#
# Note:
# This script only monitors disk utilization.
# It does not delete files or modify any filesystem.
###
