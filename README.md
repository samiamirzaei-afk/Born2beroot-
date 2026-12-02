*This project has been created as part of the 42 curriculum by ammirzae*
# README.md


## Description

**Born2beRoot** is a System Administration project from the 42 curriculum that introduces students to the world of virtualization. The goal is to set up a minimal, secure, and fully functional virtual server from scratch, following strict configuration rules. Throughout this project, I built a headless operating system (no graphical interface) with the following core features:

- **Encrypted partitioning** using LVM (Logical Volume Manager).
- **SSH service** running on port `4242` (root login prohibited).
- **UFW firewall** configured to only allow port `4242`.
- **Strong password policy** enforced across all accounts.
- **Strict `sudo` configuration** with logging, TTY mode, path restrictions, and limited authentication attempts.
- A **`monitoring.sh` script** written in Bash that broadcasts system information to all terminals every 10 minutes via `cron` and `wall`.

The main learning outcome is understanding how a server is installed and secured, why security policies matter, and how to configure services manually without a graphical interface.

---

## Instructions

### Technical Choices

1. **VirtualBox** — preinstalled on the campus computer.
2. **OS:** Debian 13 (Trixie) — the latest stable version at the time of doing this project. Stable, minimal, beginner-friendly.
   - VM configured with **4.2 GB disk** and **3 GB RAM**.
3. **Partitioning:** LVM with a single encrypted LUKS container (`sda5_crypt`) hosting two logical volumes: `root` and `swap_1`.
   - Actual layout from `lsblk`:
     ```
     NAME                        MAJ:MIN RM  SIZE RO TYPE  MOUNTPOINTS
     sda                           8:0    0  4.2G  0 disk
     ├─sda1                        8:1    0  755M  0 part  /boot
     ├─sda2                        8:2    0    1K  0 part
     └─sda5                        8:5    0  3.5G  0 part
       └─sda5_crypt              254:0    0  3.4G  0 crypt
         ├─ammirzae42--vg-root   254:1    0  2.9G  0 lvm   /
         └─ammirzae42--vg-swap_1 254:2    0  548M  0 lvm   [SWAP]
     sr0                          11:0    1 1024M  1 rom
     ```
4. **Users and groups:**
   - `ammirzae` — my login, belongs to `sudo` and `user42`.
   - `simp` — an extra non-privileged "dummy" user (no sudo rights), kept for demonstration purposes during evaluation.
   - Groups: `user42` and `sudo`.
5. **MAC:** AppArmor enabled at boot.
6. **OpenSSH** on port `4242` with root login disabled.
7. **Firewall:** UFW with default deny incoming, allow outgoing, and port `4242/tcp` open.
8. **Strong password policy** via `/etc/login.defs` and `/etc/pam.d/common-password`:
   - `/etc/login.defs`:
     ```
     PASS_MAX_DAYS   30
     PASS_MIN_DAYS   2
     PASS_WARN_AGE   7
     ```
   - `pam_pwquality.so` line (in `/etc/pam.d/common-password`):
     ```
     password requisite pam_pwquality.so retry=3 minlen=10 ucredit=-1 dcredit=-1 lcredit=-1 maxrepeat=3 reject_username difok=7 enforce_for_root
     ```
   - Rules enforced:
     - Expiration: 30 days
     - Minimum days between changes: 2
     - Warning: 7 days before expiration
     - Minimum length: 10 characters (uppercase, lowercase, digit; no more than 3 consecutive identical characters; no username inclusion)
     - Root exception: minimum 7 new characters compared to the previous password
9. **Sudo:** Configured in `/etc/sudoers.d/sudo_config`:
   ```text
   # do something!
   Defaults  passwd_tries=3
   Defaults  badpass_message="wrong password, try again (WRONG_INPUT_ERROR)"
   Defaults  logfile="/var/log/sudo/sudo_config"
   Defaults  log_input, log_output
   Defaults  iolog_dir="/var/log/sudo"
   Defaults  requiretty
   Defaults  secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin"
   ```
