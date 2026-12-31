# Install the required packages
# 1. rsyslog package: collect reports from programs and write them to appropriate files
# 2. auditd package: linux audit service for recording activities
# 3. shellcheck package: for any syntax issues and bad shell scripting practices

# An array to hold the required packages 
packages=(rsyslog auditd shellcheck)

install_packages() {
    apt-get update -qq # use -qq to hide output
    if is_package_updated; then
        echo "Packages are up to date"
        return 0
    fi

    apt-get install -y "${packages[@]}" &&
    systemctl enable --now rsyslog auditd ||
    { echo "Error: package setup failed."; exit 1;}
}

# Check if packages are up to date
is_package_updated() {
    # Succeed when nothing needs installing
    ! apt-get -s install "${packages[@]}" | grep -q '^Inst'
}
