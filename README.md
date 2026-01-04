# Linux cgroups Management Tools

A collection of interactive bash scripts for managing Linux control groups (cgroups) - kernel features that limit, account for, and isolate resource usage of process groups.

## What are cgroups?

Control groups (cgroups) allow you to allocate and limit system resources like CPU, memory, disk I/O, and network bandwidth among groups of processes. Common use cases include:

- Limiting CPU usage of resource-intensive applications
- Preventing memory-hungry processes from consuming all available RAM
- Ensuring critical services maintain minimum resource guarantees
- Testing application behavior under resource constraints

## Prerequisites

### Required Packages

```bash
# Install cgroup-tools
sudo apt-get install cgroup-tools

# Verify installation
cgcreate --help
```

### System Requirements

- Linux kernel with cgroup support (most modern distributions)
- Root/sudo privileges
- Access to `/sys/fs/cgroup/` filesystem

## Tools Overview

### 1. managecgroups.sh - Comprehensive Management Tool

Full-featured interactive menu system for managing cgroups across multiple controllers.

```bash
./managecgroups.sh
```

**Features:**
- `lc` - List all available controllers (cpu, memory, etc.)
- `la` - List running applications
- `cg` - List custom control groups
- `nc` - Create new custom controller
- `sc` - Show custom controller configuration
- `cc` - Configure custom controller parameters
- `dc` - Delete custom controller
- `rc` - Reclassify an application to a control group
- `gc` - Generate CPU load test (infinite loop)
- `cm` - Consume memory test (percentage-based)
- `pl` - Process list (top)

**Example Workflow:**
```
1. Run ./managecgroups.sh
2. Type 'nc' to create a new controller (e.g., cpu controller named "limited")
3. Type 'cc' to configure it (set cpu.shares, cpu.cfs_quota_us)
4. Type 'rc' to reclassify a running app to the new cgroup
5. Type 'gc' to generate load and test the limits
```

### 2. mcg.sh - CPU-Focused Management

Simplified menu-driven tool specifically for CPU cgroup management.

```bash
./mcg.sh
```

**Features:**
- Create new CPU cgroups with default cpu.shares=1024
- Move individual processes by PID
- Move entire applications by name (using pgrep)

**Use Case:** Quick CPU limiting without complex configuration.

### 3. restrict_cpu_via_PAM.sh - User-Based CPU Limits

Enforce per-user CPU limits via PAM (Pluggable Authentication Modules) for SSH sessions.

```bash
./restrict_cpu_via_PAM.sh
```

**Features:**
- Install PAM modifications to `/etc/pam.d/sshd`
- Set per-user CPU limits in `/etc/security/limits.d/limit_cpu.conf`
- Toggle limits for individual users
- Complete uninstall option

**Example:**
```
1. Select "3. Toggle CPU limits for a user"
2. Enter username: testuser
3. Enter CPU limit: 50 (for 50% CPU limit)
4. SSH sessions for 'testuser' now limited to 50% CPU
```

**Warning:** This modifies system authentication. Test on non-production systems first.

### 4. t.sh - Systemd Monitoring

View cgroups and resource usage through systemd's lens.

```bash
./t.sh
```

**Features:**
- List systemd-controlled cgroups (`systemd-cgls`)
- Real-time resource monitoring (`systemd-cgtop`)

## Common Use Cases

### Limit a Web Browser's CPU Usage

```bash
# Using managecgroups.sh
./managecgroups.sh
# Type: nc
# Controller: cpu
# Name: browser_limit
# Type: cc
# Configure cpu.cfs_quota_us to 50000 (50% of one core)
# Type: rc
# App: firefox
# Cgroup: browser_limit
```

### Test Application Under Memory Pressure

```bash
./managecgroups.sh
# Type: nc (create memory:test_memory)
# Type: cc (set memory.limit_in_bytes to 524288000 = 500MB)
# Type: rc (move your application to test_memory)
# Type: cm (generate memory pressure)
```

### Enforce User Limits on Shared Systems

```bash
./restrict_cpu_via_PAM.sh
# Install modifications
# Toggle limits for each user
# Users connecting via SSH automatically constrained
```

## Understanding cgroup Parameters

### CPU Controller
- **cpu.shares** - Relative CPU weight (default: 1024). Higher = more CPU time when contention exists
- **cpu.cfs_quota_us** - Hard limit in microseconds per period (e.g., 50000 = 50% of one core)
- **cpu.cfs_period_us** - Period duration (typically 100000 = 100ms)

### Memory Controller
- **memory.limit_in_bytes** - Maximum memory (in bytes) the cgroup can use
- **memory.usage_in_bytes** - Current memory consumption

## Manual cgroup Commands

```bash
# Create a CPU cgroup
sudo cgcreate -g cpu:/my_limit

# Set CPU shares
sudo cgset -r cpu.shares=512 my_limit

# Move process to cgroup
sudo cgclassify -g cpu:/my_limit <PID>

# Execute command in cgroup
sudo cgexec -g cpu:/my_limit stress --cpu 4

# Delete cgroup
sudo cgdelete cpu:/my_limit
```

## Monitoring and Verification

```bash
# View cgroup hierarchy
lscgroup

# Filter custom cgroups (excluding system defaults)
lscgroup | grep -Ev "cgroup|slice|.mount|/$|:/user|:/snap"

# Check CPU configuration
sudo cat /sys/fs/cgroup/cpu/<cgroup_name>/cpu.shares

# Check memory configuration
sudo cat /sys/fs/cgroup/memory/<cgroup_name>/memory.limit_in_bytes

# Monitor resource usage
systemd-cgtop
```

## Safety and Troubleshooting

### Important Warnings

- **Memory limits too low** can trigger OOM (Out Of Memory) killer, terminating processes
- **CPU quotas too restrictive** can make systems unresponsive
- **PAM modifications** affect all SSH logins - keep a local session open when testing
- Always test on non-critical systems first

### Recovery

If a cgroup misconfiguration causes issues:

```bash
# Move processes back to root cgroup
sudo cgclassify -g cpu:/ <PID>

# Delete problematic cgroup
sudo cgdelete cpu:/problematic_cgroup

# For PAM issues: remove modifications
./restrict_cpu_via_PAM.sh
# Select option 2: Remove modifications
```

### Troubleshooting

**"Cannot create cgroup" errors:**
```bash
# Check if cgroup filesystem is mounted
mount | grep cgroup

# Verify cgroup-tools installation
which cgcreate
```

**"Permission denied" errors:**
- All cgroup operations require sudo
- Check SELinux/AppArmor policies if present

**Process not limited as expected:**
- Verify process is in the correct cgroup: `cat /proc/<PID>/cgroup`
- Check controller parameters: `cgget -g cpu:/<cgroup_name>`

## Additional Resources

- [Linux cgroups documentation](https://www.kernel.org/doc/Documentation/cgroup-v1/)
- [Red Hat cgroups guide](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/7/html/resource_management_guide/)
- Man pages: `man cgcreate`, `man cgclassify`, `man cgset`

## License

These are utility scripts for system administration. Use at your own risk and test thoroughly before production use.