10. **Monitoring:** `monitoring.sh` located at `/home/ammirzae/commands/monitor/monitoring.sh`, scheduled via `sudo crontab -e`:
    ```
    */10 * * * * /home/ammirzae/commands/monitor/monitoring.sh
    ```
11. **Custom helper:** `show_all.out` — a small custom C program that runs Bash commands to display all users, groups, and the `$PATH` variable. Kept for convenience during evaluation.
12. **Signature:** Generated with `shasum <name>.vdi` and stored in `signature.txt` at the root of the repository.

---

## Evaluation Guide

This section documents **how each requirement was implemented** and **how to verify it** during peer evaluation.


Here is the section, ready to paste into your **Evaluation Guide**:

---

### Hostname

The hostname must be `<your_login>42` (e.g., `ammirzae42`).

**Check the current hostname**
```bash
hostname
```

**Change the hostname**
```bash
sudo hostnamectl set-hostname ammirzae42
```

**Update `/etc/hosts`** so the new hostname resolves locally — replace the old hostname with the new one on the `127.0.1.1` line:
```bash
sudo nano /etc/hosts
# 127.0.1.1    ammirzae42
```

**Reboot to apply**
```bash
sudo reboot
```

**Verify after reboot**
```bash
hostname
# should output: ammirzae42
```

### Users and Groups

**Add a user**
```bash
sudo adduser <name>
```

**Add a group**
```bash
sudo addgroup <name>
```

**Add a user to a group**
```bash
sudo adduser <user> <group>
```

**Verify group membership**
```bash
getent group <group>
# Example output:
# sambashare:x:999:sony
#   -> group name : password placeholder : GID : supplementary members
```

**List users / groups / `$PATH`**
```bash
./show_all.out
```
(A custom C helper that runs the corresponding Bash commands.)

---

### SSH

**Check service status**
```bash
service ssh status
# Look for the "active" line.
```

**Check configuration**
```bash
grep -E '^Port|^PermitRootLogin' /etc/ssh/sshd_config
# Port should be 4242; PermitRootLogin should be no.
```

**Connect to the VM**
```bash
ssh ammirzae@localhost -p 4242
```

---

### Firewall (UFW)

**Check status**
```bash
sudo ufw status
```
Expected output:
```
Status: active

To                         Action      From
--                         ------      ----
4242/tcp                   ALLOW       Anywhere
4242/tcp (v6)              ALLOW       Anywhere (v6)
```

**Allow a port**
```bash
sudo ufw allow <port>
```

---

### Sudo

**Config file:** `/etc/sudoers.d/sudo_config`
**Log directory:** `/var/log/sudo/`

**Verify logging works**
```bash
sudo ls -la /var/log/sudo/
```

**Check config**
```bash
sudo cat /etc/sudoers.d/sudo_config
```

---

### Password Policy

**`/etc/login.defs`** — check the values:
```bash
grep -E '^PASS_(MAX_DAYS|MIN_DAYS|WARN_AGE)' /etc/login.defs
```

**`/etc/pam.d/common-password`** — check the `pam_pwquality.so` line:
```bash
grep pam_pwquality /etc/pam.d/common-password
```

Parameter meaning:
- `minlen=10` — minimum length 10
- `ucredit=-1` — at least one uppercase (`-` = at least, `+` = max)
- `dcredit=-1` — at least one digit
- `lcredit=-1` — at least one lowercase
- `maxrepeat=3` — same character repeated max 3 times in a row
- `reject_username` — password cannot contain the username
- `difok=7` — at least 7 new characters compared to the old password
- `enforce_for_root` — same rules apply to root

---

### LVM / Encryption

```bash
lsblk
sudo cryptsetup status sda5_crypt
```

---

### Monitoring Script

