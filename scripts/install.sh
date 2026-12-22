# Install the required packages
# 1. rsyslog package: collect reports from programs and write them to appropriate files
# 2. auditd package: linux audit service for recording activities
# 3. shellcheck package: for any syntax issues and bad shell scripting practices

install_packages() {
    apt-get update || return 1
    apt-get install -y rsyslog auditd shellcheck || return 1
    systemctl enable --now rsyslog auditd
}
