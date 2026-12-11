
#!/usr/bin/env bash

# Specify Bash as the interpreter for executing this script.
# /usr/bin/env : Locates an executable using the system PATH environment variable.
# bash         : Specifies Bash as the interpreter.
#!/usr/bin/env bash

# Display a welcome message on the terminal.
# echo : A Bash command used to print text to standard output.
echo "Welcome to Bash Scripting!"

# Display the current Linux username.
# whoami : Displays the username of the currently logged-in user.
# $( )   : Command substitution; executes whoami and inserts its output here.
echo "Current User: $(whoami)"

# Display the hostname of the current Linux system.
# hostname : Displays the system's configured hostname.
echo "Hostname: $(hostname)"

# Display the current working directory.
# pwd : Prints the absolute path of the directory in which the script is running.
echo "Current Directory: $(pwd)"

# Display the current system date and time.
# date : Displays the current system date and time.
echo "Current Date and Time: $(date)"

# Display the Bash version currently being used.
# BASH_VERSION : A predefined Bash variable containing the installed Bash version.
# $ : Expands the value stored in the specified variable.
echo "Bash Version: $BASH_VERSION"

# Display a completion message after executing all commands.
echo "Bash fundamentals script executed successfully!"