```bash
#!/bin/bash

cpu_os=$(uname -a)
# to get the CPU architecture and linux version

cpu_count=$(grep "physical id" /proc/cpuinfo | sort -u | wc -l)
# readings from cpuinfo says which socket the core is.
# sort -u is used to tell remove the lines that are the same
# lscpu could also work but I haven't tested it

virtual_core_count=$(grep -c "processor" /proc/cpuinfo)
#logical cores count, a system with 2 cores, 4 threads will give 4 cores


mem_used=$(free --mega | awk '$1 == "Mem:" {print $3}')
mem_total=$(free --mega | awk '$1 == "Mem:" {print $2}')
mem_percentage=$((($mem_used * 100) / $mem_total))

disk_used=$(df -m | grep "^/dev/" | grep -v "/boot" | awk '{u+=$3} END {printf ("%.1f"), u/1024}')
disk_total=$(df -m | grep "^/dev/" | grep -v "/boot" | awk '{t+=$2} END {printf("%.1f"), t/1024}')
disk_percentage=$(df -m | grep "^/dev/" | grep -v "/boot" | awk '{u+=$3; t+=$2} END {printf("%d"), u/t*100}')
# "^" means at the start for grep

cpu_load=$(vmstat 1 2 | tail -1 | awk '{print 100-$15"%"}')
# to get the cpu load, we need to read from the second to average it between the last check
# first one average it from boot till now


last_reboot=$(who -b | awk '$1 == "system" {print $3 " " $4}')
#shows the last reboot date

is_lvm_active=$(if lsblk -o TYPE | grep -qw "lvm"; then echo yes; else echo no; fi)
# -o TYPE shows only the disk type, we do this in case a partision was called "lvm"
# grep -qw looks for whole word and gives a quiest exit, then it outputs true or false based on it

TCP_connections_count=$(ss -taH | grep -c ESTAB)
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

mac_adress=$(ip link | grep "link/ether" | awk '{print $2; exit}')
#MAC adress


sudo_count=$(journalctl -q _COMM=sudo | grep COMMAND | wc -l)
#so see how many times times the command "sudo" was used
# -q supressed all warning messages aldo could be done by `2>/dev/null`
#one question I have is is this nut user depended?			<==******

last_run=$(date "+%Y-%m-%d %H:%M:%S")
echo "Run at $date" >> /var/log/monitoring_lunch.log

echo "	#Architecture: $cpu_os
	#Physical CPUs: $cpu_count
	#Virtual CPUs: $virtual_core_count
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
```


**Run manually**
```bash
sudo bash /home/ammirzae/commands/monitor/monitoring.sh
```

**Check cron entry**
```bash
sudo crontab -l
# Should contain:
# */10 * * * * /home/ammirzae/commands/monitor/monitoring.sh
```

---

### Other Useful Checks

```bash
# OS version
head -n 2 /etc/os-release

# AppArmor
sudo aa-status

# LVM
lsblk
```

---

## Project Description

### Choice of Operating System

**Debian GNU/Linux 13 (Trixie)** — the latest stable version at the time this project was done.

**Advantages:**
- Simpler default configuration (ideal for beginners in system administration).
- Extremely stable and well-documented.
- Vast community support and abundant tutorials.
- `apt` package management is intuitive.

**Disadvantages:**
- Older package versions compared to rolling-release distributions.
- Some enterprise features (like SELinux) are not enabled by default.

**Debian vs Rocky Linux:**

| Criterion | Debian | Rocky Linux |
|-----------|--------|-------------|
| Origin | Community-driven | Enterprise (RHEL rebuild) |
| Package manager | `apt` / `aptitude` | `dnf` / `yum` |
| Default MAC | AppArmor | SELinux |
| Release cycle | ~2 years (stable) | ~10 years per major version |
| Target audience | General-purpose, servers, desktops | Enterprise servers |
| Complexity | Beginner-friendly | More complex (e.g., KDump, SELinux) |

**AppArmor vs SELinux:**

