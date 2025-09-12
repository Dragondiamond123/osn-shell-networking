# XV6 Scheduler Implementation Report

## Overview
This report documents the implementation of two additional scheduling algorithms in the xv6 operating system:
1. **First Come First Serve (FCFS)** - Non-preemptive scheduler
2. **Completely Fair Scheduler (CFS)** - Fair time-sharing scheduler with priority support

The implementation allows compile-time selection of scheduling algorithms using makefile flags.

## Files Changed

### 1. **Makefile**: Added scheduler compilation support
- **Lines 66-69**: Added conditional compilation flags for scheduler selection using `ifdef SCHEDULER` and `CFLAGS += -D$(SCHEDULER)` to enable macro-based scheduler selection at compile time.
- **Lines 131-152**: Added `$U/_sched_test\` to `UPROGS` list to include the scheduler test program in the file system image.

### 2. **kernel/proc.h**: Extended process structure for scheduler data
- **Lines 89-96**: Added new fields to `struct proc` including `ctime` (creation time for FCFS), `rtime` (total runtime), `etime` (end time), `nice` (priority value), `vruntime` (virtual runtime for CFS), `timeslice` (current time slice), and `last_run` (last execution timestamp) to support scheduler algorithms and statistics tracking.

### 3. **kernel/proc.c**: Core scheduler implementation
- **Lines 125-134**: Modified `allocproc()` function to initialize new scheduler fields including setting creation time to current ticks, initializing nice value to 0, and resetting runtime counters for proper scheduler operation.
- **Lines 164-200**: Added CFS helper functions `calc_weight()` for nice value to weight conversion using formula `weight = 1024 / (1.25 ^ nice)`, `count_runnable()` for counting RUNNABLE processes, and `calc_timeslice()` for dynamic time slice calculation based on target latency.
- **Lines 465-580**: Completely rewritten `scheduler()` function with conditional compilation blocks for FCFS (selects process with earliest creation time, non-preemptive), CFS (selects process with smallest virtual runtime, updates vruntime after execution), and default Round Robin behavior.
- **Lines 430-434**: Modified `kexit()` function to record process end time in `etime` field for statistics and performance analysis.
- **Lines 850-876**: Enhanced `procdump()` function to display scheduler-specific information with different column headers and data based on active scheduler (FCFS shows creation time, CFS shows nice/vruntime/timeslice, Round Robin shows runtime).

### 4. **kernel/trap.c**: Timer interrupt handling for preemption
- **Lines 155-167**: Modified timer interrupt handler in `kerneltrap()` to implement scheduler-specific preemption logic where CFS checks if time slice is exhausted before yielding, while FCFS and Round Robin yield on every timer interrupt.

### 5. **user/sched_test.c**: Scheduler testing program (New File)
- **Entire file**: Created comprehensive test program that spawns 10 processes (5 IO-bound simulated with delays, 5 CPU-bound with intensive computation) to demonstrate different scheduling behaviors and includes progress reporting and process identification for scheduler verification.

## Scheduler Algorithms Implemented

### FCFS (First Come First Serve)
- **Non-preemptive**: Processes run to completion without interruption
- **Selection criteria**: Process with earliest creation time (`ctime`)
- **No time slicing**: Timer interrupts do not cause preemption
- **Order preservation**: Maintains strict process creation order

### CFS (Completely Fair Scheduler)
- **Priority support**: Nice values from -20 (highest) to 19 (lowest priority)
- **Weight calculation**: Uses approximation `weight = 1024 / (1.25 ^ nice)` for fair scheduling
- **Virtual runtime**: Tracks normalized CPU usage as `vruntime += (runtime * 1024) / weight`
- **Dynamic time slicing**: Calculates time slice as `target_latency / runnable_processes` with minimum of 3 ticks
- **Fair selection**: Always schedules process with smallest virtual runtime
- **Preemption**: Yields when allocated time slice is exhausted

### Round Robin (Default)
- **Time-slice based**: Regular preemption on timer interrupts
- **Equal treatment**: All processes get equal time slices
- **Simple rotation**: Cycles through runnable processes in order

## Build Instructions

### Compile with Default Round Robin Scheduler
```bash
make clean && make qemu
```

### Compile with FCFS Scheduler
```bash
make clean && make qemu SCHEDULER=FCFS
```

### Compile with CFS Scheduler
```bash
make clean && make qemu SCHEDULER=CFS
```

## Testing and Verification

### Test Program Usage
- Run `sched_test` in xv6 shell to create multiple processes with different characteristics
- Press `Ctrl+P` to display process information and verify scheduler behavior
- Compare process execution order and timing across different schedulers

### Expected Behaviors
- **FCFS**: Processes complete in creation order without preemption
- **CFS**: Fair CPU time distribution with virtual runtime balancing
- **Round Robin**: Regular time-slice based process switching

### Debug Output
- **FCFS**: Shows PID, STATE, NAME, CTIME (creation time), RTIME (runtime)
- **CFS**: Shows PID, STATE, NAME, NICE, VRUNTIME, RTIME, TIMESLICE
- **Round Robin**: Shows PID, STATE, NAME, RTIME

## Key Implementation Features

1. **Conditional Compilation**: Macro-based scheduler selection enables clean separation of algorithms
2. **Statistics Tracking**: Comprehensive timing data for performance analysis and verification
3. **Fair Scheduling**: CFS implements proper weight-based virtual runtime for fairness
4. **Time Slice Management**: Dynamic calculation based on system load and target latency
5. **Non-intrusive Design**: Existing xv6 functionality remains unchanged when using default scheduler
6. **Debug Support**: Enhanced process information display for scheduler verification and debugging

## Technical Details

- **Target Latency**: 48 ticks for CFS time slice calculation
- **Minimum Time Slice**: 3 ticks to prevent excessive context switching
- **Nice Value Range**: -20 to 19 following Unix convention
- **Weight Calculation**: Exponential scaling for fair CPU distribution
- **Virtual Runtime**: Normalized execution time for fair process selection
