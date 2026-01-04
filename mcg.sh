#!/usr/bin/bash

# Function to display the main menu
display_menu() {
    clear
    echo "CPU Cgroup Management Tool"
    echo "-------------------------"
    echo "1. Create a new CPU cgroup"
    echo "2. Move a process to a CPU cgroup"
    echo "3. Move an application to a CPU cgroup"
    echo "4. Exit"
}

# Function to handle user input
handle_input() {
    local selected_option=1
    local max_options=4

    while true; do
        display_menu

        # Move the cursor to the selected option and highlight it
        tput cup 3 $((selected_option + 1))
        tput smso
        echo -n "*"
        tput rmso

        read -s -n1 key

        case "$key" in
            A) # Up arrow
                if [ $selected_option -gt 1 ]; then
                    selected_option=$((selected_option - 1))
                fi
                ;;
            B) # Down arrow
                if [ $selected_option -lt $max_options ]; then
                    selected_option=$((selected_option + 1))
                fi
                ;;
            '') # Enter key
                return $selected_option
                ;;
            *) # Ignore other keys
                continue
                ;;
        esac

        # Clear the previous selection
        tput cup 3 $((selected_option + 1))
        echo -n " "
    done
}

# Function to create a new CPU cgroup
create_cpu_cgroup() {
    echo -n "Enter the name of the new CPU cgroup: "
    read cgroup_name

    # Create the new CPU cgroup
    sudo cgcreate -g cpu:/$cgroup_name

    # Set CPU cgroup parameters (e.g., CPU shares)
    echo "Setting CPU cgroup parameters..."
    sudo cgset -r cpu.shares=1024 /$cgroup_name

    echo "CPU cgroup '$cgroup_name' created successfully!"
}

# Function to move a process to a CPU cgroup
move_process_to_cpu_cgroup() {
    echo -n "Enter the PID of the process to move: "
    read pid

    echo -n "Enter the name of the CPU cgroup: "
    read cgroup_name

    # Move the process to the specified CPU cgroup
    sudo cgclassify -g cpu:/$cgroup_name $pid

    echo "Process $pid moved to CPU cgroup '$cgroup_name'."
}

# Function to move an application to a CPU cgroup
move_app_to_cpu_cgroup() {
    echo -n "Enter the name of the application: "
    read app_name

    echo -n "Enter the name of the CPU cgroup: "
    read cgroup_name

    # Get the PIDs of the application processes
    pids=$(pgrep -f "$app_name")

    # Move the application processes to the specified CPU cgroup
    for pid in $pids; do
        sudo cgclassify -g cpu:/$cgroup_name $pid
    done

    echo "Application '$app_name' moved to CPU cgroup '$cgroup_name'."
}

# Main script loop
while true; do
    selected_option=$(handle_input)
    case $selected_option in
        1)
            create_cpu_cgroup
            ;;
        2)
            move_process_to_cpu_cgroup
            ;;
        3)
            move_app_to_cpu_cgroup
            ;;
        4)
            echo "Exiting..."
            exit 0
            ;;
        *)
            echo "Invalid choice. Please try again."
            ;;
    esac

    echo -n "Press Enter to continue..."
    read -s
done
