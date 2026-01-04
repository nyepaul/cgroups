# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This repository contains bash scripts for managing Linux cgroups (control groups), which are a Linux kernel feature for resource limitation, prioritization, and accounting. The tools allow interactive and automated management of CPU and memory constraints on processes and applications.

## Architecture

### Core Scripts

**managecgroups.sh** - Full-featured interactive menu system for comprehensive cgroup management:
- List and create custom controllers (CPU, memory)
- Reclassify running applications to different cgroups
- Configure controller parameters (cpu.shares, cpu.cfs_quota_us, memory.limit_in_bytes, etc.)
- Generate CPU and memory load tests for validation
- Directly edit controller configuration files via /sys/fs/cgroup interface

**mcg.sh** - Simplified menu-driven tool focused on CPU cgroup management:
- Create new CPU cgroups
- Move individual processes (by PID) to CPU cgroups
- Move entire applications (by name, using pgrep) to CPU cgroups
- Sets default cpu.shares=1024 for new cgroups

**restrict_cpu_via_PAM.sh** - PAM-based CPU restriction system:
- Modifies /etc/pam.d/sshd to enforce limits on SSH sessions
- Creates /etc/security/limits.d/limit_cpu.conf for per-user CPU limits
- Install/uninstall PAM modifications
- Toggle CPU limits for individual users

**t.sh** - Systemd-centric monitoring tool (partially implemented):
- Lists cgroups via systemd (cgls)
- Real-time resource utilization (systemd-cgtop)

### cgroup-tools Utilities

The scripts rely on the `cgroup-tools` package which provides:
- `cgcreate` - Create cgroups
- `cgdelete` - Remove cgroups
- `cgset` - Set cgroup parameters
- `cgexec` - Execute commands within a cgroup
- `cgclassify` - Assign processes to cgroups

### Systemd Integration

The scripts interact with systemd's cgroup management:
- `systemd-cgls` - List systemd-controlled cgroups
- `systemd-cgtop` - Display resource usage by cgroups
- `systemd-run` - Run processes within specified cgroups

## Key Concepts

### cgroup Controllers

Scripts manage two primary controllers:
- **cpu**: Controls CPU bandwidth via CFS (Completely Fair Scheduler)
  - `cpu.cfs_period_us` - CFS bandwidth control period
  - `cpu.cfs_quota_us` - CPU bandwidth allocation
  - `cpu.shares` - Proportional CPU share allocation
  - `cpu.stat` - CPU usage statistics

- **memory**: Controls memory allocation
  - `memory.limit_in_bytes` - Maximum memory limit
  - `memory.usage_in_bytes` - Current memory usage

### Process Classification

Scripts can reclassify processes to different cgroups in two ways:
1. By PID - Direct process targeting
2. By application name - Uses `pgrep` to find all matching processes

## Common Development Tasks

### Testing Changes

Run individual scripts directly:
```bash
# Full cgroup management interface
./managecgroups.sh

# CPU-focused management
./mcg.sh

# PAM-based user restrictions
./restrict_cpu_via_PAM.sh

# Systemd monitoring
./t.sh
```

### Debugging cgroup Operations

All scripts interact with `/sys/fs/cgroup/` - check these paths:
```bash
# View CPU controller configuration
sudo cat /sys/fs/cgroup/cpu/<cgroup_name>/cpu.shares

# View memory controller configuration
sudo cat /sys/fs/cgroup/memory/<cgroup_name>/memory.limit_in_bytes

# List all custom cgroups (filtering out system defaults)
lscgroup | grep -Ev "cgroup|slice|.mount|/$|:/user|:/snap"
```

## Security Considerations

- All cgroup operations require sudo/root privileges
- PAM modifications affect SSH authentication system-wide
- Incorrect memory limits can cause OOM kills
- CPU quota misconfiguration can starve critical processes
