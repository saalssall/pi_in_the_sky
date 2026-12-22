#!/bin/bash

# If the EUID is not root, then run the test and exit
if [ "$EUID" -ne 0 ]; then
    echo "Run with sudo."
    exit 1
fi

# Get this script's folder
dir=$(dirname "$0")

# Load the functions
source "$dir/users.sh"
source "$dir/groups.sh"
source "$dir/install.sh"

# Install the required packages
install_packages || { echo "Error: package setup failed."; exit 1; }

# Create the group and users
create_groups
create_users
