#!/usr/bin/env bash

# Specify Bash as the interpreter used to execute this script.
# /usr/bin/env bash locates Bash using the system's PATH environment variable.

# Enable strict error handling to make the script more reliable.
#
# -E : ERR trap inheritance.
#      Allows ERR traps to be inherited by shell functions,
#      command substitutions, and subshell environments.
#      Useful when an ERR trap is configured in the script.
#
# -e : Exit on command failure.
#      Terminates the script when a command returns a non-zero exit status,
#      except in certain conditional contexts such as if, while, and &&.
#
# -u : Treat unset variables as errors.
#      Exits the script when an undefined variable is referenced.
#      Helps identify misspelled or incorrectly initialized variables.
#
# -o pipefail : Enable pipeline failure detection.
#      Normally, a pipeline returns the exit status of its last command.
#      With pipefail, the pipeline returns a non-zero status if any command
#      in the pipeline fails.

# Note: -E only affects ERR trap inheritance; it does not create an ERR trap.
set -Eeuo pipefail

THRESHOLD="${1:-80}"


# Validate the threshold to ensure that only numeric digits are provided.
#
# [[ ]]       : Bash conditional expression used for testing conditions.
# !           : Logical NOT operator; reverses the condition's result.
# =~          : Performs regular expression matching.
# ^           : Matches the beginning of the input string.
# [0-9]       : Matches any single digit between 0 and 9.
# +           : Matches one or more occurrences of the preceding expression.
# $           : Matches the end of the input string.
#
# The expression ^[0-9]+$ accepts values such as:
# 80, 90, 95, 100.
#
# It rejects values such as:
# abc, 80%, 90abc, 85.5.
#
# The ! operator means the condition becomes TRUE when the input is invalid.
if [[ ! "$THRESHOLD" =~ ^[0-9]+$ ]]; then

    # Display an error message when the threshold contains non-numeric characters.
    echo "ERROR: Threshold must be a numeric value."

    # Display the correct script execution syntax.
    # $0 represents the name or path used to execute this script.
    echo "Usage: $0 [threshold]"

    # Terminate the script with exit status 1.
    # Exit status 0 indicates success; a non-zero status indicates an error.
    exit 1

fi


# Validate that the inode threshold is within the permitted range of 1 to 100.
#
# (( ))       : Performs arithmetic evaluation in Bash.
# THRESHOLD < 1 : Checks whether the threshold is less than 1.
# ||          : Logical OR operator; TRUE if either condition is TRUE.
# THRESHOLD > 100 : Checks whether the threshold exceeds 100.
#
# This prevents invalid percentage thresholds such as 0, 101, or 150.
if (( THRESHOLD < 1 || THRESHOLD > 100 )); then

    # Display an error explaining the accepted threshold range.
    echo "ERROR: Threshold must be between 1 and 100."

    # Terminate the script because the supplied threshold is invalid.
    exit 1

fi


# Display the header of the inode monitoring report.
echo "========================================"
echo "        INODE USAGE MONITOR"
echo "========================================"


# Display the inode utilization warning threshold configured by the user.
# ${THRESHOLD} retrieves the value stored in the THRESHOLD variable.
# % is added to indicate that the threshold represents a percentage.
echo "Warning Threshold : ${THRESHOLD}%"


# Display the current system date and time.
#
# date : Linux command that displays the current system date and time.
# $( ) : Command substitution; executes date and inserts its output here.
echo "Date              : $(date)"


# Display a separator to distinguish the report header from the results.
echo "========================================"


# Retrieve inode utilization information from all mounted filesystems.
#
# df : Disk filesystem command used to display filesystem utilization.
#
# -i : Displays inode utilization instead of disk-space utilization.
#      Shows total inodes, used inodes, available inodes, and usage percentage.
#
# -P : Uses the POSIX portable output format.
#      Produces a consistent column-based output suitable for processing.
#
# $( ) : Captures the command output and stores it in DF_OUTPUT.
#
# if : Checks whether the df command completed successfully.
#
# This command helps identify filesystems that are running out of inodes.
if DF_OUTPUT=$(df -iP); then

    # Display a message confirming that inode information was collected.
    echo "Successfully retrieved filesystem inode information."

else

    # Display an error if the df command fails.
    echo "ERROR: Unable to retrieve filesystem inode information."

    # Terminate the script because inode information is unavailable.
    exit 1

fi


# Process the collected filesystem information using AWK.
#
# printf : Prints the collected df output.
# %s     : Represents a string placeholder.
# \n     : Adds a newline after the printed output.
# "$DF_OUTPUT" : Supplies the collected filesystem information.
#
# | : Pipe operator.
#     Sends the output from printf as input to the next command.
#
# awk : Text-processing utility used to extract columns,
#       perform comparisons, and generate the monitoring report.
#
# -v threshold="$THRESHOLD" :
# Passes the Bash threshold variable into AWK as an AWK variable.
#
# This allows AWK to compare each filesystem's inode utilization
# against the threshold configured by the user.

if printf '%s\n' "$DF_OUTPUT" | awk -v threshold="$THRESHOLD" '

BEGIN {

    # Initialize the alert counter before processing filesystem information.
    # The counter tracks how many filesystems exceed the warning threshold.
    alerts = 0

    # Display the custom column headings for the monitoring report.
    #
    # printf : Prints formatted output.
    # %-30s : Left-aligns a string within a field of 30 characters.
    # %-12s : Left-aligns a string within a field of 12 characters.
    # \n    : Moves the cursor to the next line.
    #
    # These formatting options keep the report columns properly aligned.
    printf "%-30s %-12s %-12s %-12s %-10s %s\n",
           "FILESYSTEM", "INODES", "USED", "FREE", "USED%", "MOUNTED ON"

}


