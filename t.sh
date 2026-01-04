#!/bin/bash

# Function to list available cgroups
list_cgroups() {
   echo "Available cgroups:"
   sudo cgls
   read -p "Press Enter to continue..."
}

# Functions for each menu option
option1() {
   list_cgroups
}

option2() {
   sudo systemd-cgtop
}

option3() {
   echo "You selected Option 3."
   read -p "Press Enter to continue..."
}

option4() {
   echo "You selected Option 4."
   read -p "Press Enter to continue..."
}

option5() {
   echo "You selected Option 5."
   read -p "Press Enter to continue..."
}

option6() {
   echo "You selected Option 6."
   read -p "Press Enter to continue..."
}

option7() {
   echo "You selected Option 7."
   read -p "Press Enter to continue..."
}

option8() {
   echo "You selected Option 8."
   read -p "Press Enter to continue..."
}

option9() {
   echo "You selected Option 9."
   read -p "Press Enter to continue..."
}

option10() {
   echo "You selected Option 10."
   read -p "Press Enter to continue..."
}

quit_script() {
   echo "Exiting..."
   exit 0
}

# Function to display the menu
display_menu() {
   clear
   echo "Menu Options:"
   echo "------------"

   for i in {1..11}; do
       if [ $i -eq $selected_option ]; then
           tput smso  # Start highlighting
           if [ $i -eq 1 ]; then
               echo "* $i. List available cgroups"
           elif [ $i -eq 2 ]; then
               echo "* $i. Display cgroup resource utilization"
           elif [ $i -eq 11 ]; then
               echo "* $i. Quit"
           else
               echo "* $i. Option $i"
           fi
           tput rmso  # Stop highlighting
       else
           if [ $i -eq 1 ]; then
               echo "  $i. List available cgroups"
           elif [ $i -eq 2 ]; then
               echo "  $i. Display cgroup resource utilization"
           elif [ $i -eq 11 ]; then
               echo "  $i. Quit"
           else
               echo "  $i. Option $i"
           fi
       fi
   done
}

# Function to handle user input
handle_input() {
   local max_options=11

   while true; do
       display_menu
       read -s -n1 key

       case "$key" in
           A) # Up arrow
               if [ $selected_option -eq 1 ]; then
                   selected_option=11 # Wrap to the bottom
               else
                   selected_option=$((selected_option - 1))
               fi
               ;;
           B) # Down arrow
               if [ $selected_option -eq 11 ]; then
                   selected_option=1 # Wrap to the top
               else
                   selected_option=$((selected_option + 1))
               fi
               ;;
           '') # Enter key
               execute_option
               if [ $selected_option -eq 11 ]; then
                   return
               fi
               ;;
           *) # Ignore other keys
               continue
               ;;
       esac
   done
}

# Function to execute the selected option
execute_option() {
   case $selected_option in
       1) option1 ;;
       2) option2 ;;
       3) option3 ;;
       4) option4 ;;
       5) option5 ;;
       6) option6 ;;
       7) option7 ;;
       8) option8 ;;
       9) option9 ;;
       10) option10 ;;
       11) quit_script ;;
   esac
}

# Main script
selected_option=1
handle_input
