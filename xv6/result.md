# xv6 getreadcount System Call Implementation

## Overview
This implementation adds a new system call `getreadcount()` to xv6 that tracks and returns the total number of bytes read by the `read()` system call across all processes since system boot.

## Requirements
- **A.1**: Implement `sys_getreadcount()` that returns the current number of bytes read by the `read()` syscall
- **A.2**: Handle overflow by wrapping around to 0 (natural uint64 behavior)
- **A.3**: Create a user program `readcount.c` that tests the functionality

## Files Changed

### Kernel Files

**kernel/syscall.h**: Added the `SYS_getreadcount 22` system call number
- Defines the unique identifier for the new system call in the kernel's system call table

**kernel/syscall.c**: Added global counter, spinlock, and tracking functions
- `uint64 total_bytes_read = 0;` - Global counter to track total bytes read across all processes
- `struct spinlock read_count_lock;` - Spinlock to ensure thread-safe access to the global counter
- `readcount_init()` - Initializes the spinlock for thread safety
- `add_read_bytes(int bytes)` - Thread-safe function to increment the global counter
- `extern uint64 sys_getreadcount(void);` - Declaration of the system call handler function
- `[SYS_getreadcount] sys_getreadcount,` - Added entry to syscalls array to map system call number to handler

**kernel/sysproc.c**: Implemented the `sys_getreadcount()` system call handler
- `sys_getreadcount()` - Returns the current value of total_bytes_read with proper locking to ensure atomic read

**kernel/sysfile.c**: Modified `sys_read()` to track bytes read
- `add_read_bytes(result);` - Calls tracking function after successful read operations to increment global counter

**kernel/main.c**: Added initialization call for read count tracking
- `readcount_init();` - Initializes the read count spinlock during system boot

**kernel/defs.h**: Added function declarations for read count tracking
- `void readcount_init(void);` - Declaration for spinlock initialization function
- `void add_read_bytes(int);` - Declaration for byte counting function

### User Space Files

**user/user.h**: Added user-space declaration for the new system call
- `int getreadcount(void);` - User-space function prototype that applications can call

**user/usys.pl**: Added system call stub generation
- `entry("getreadcount");` - Generates assembly stub that invokes the system call via ecall instruction

**user/readcount.c**: Created comprehensive test program
- Tests the getreadcount system call by reading exactly 100 bytes and verifying the counter increases appropriately

### Build System

**Makefile**: Added readcount program to build targets
- `$U/_readcount\` - Added to UPROGS list to include the test program in the filesystem image

## Implementation Details

### Thread Safety
- Uses spinlock (`read_count_lock`) to protect the global counter from race conditions
- All access to `total_bytes_read` is protected by acquire/release operations

### Overflow Handling
- Uses `uint64` data type which naturally wraps to 0 on overflow as required
- No special overflow handling needed due to natural wraparound behavior

### Tracking Mechanism
- Only counts successful read operations (`result > 0`)
- Tracks bytes across ALL processes system-wide, not per-process
- Counter persists for the lifetime of the system (since boot)

### Test Program Functionality
- Calls `getreadcount()` to get initial count
- Creates a test file and writes 100 bytes to it
- Reads exactly 100 bytes from the file
- Calls `getreadcount()` again to get final count
- Verifies that the count increased by at least 100 bytes
- Reports SUCCESS or FAILURE based on the verification

## Usage

To test the implementation:

1. Build xv6:
   ```bash
   make clean
   make
   ```

2. Run xv6 in QEMU:
   ```bash
   make qemu
   ```

3. In the xv6 shell, run the test program:
   ```bash
   readcount
   ```

Expected output:
```
Initial read count: [number]
Final read count: [higher number]
Read count increased by: [at least 100] bytes
SUCCESS: Read count increased by at least 100 bytes as expected
```

## Design Decisions

1. **Global vs Per-Process Tracking**: Implemented global tracking as specified in requirements
2. **Spinlock Protection**: Ensures atomic operations on the shared counter in multi-core environment
3. **Integration Point**: Added tracking in `sys_read()` to capture all read operations regardless of file type
4. **Error Handling**: Only counts successful reads to avoid counting failed operations
5. **System Call Number**: Used 22 as the next available system call number in sequence