# NR represents the current input record number.
# Each line received by AWK is treated as an input record.
#
# NR == 1 identifies the first line of the input.
# The first line contains the original df column headings.
#
# next tells AWK to skip the current line and continue with the next record.
# We skip the original header because we have already printed custom headings.
NR == 1 {

    next

}


{

    # Remove the percentage symbol from the fifth field.
    #
    # gsub() : AWK function used to replace all occurrences of a pattern.
    # /%/    : Regular expression matching the percentage symbol.
    # ""     : Replaces the matched symbol with an empty string.
    #
    # Example:
    # 85% becomes 85.
    #
    # This conversion allows AWK to perform numeric comparisons.
    gsub(/%/, "", $5)


    # Check whether the fifth field contains a valid numeric percentage.
    #
    # $5       : Represents the fifth column from the df output.
    #           It contains inode utilization percentage.
    #
    # !~      : Checks whether a value does NOT match a regular expression.
    # /^[0-9]+$/ : Matches a string containing only numeric digits.
    #
    # Some filesystems do not report inode utilization percentages.
    # Their output may contain a dash instead of a numeric value.
    #
    # next skips those entries because they cannot be compared numerically.
    if ($5 !~ /^[0-9]+$/) {

        next

    }


    # Display the inode utilization details for the current filesystem.
    #
    # $1 : Filesystem name or device.
    # $2 : Total number of inodes.
    # $3 : Number of used inodes.
    # $4 : Number of available inodes.
    # $5 : Inode utilization percentage.
    # $6 : Filesystem mount point.
    #
    # %-30s : Left-aligns the filesystem name within 30 characters.
    # %-12s : Left-aligns the remaining column values within 12 characters.
    #
    # The "%" concatenated with $5 adds the percentage symbol back
    # because we removed it earlier for numeric comparison.
    printf "%-30s %-12s %-12s %-12s %-10s %s\n",
           $1, $2, $3, $4, $5 "%", $6


    # Compare the current filesystem inode utilization against the threshold.
    #
    # $5       : Current filesystem inode usage percentage.
    # threshold: Value received from the Bash THRESHOLD variable.
    # >=       : Greater than or equal to comparison operator.
    #
    # If inode usage reaches or exceeds the configured threshold,
    # execute the warning block below.
    if ($5 >= threshold) {

        # Display a warning identifying the affected filesystem and its usage.
        #
        # %s : String placeholder for the filesystem name.
        # %s : String placeholder for the inode usage percentage.
        # %% : Prints a literal percentage symbol.
        #
        # Example:
        # WARNING: High inode usage on /dev/sda1 (90%)
        printf "WARNING: High inode usage on %s (%s%%)\n", $1, $5


        # Increment the alert counter by one.
        # ++ is the increment operator.
        # This records the number of filesystems exceeding the threshold.
        alerts++

    }

}


END {

    # Display a separator before printing the monitoring summary.
    print "----------------------------------------"


    # Check whether at least one filesystem exceeded the threshold.
    #
    # alerts > 0 means one or more filesystem alerts were detected.
    if (alerts > 0) {

        # Display the total number of filesystems requiring attention.
        #
        # %d : Prints an integer value.
        # alerts : Contains the number of detected filesystem alerts.
        printf "ALERT: %d filesystem(s) exceeded the threshold.\n", alerts


        # Return exit status 2 to indicate that inode usage requires attention.
        #
        # exit 2 : Terminates AWK and returns status code 2.
        # The calling Bash script uses this status to identify an alert.
        exit 2

    }


    # Display a healthy status when no filesystem exceeded the threshold.
    print "STATUS: All monitored filesystems are below threshold."

}

'; then


    # Execute this block when the printf-to-AWK pipeline completes successfully.
    #
    # With pipefail enabled, a failure in either printf or AWK is detected.
    # An AWK exit status of 0 indicates that no threshold alert was detected.
    echo "Inode monitoring completed successfully."


else


    # Capture the exit status of the failed pipeline.
    #
    # $? : Special Bash variable containing the exit status of the
    #      immediately preceding command.
    #
    # Since the pipeline is inside an if condition, set -e does not
    # automatically terminate the script when the pipeline fails.
    STATUS=$?


    # Check whether AWK returned exit status 2.
    #
    # (( )) : Performs arithmetic comparison.
    # ==    : Checks whether two numeric values are equal.
    #
    # Status 2 indicates that one or more filesystems exceeded the threshold.
    if (( STATUS == 2 )); then

        # Display an action-required message when high inode utilization is detected.
        echo "ACTION REQUIRED: Investigate inode consumption."

    else

        # Display an error message for unexpected pipeline failures.
        echo "ERROR: Inode monitoring encountered a problem."

        # Terminate the script using the original pipeline exit status.
        # This preserves the error information for other scripts or automation tools.
        exit "$STATUS"

    fi

fi


# Display the final separator and monitoring completion message.
echo "========================================"
echo "        MONITORING COMPLETED"
echo "========================================"


###====Notes=====

##

# What is an Inode in Linux?
# An inode (Index Node) is a data structure used by Linux filesystems to store information (metadata) about a file or directory.

# In simple terms:
# - A filename is used to identify a file to users.
# - An inode stores information about that file.
# - The inode does not normally store the filename or the actual file contents.
# - It stores metadata and pointers to the disk blocks where the file's contents are stored.

# Think of an inode as a file's identity card.

##
