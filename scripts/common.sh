# shellcheck shell=bash

# Check if the user is root user, exit otherwise
check_root() {
    if [ "$EUID" -ne 0 ]; then
        echo "Run with sudo."
        exit 1
    fi
}
