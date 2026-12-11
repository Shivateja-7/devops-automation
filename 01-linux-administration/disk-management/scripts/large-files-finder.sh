#!/bin/bash

Directory="${1:-/var}"

# $1 represents the first argument passed to the script.
# :-/var means use /var if the first argument is missing or empty

Size="${2:-100M}"

# $2 represents the second argument.
# :-100M provides a default value of 100 MB

###
# $0	Script name
# $1	First argument
# $2	Second argument
# $3	Third argument
# $@	All arguments
# $#	Number of arguments
###

if [[ ! -d "$Directory" ]]; then
    echo "Error: Directory does not exist: $Directory"
    exit 1
fi

###
# - if starts a condition.
# - [[ ]] is Bash conditional syntax.
# - -d checks whether the given path is an existing directory.
# - ! means NOT.
###


## Use Case
# Our application server disk utilization has reached 95%."

# We need to identify which files are consuming storage.

# Instead of manually checking every directory, we can run:
