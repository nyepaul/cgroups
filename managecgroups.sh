#!/bin/env bash
#
listcontrollers() {
	echo
	echo "Controllers ---------------------------------------------------"
	controllers=$(ls -l /sys/fs/cgroup | awk '{print $9}')
	for controller in ${controllers}; do
		echo "${controller}"
	done
}
#
reclassify() {
	echo
	echo "Reclassify an app to a new cgroup -------------------------------------"
	appname=$1
	newcgroup=$2
	echo "Moving $appname to $newcgroup --------"
	for pid in $(pgrep ${appname}); do
		sudo cgclassify -g cpu:/${newcgroup} $pid
	done
}
#
listapps() {
	echo
	echo "Applications ----------------------------------------"
	ps aux | awk '{print $11}' | sort -u
}
#
listcustomcgroups() {
	echo
	echo "Custom cgroups ------------------------------------"
	lscgroup | grep -Ev "cgroup|slice|.mount|/$|:/user|:/snap"
}
processlist() {
	top
}
#
showcustomcontroller() {
	local cg scc
	echo
	read -p "In which controller group: " cg
	read -p "Show which custom controller: " scc
	case $cg in 
		memory)
			echo "${cg}/memory.limit_in_bytes"
			sudo cat /sys/fs/cgroup/${cg}/${scc}/memory.limit_in_bytes   # Show the memory limit
			echo "${cg}/memory.usage_in_bytes"
			sudo cat /sys/fs/cgroup/${cg}/${scc}/memory.usage_in_bytes   # Show current memory usage
			;;
		cpu)
			echo "---${cg}/cpu.cfs_period_us" #CFS (Completely Fair Scheduler) bandwidth control period.
			sudo cat /sys/fs/cgroup/${cg}/${scc}/cpu.cfs_period_us 
			echo "---${cg}/cpu.cfs_quota_us"  #CPU bandwidth allocation.
			sudo cat /sys/fs/cgroup/${cg}/${scc}/cpu.cfs_quota_us
			echo "---${cg}/cpu.shares"       #Proportional CPU share allocation (relative to other cgroups).
			sudo cat /sys/fs/cgroup/${cg}/${scc}/cpu.shares
			echo "---${cg}/cpu.stat"         #Various CPU usage statistics.
			sudo cat /sys/fs/cgroup/${cg}/${scc}/cpu.stat
			;;
	esac
}
#
configurecustomcontroller() {
	local cg ccc
 	listcustomcgroups		
	read -p "Which custom controller (memory, cpu, etc): " cg
	read -p "Change which custom controller: " ccc
	case $cg in 
		memory)
			sudo vi /sys/fs/cgroup/${cg}/${ccc}/memory.limit_in_bytes   # Show the memory limit
			sudo vi /sys/fs/cgroup/${cg}/${ccc}/memory.usage_in_bytes   # Show current memory usage
			;;
		cpu)
			sudo vi /sys/fs/cgroup/${cg}/${ccc}/cpu.cfs_period_us 
			sudo vi /sys/fs/cgroup/${cg}/${ccc}/cpu.cfs_quota_us
			sudo vi /sys/fs/cgroup/${cg}/${ccc}/cpu.shares
			sudo vi /sys/fs/cgroup/${cg}/${ccc}/cpu.stat
			;;
	esac
}
#
generatecpuloadtest() {
	while true; do true; done
}
#
consumememorytest() {

  consume_memory_timed() {
    local target_memory_usage="$1"  # Target memory usage in MB
    local duration_seconds="$2"     # Duration in seconds
    local chunk_size="50M"           # Size of memory blocks to allocate

    # Calculate the number of chunks needed
    num_chunks=$(( target_memory_usage / $(echo $chunk_size | sed 's/M//') ))

    # Allocate memory using an array (may need adjustment based on your system)
    memory_hog=()
    for (( i=0; i<num_chunks; i++ )); do
      memory_hog=+$(dd if=/dev/zero bs=$chunk_size count=1 2>/dev/null)
    done

    # Run in a subshell and sleep for the specified duration
    (sleep $duration_seconds; echo "Memory consumption test finished." ) &
  }

  # Get memory usage percentage from the user
  read -p "Enter the percentage of memory to consume: " memory_percent

  # Calculate available memory (in MB) and target usage
  available_memory=$(free -m | awk '/Mem:/ {print $2}')
  target_memory=$(( available_memory * memory_percent / 100 ))

  # Get test duration from the user
  read -p "Enter the test duration in seconds: " duration_seconds

  # Start the test
  echo "Starting memory test ($memory_percent% for $duration_seconds seconds)..."
  consume_memory_timed $target_memory $duration_seconds &
  test_pid=$!  # Store the process ID of the background test

  # Monitoring options
  echo "Monitoring options:"
  echo "1. Run 'top' or 'htop' in a separate terminal"
  echo "2. Run 'ps -p $test_pid' to view memory usage of the test process"

  # Wait for test completion before ending the script
  wait $test_pid
  echo "Memory consumption test finished."



}
#
deletecustomcontroller() {
	local cg dcc
	echo
	read -p "In which controller group: " cg
	read -p "New custom controller name: " dcc
	sudo cgdelete ${cg}:/${dcc}
	echo
}
#
newcustomcontroller() {
	local cg ncc
	echo
	read -p "In which controller group: " cg
	read -p "New custom controller name: " ncc
	sudo cgcreate -g ${cg}:/${ncc}
	echo
}
#
menu() {
	local appname newcgroup
	#
	while true; do
		echo "####################################################"
		echo "lc - list controllers"
		echo "la - list apps"
		echo "cg - list custom control groups"
		echo "rc - reclassify an app to a control group"
		echo "nc - creat a new custom controller"
		echo "cc - configure custom controller"
		echo "sc - show a custom controller config"
		echo "dc - delete a custom controller"
		echo "gc - generate cpu load to test cpu controllers"
		echo "cm - consume memory to test memory controllers"
		echo "pl - list process list"
		echo "------------"
		echo "qq - quit"
		echo 
        #
		read -n 2 -p "Option: " opt
	#
		case $opt in
			lc)
				listcontrollers
				;;
			la)
				listapps
				;;
			cg)
				listcustomcgroups
				;;
			dc)
				deletecustomcontroller
				;;
			cc)
				configurecustomcontroller
				;;
			sc)
				showcustomcontroller
				;;
			gc)
				generatecpuloadtest &
				;;
			cm)
				consumememorytest &
				;;
			nc)
				newcustomcontroller
				;;
			pl)
				processlist
				;;
			rc)
				echo
				read -p "Which app? " appname
				read -p "Move to which cgroup? Blank sets back to default: " newcgroup
				reclassify $appname $newcgroup
				;;
			qq)
				exit 0
				ll
				;;
			*)
				;;
		esac
	done
}
#
menu
