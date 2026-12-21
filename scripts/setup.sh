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

# 3. Set a password for the user
passwd "$user_name"
# Change the password aging details and let the user to change it in their next login attempt   
chage -d 0 -m 3 -M 30 -W 7 -E 2027-01-31 "$user_name"

# 4. Create a directory at the root of filesystem with the username
dir="/$user_name"
mkdir "$dir"
if [ $? -ne 0 ]; then
    echo "Error: could not create directory '$dir'."
    exit 1
fi

# 5. Set the ownership of the directory to the user and group created
chown "$user_name:$group_name" "/$dir"
# Set the permissions of the directory to full control for the owner and full control for the group created
# Set the permissions to ensure that only the owner of a file can delete it from the directory. 
chmod 1770 "$dir" #directory  

# 6. Make the script executable
chmod 755  "$0" 

# 7. Show the result
ls -ld "$dir"
id "$user_name"
