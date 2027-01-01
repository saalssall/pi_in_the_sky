# shellcheck shell=bash

# Password checker
set_password() {
while true; do    
    # Ask for user input 
    read -r -s -p "Enter your password: " password
    echo ""
    if [ ${#password} -lt 8 ]; then
        echo "The password is too short."
        continue
    fi
    if [[ $password != *[[:digit:]]* ]]; then
        echo "Please include at least one number."
        continue
    elif [[ $password != *[[:lower:]]* ]]; then
        echo "Please include at least one lower case character."
        continue
    elif [[ $password != *[[:upper:]]* ]]; then
        echo "Please include at least one upper case character."
        continue
    elif [[ $password != *[[:punct:]]* ]]; then
        echo "Please include at least one symbol."
        continue
    fi
    # Confirm password
    read -r -s -p "Re-enter your password: " confirm
    if [[ "$password" != "$confirm" ]]; then
        echo ""
        echo "Passwords do not match!"
        continue
    fi
    break
done

# Set the password if it meets all requirements
if echo "$user_name:$password" | chpasswd; then
    echo "Success"
fi
}

# Creating users
create_users() {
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


# Set a password for the user
set_password "$user_name"
# Change the password aging details and let the user to change it in their next login attempt   
chage -m 3 -M 30 -W 7 -E 2027-01-31 "$user_name"

# Create a directory at the root of filesystem with the username
user_dir="/$user_name"

if ! mkdir "$user_dir"; then
    echo "Error: could not create directory '$user_dir'."
    exit 1
fi

# Set the ownership of the directory to the user and group created
chown "$user_name:$group_name" "$user_dir"
# Set the permissions of the directory to full control for the owner and full control for the group created
# Set the permissions to ensure that only the owner of a file can delete it from the directory. 
chmod 1770 "$user_dir" # change the permissions of the directory  

# Show the result
ls -ld "$user_dir"
id "$user_name"

}

