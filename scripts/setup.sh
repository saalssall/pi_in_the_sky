#!/bin/bash

# 1. Creating groups
while true; do
    # Read user's input
    read -p "Enter a group_name: " group_name
    # If the name is empty
    if [ ${#group_name}  -eq 0 ]; then
        echo "Error: group name cannot be empty."
    # If the name exists
    elif getent group "$group_name" > /dev/null; then
        echo "Error: the group '$group_name' already exists. Try another name."
    else
        groupadd "$group_name"
        break
    fi
done

# 2. Creating users
while true; do
    # Read user's input
    read -p "Enter a user_name: " user_name
    # If the name is empty
    if [ ${#user_name}  -eq 0 ]; then
        echo "Error: user name cannot be empty."
    # If the name exists
    elif getent passwd "$user_name" > /dev/null; then
        echo "Error: the user '$user_name' already exists. Try another name."
    else
        useradd -g "$group_name" -c "$user_name" -s /bin/bash -m "$user_name"
        break
    fi
done

# 3. Setting passwords for users
# 4. Assigning proper ownerships to users/groups
# 5. 