| Criterion | AppArmor | SELinux |
|-----------|----------|---------|
| Approach | Path-based confinement | Label-based (type enforcement) |
| Complexity | Simpler to configure | Steeper learning curve |
| Default on | Debian/Ubuntu | Rocky/RHEL/Fedora |
| Granularity | Profile-based | Fine-grained policy language |
| Debugging | Easier (`aa-status`, logs) | More complex (`audit2allow`, `sestatus`) |

**UFW vs firewalld:**

| Criterion | UFW | firewalld |
|-----------|-----|-----------|
| Interface | Simplified `iptables` front-end | Dynamic zone-based manager |
| Default on | Debian/Ubuntu | Rocky/RHEL |
| Ease of use | Very simple (`ufw allow 4242`) | More structured (zones, services) |
| Runtime changes | Requires reload | Applied dynamically |

**VirtualBox vs UTM:**

| Criterion | VirtualBox | UTM |
|-----------|-----------|-----|
| Platform | x86_64 (Intel/AMD) | Apple Silicon (ARM) and x86_64 |
| Performance | Good on x86_64 | Excellent on Apple Silicon (native ARM) |
| Snapshot support | Yes | Yes |
| Disk format | `.vdi` | `.qcow2` |
| Use case | Cross-platform, widely used at 42 | Required on Apple Silicon Macs |

### Main Design Choices

- **Partitioning:** LUKS-encrypted LVM container (`sda5_crypt`) hosting `root` and `swap_1` logical volumes, plus a separate unencrypted `/boot` partition (`sda1`).
- **Security policies:** Strong password policy enforced via PAM (`pam_pwquality`), `sudo` hardened with logging, TTY requirement, and restricted `secure_path`, and a minimal firewall exposing only SSH on port `4242`.
- **User management:** `ammirzae` (my login) is in `sudo` and `user42`; `simp` is an extra non-privileged user kept for demonstration. The root account follows the same password policy.
- **Services installed:** OpenSSH (port `4242`), UFW, AppArmor, and `cron` for the monitoring script.

---

## Resources

### Documentation & Tutorials
- [Debian Handbook](https://debian-handbook.info/) — Complete reference for Debian administration.
- [VirtualBox Manual](https://www.virtualbox.org/manual/) — VM setup and snapshot management.
- [born2beroot guide](https://noreply.gitbook.io/born2beroot/virtual-machine-setup/installing-and-configuring-ssh/connecting-via-ssh) — a guide on this project.


### AI Usage

AI tools (e.g., ChatGPT) were used for the following tasks:

- **Understanding concepts:** Clarifying the differences between Debian/Rocky, AppArmor/SELinux, UFW/firewalld, and VirtualBox/UTM for the comparison sections.
- **Debugging assistance:** Troubleshooting `sudo` configuration syntax and PAM password policy rules.
- **Documentation drafting:** Structuring and refining this README.
- **Learning reinforcement:** Asking for explanations of LVM, encryption, and firewall behavior to deepen understanding — not to obtain direct answers.

AI was **not** used to copy-paste full configurations or scripts without understanding. Every configuration was reviewed, tested, and explained during peer evaluation.

---

## Usage Examples

### Checking System Configuration

```bash
# Verify OS version
head -n 2 /etc/os-release

# Verify AppArmor
sudo aa-status

# Verify SSH is listening on port 4242
ss -tunlp | grep 4242

# Verify firewall status
sudo ufw status

# Verify LVM and encryption
lsblk
sudo cryptsetup status sda5_crypt
```

### Running the Monitoring Script Manually

```bash
sudo bash /home/ammirzae/commands/monitor/monitoring.sh
```

### Checking `sudo` Logs

```bash
sudo ls -la /var/log/sudo/
```

---

## Bonus

No bonus part was attempted.

---

## Submission

- **Signature:** generated with `shasum <name>.vdi` and stored in `signature.txt` at the root of the repository.
- **Do not** include the virtual machine disk in the repository — the signature will be verified during peer evaluation.

```
signature_number_here
```

---

## Author

- **Login:** `ammirzae`
- **Project:** Born2beRoot (Version 5.2)

---
