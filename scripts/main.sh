#!/bin/bash

# Get this script's folder
dir=$(dirname "$0")

# Load the functions
source "$dir/users.sh"
source "$dir/groups.sh"
source "$dir/install.sh"
source "$dir/common.sh"

# Main entry of the program
main() {
    check_root
    install_packages
    create_groups
    create_users
}

# Call main
main "$@"

