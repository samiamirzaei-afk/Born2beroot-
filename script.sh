#!/bin/bash

cpu_os=$(uname -a)
#to get the CPU architecture and linux version

actual_core_count=$(grep "physical id" /proc/cpuinfo | sort -u | wc -l)
#readings from cpuinfo and just tells me the number of cores
#lscpu | grep "^Core" could also work but needs more work

virtual_core_count=$(grep "processor" /proc/cpuinfo |  wc -l)
#logical cores count, a system with 2 cores, 4 threads will give 4 cores


mem_used=$(free --mega | awk '$1 == "Mem:" {print $3}')
mem_total=$(free --mega | awk '$1 == "Mem:" {print $2}')
mem_percentage=$((($mem_used * 100) / $mem_total))

#disk_used=$(df -m | grep "^/dev/" | grep -v "/boot" | awk '{u+=$3} END {print u}')
#disk_total=$(df -m | grep "^/dev/" | grep -v "/boot" | awk '{t+=$2} END {printf("%.1f"), t/1024}')
#disk_percentage=$(df -m | grep "^/dev/" | grep -v "/boot" | awk '{u+=$3; t+=$2} END {printf("%d"), u/t*100}')

disk_used=$(df -m | grep "^/dev/" | grep -v "/boot" | awk '{u+=$3} END {printf ("%.1f"), u/1024}')
disk_total=$(df -m | grep "^/dev/" | grep -v "/boot" | awk '{t+=$2} END {printf("%.1f"), t/1024}')
disk_percentage=$(df -m | grep "^/dev/" | grep -v "/boot" | awk '{u+=$3; t+=$2} END {printf("%d"), u/t*100}')
#"^" means at the start for grep

cpu_load=$(vmstat 1 2 | tail -1 | awk '{print 100-$15"%"}')
#to get the cpu load, need to read from the second to avrage it between the last check, not just from boot


last_reboot=$(who -b | awk '$1 == "system" {print $3 " " $4}')
#shows the last reboot date

is_lvm_active=$(if lsblk -o TYPE | grep -qw "lvm"; then echo yes; else echo no; fi)
# -o TYPE shows only the disk type, we do this in case a partision was called "lvm"
# grep -qw looks for whole word and gives a quiest exit, then it outputs true or false based on it

TCP_connections_count=$(ss -taH | grep ESTAB | wc -l)
# ss is ususally used for knowing:
# Which TCP connections are currently established.
# Which ports are listening for incoming connections.
# Which remote devices your computer is communicating with.
# Which processes own particular sockets.
# How much data is waiting to be received or sent.
# -t will only look for TCP connections 
# -a after t will display all TCP sockets
# -H Hides header
# we then grep to only search for the established connections 

current_users=$(who |wc -l)
#prints the currecnt login users
#same as `users | wc -w`

ip_address=$(hostname -I | awk '{print $1}')
# to get the IP

mac_adress=$(ip link | grep "link/ether" | awk '{print $2}')
#MAC adress


sudo_count=$(journalctl -q _COMM=sudo | grep COMMAND | wc -l)
#so see how many times times the command "sudo" was used
# -q supressed all warning messages aldo could be done by `2>/dev/null`
#one question I have is is this nut user depended?			<==******



echo "  #Architecture: $cpu_os
	#Physical CPU: $actual_core_count
	#Virtual CPU: $virtual_core_count
	#Ram: $mem_used/$mem_total mb ($mem_percentage %)
	#Disk: $disk_used/$disk_total GB ($disk_percentage %)
	#CPU load: $cpu_load
	#Last boot: $last_reboot
	#LVM: $is_lvm_active
	#TCP connections: $TCP_connections_count
	#Active users: $current_users
	#IP: $ip_address 
	#MAC: $mac_adress
	#Sudo count: $sudo_count"
