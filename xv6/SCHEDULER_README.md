# XV6 Scheduler Implementation

## Overview
This implementation adds two new scheduling algorithms to xv6:
1. **First Come First Serve (FCFS)** - Non-preemptive scheduler
2. **Completely Fair Scheduler (CFS)** - Fair time-sharing scheduler

## Build Instructions

### Default Round Robin Scheduler
```bash
make clean && make qemu
```

### FCFS Scheduler
```bash
make clean && make qemu SCHEDULER=FCFS
```

### CFS Scheduler
```bash
make clean && make qemu SCHEDULER=CFS
```

## Implementation Details

### 1. Makefile Changes
- Added support for `SCHEDULER` macro in CFLAGS
- Conditional compilation based on `-DFCFS` or `-DCFS` flags
- Added scheduler test program `sched_test`

### 2. Process Structure Extensions (`kernel/proc.h`)
Added new fields to `struct proc`:
- `uint64 ctime` - Creation time (for FCFS)
- `uint64 rtime` - Total running time
- `uint64 etime` - End time  
- `int nice` - Nice value for priority (-20 to 19, default 0)
- `uint64 vruntime` - Virtual runtime (for CFS)
- `uint64 timeslice` - Current time slice (for CFS)
- `uint64 last_run` - Last execution start time

### 3. Process Initialization (`kernel/proc.c`)
Modified `allocproc()` to initialize new scheduler fields:
- Set creation time (`ctime`) to current ticks
- Initialize nice value to 0
- Reset runtime counters

### 4. Scheduler Implementation (`kernel/proc.c`)

#### FCFS Scheduler (Non-Preemptive)
- Finds runnable process with earliest creation time
- Runs process to completion without preemption
- Maintains process creation order

#### CFS Scheduler Features
- **Priority Support**: Nice values from -20 (highest) to 19 (lowest)
- **Weight Calculation**: `weight = 1024 / (1.25 ^ nice)`
- **Virtual Runtime**: Tracks normalized CPU usage
- **Time Slice Calculation**: `timeslice = target_latency / runnable_processes`
- **Target Latency**: 48 ticks
- **Minimum Time Slice**: 3 ticks

#### CFS Algorithm
1. Select process with smallest virtual runtime
2. Calculate time slice based on number of runnable processes
3. Run process for calculated time slice
4. Update virtual runtime: `vruntime += (actual_runtime * 1024) / weight`

### 5. Timer Interrupt Handling (`kernel/trap.c`)
- **FCFS**: No preemption on timer interrupts
- **CFS**: Preempt when time slice is exhausted
- **Round Robin**: Preempt on every timer interrupt

### 6. Process Exit Tracking (`kernel/proc.c`)
Modified `kexit()` to record end time for statistics.

### 7. Debug Output (`kernel/proc.c`)
Enhanced `procdump()` function (Ctrl+P) to show scheduler-specific information:
- **FCFS**: PID, STATE, NAME, CTIME, RTIME
- **CFS**: PID, STATE, NAME, NICE, VRUNTIME, RTIME, TIMESLICE  
- **Round Robin**: PID, STATE, NAME, RTIME

## Testing

### Test Program: `sched_test`
- Creates 3 CPU-bound processes with different workloads
- Demonstrates scheduling behavior differences
- Run with: `sched_test` in xv6 shell

### Testing Different Schedulers
1. **FCFS**: Processes should run in creation order, non-preemptively
2. **CFS**: Fair time distribution, preemption based on time slices
3. **Round Robin**: Time-slice based preemption on timer interrupts

### Debug Information
- Press **Ctrl+P** in xv6 to display process information
- Monitor virtual runtime progression in CFS
- Observe creation time ordering in FCFS

## Key Features Implemented

### B.1: Priority Support (CFS)
✅ Nice values from -20 to 19
✅ Weight calculation: `weight = 1024 / (1.25 ^ nice)`
✅ Higher nice = lower priority

### B.2: Virtual Runtime Tracking (CFS)  
✅ Track normalized CPU time consumption
✅ Initialize vruntime to 0 on process creation
✅ Update vruntime based on actual runtime and weight

### B.3: Fair Scheduling (CFS)
✅ Always schedule process with smallest vruntime
✅ Maintain fairness across processes
✅ Handle process insertion/removal correctly

### B.4: Time Slice Calculation (CFS)
✅ Target latency of 48 ticks
✅ Dynamic time slice: `target_latency / runnable_processes`
✅ Minimum time slice of 3 ticks
✅ Preemption when time slice expires

### FCFS Implementation
✅ Non-preemptive scheduling
✅ First-come-first-serve order based on creation time
✅ Process runs to completion

## File Structure
```
kernel/
├── proc.h          - Process structure with scheduler fields
├── proc.c          - Scheduler implementations and helper functions  
└── trap.c          - Timer interrupt handling for preemption

user/
└── sched_test.c    - Test program for scheduler evaluation

Makefile            - Build system with scheduler selection
```

## Usage Examples

### Compile and run with FCFS:
```bash
make clean && make qemu SCHEDULER=FCFS
# In xv6: run sched_test
```

### Compile and run with CFS:
```bash  
make clean && make qemu SCHEDULER=CFS
# In xv6: run sched_test
```

### View process information:
```bash
# In xv6: Press Ctrl+P to see scheduler statistics
```

## Implementation Notes
- All schedulers maintain process runtime statistics
- CFS implements simplified weight calculation for nice values
- Time slice calculation ensures minimum fairness guarantees
- Debug output helps verify scheduler behavior
- Test program demonstrates scheduling differences clearly
