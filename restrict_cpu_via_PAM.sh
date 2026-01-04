#!/bin/bash

# Function to install modifications
install_modifications() {
    # Modify PAM configuration
    echo "session required pam_limits.so" | sudo tee -a /etc/pam.d/sshd > /dev/null

    # Create limits configuration file
    echo "$username hard cpu $cpu_limit" | sudo tee /etc/security/limits.d/limit_cpu.conf > /dev/null

    # Restart SSHD service
    sudo systemctl restart sshd

    echo "Modifications installed successfully."
}

# Function to remove modifications
remove_modifications() {
    # Remove PAM configuration
    sudo sed -i '/session required pam_limits.so/d' /etc/pam.d/sshd

    # Remove limits configuration file
    sudo rm -f /etc/security/limits.d/limit_cpu.conf

    # Restart SSHD service
    sudo systemctl restart sshd

    echo "Modifications removed successfully."
}

# Function to toggle CPU limits for a user
toggle_cpu_limits() {
    read -p "Enter the username: " username
    if sudo grep -q "$username" /etc/security/limits.d/limit_cpu.conf; then
        sudo sed -i "/$username/d" /etc/security/limits.d/limit_cpu.conf
        echo "CPU limits removed for user '$username'."
    else
        read -p "Enter the CPU limit percentage for user '$username': " cpu_limit
        echo "$username hard cpu $cpu_limit" | sudo tee -a /etc/security/limits.d/limit_cpu.conf > /dev/null
        echo "CPU limits set to $cpu_limit% for user '$username'."
    fi
    sudo systemctl restart sshd
}

# Main menu loop
while true; do
    echo "----- Menu -----"
    echo "1. Install modifications"
    echo "2. Remove modifications"
    echo "3. Toggle CPU limits for a user"
    echo "4. Exit"
    read -p "Select an option: " choice

    case $choice in
        1) install_modifications ;;
        2) remove_modifications ;;
        3) toggle_cpu_limits ;;
        4) exit ;;
        *) echo "Invalid option. Please try again." ;;
    esac

    echo
done
