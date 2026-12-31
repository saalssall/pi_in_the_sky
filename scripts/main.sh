#!/bin/bash

# Get this script's folder
dir=$(dirname "$0")

# Load the functions
source "$dir/users.sh"
source "$dir/groups.sh"
source "$dir/install.sh"

# Check if the user is root user, exit otherwise
check_root() {
    if [ "$EUID" -ne 0 ]; then
        echo "Run with sudo."
        exit 1
    fi
}

# Main entry of the program
main() {
    check_root
    install_packages
    create_groups
    create_users
}

# Call main
main "$@"

