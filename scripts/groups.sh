
# 1. Creating groups
create_groups() {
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
}
