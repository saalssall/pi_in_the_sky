#!/bin/bash

# Agents
dir=$(dirname "$0")
source "$dir/common.sh"
check_root
# Attempt login by agents
attempt_login() {
    local agent=$1
    local target=$2
    local password=$3
    # check the agent's attempt in getting user\'s password
    if echo "$password" | sudo -u "$agent" su "$target" -c true > /dev/null 2>&1; then
        echo "Agent: $agent, Target: $target, Status: login succeeded!"
    else
        echo "Agent: $agent, Target: $target, Status: login failed!"
    fi
}

# Calling the agent three times to guess Maria's password
attempt_login "Alice" "Maria" 'Maria1234!'
attempt_login "John" "Maria" 'MarI1234!'
attempt_login "Ali" "Maria" 'Mari1234!'
