uname -a #to get the CPU architecture and linux version

# lscpu | grep "^Core" could also work but needs more work
grep "physical id" /proc/cpuinfo | wc -l #readings from cpuinfo and just tells me the number of cores

grep "processor" /proc/cpuinfo | wc -l #logical cores count, a system with 2 cores, 4 threads will give 4 cores


used_mem=free --mega | awk '$1 == "Mem:" {print $3}' #used memory
total_mem=free --mega | awk '$1 == "Mem:" {print $2}' #total memory
percentage_mem= (($used_mem * $total_mem) / 100)


df -m | grep "/dev/" | grep -v "/boot" | awk '{use += $3} {total += $2} END {printf("(%d%%)\n"), use/total*100}' # total used hard drive space


