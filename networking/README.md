# SHAM Protocol - Simple Handshake And Messaging

A reliable UDP-based protocol implementation with sliding window, flow control, and connection management features.

## Overview

SHAM is a custom transport protocol built on top of UDP that provides:
- Reliable data transmission with acknowledgments
- Sliding window flow control
- Connection establishment and termination (3-way and 4-way handshakes)
- Packet loss simulation for testing
- Both chat and file transfer modes
- Comprehensive logging system

## Files Structure

```
networking/
├── Makefile          # Build configuration
├── sham.h            # Protocol headers and structures
├── sham_protocol.c   # Core protocol implementation
├── sham_utils.c      # Utility functions and helpers
├── client.c          # Client application
├── server.c          # Server application
└── README.md         # This file
```

## Prerequisites

- GCC compiler with C99 support
- OpenSSL development libraries (`libssl-dev` on Ubuntu/Debian)
- Unix-like operating system (Linux, macOS)

### Installing Dependencies

**Ubuntu/Debian:**
```bash
sudo apt-get update
sudo apt-get install build-essential libssl-dev
```

**macOS:**
```bash
# Install Xcode command line tools
xcode-select --install

# Install OpenSSL (if using Homebrew)
brew install openssl
```

## Building

### Build Everything
```bash
make all
```

### Build Individual Components
```bash
make client    # Build client only
make server    # Build server only
```

### Clean Build Files
```bash
make clean
```

## Usage

### Basic Server Setup

Start the server on a specific port:
```bash
./server <port>
```

Examples:
```bash
./server 8080                    # File transfer mode
./server 8080 --chat            # Chat mode
./server 8080 0.1               # File transfer with 10% packet loss
./server 8080 --chat 0.1        # Chat mode with 10% packet loss
```

### Client Connection

Connect to server:
```bash
./client <server_ip> <server_port> [options]
```

## Operating Modes

### 1. Chat Mode

Interactive messaging between client and server.

**Server:**
```bash
./server 8080 --chat
```

**Client:**
```bash
./client 127.0.0.1 8080 --chat
```

**Chat Commands:**
- Type messages and press Enter to send
- Type `/quit` to exit gracefully
- Both client and server can send messages simultaneously

### 2. File Transfer Mode

Reliable file transmission from client to server.

**Server:**
```bash
./server 8080
```

**Client:**
```bash
./client 127.0.0.1 8080 <input_file> [output_filename]
```

Examples:
```bash
# Basic file transfer
echo "Hello World" > test.txt
./client 127.0.0.1 8080 test.txt

# Transfer with custom output name
./client 127.0.0.1 8080 document.pdf backup.pdf
```

## Advanced Features

### Packet Loss Simulation

Test protocol reliability under adverse network conditions:

```bash
# Server with 10% packet loss
./server 8080 0.1

# Client with 15% packet loss  
./client 127.0.0.1 8080 --chat 0.15

# File transfer with loss simulation
./server 8080 0.05
./client 127.0.0.1 8080 large_file.zip 0.05
```

### Logging

Enable detailed protocol logging:

```bash
# Enable logging with environment variable
export RUDP_LOG=1

# Run with logging enabled
RUDP_LOG=1 ./server 8080
RUDP_LOG=1 ./client 127.0.0.1 8080 --chat
```

Log files generated:
- `server_log.txt` - Server-side protocol events
- `client_log.txt` - Client-side protocol events

## Testing Scenarios

### Quick Tests

Use the built-in test targets:

```bash
# Get test instructions
make test-local    # Local chat testing
make test-file     # File transfer testing  
make test-loss     # Packet loss testing
```

### Manual Testing

1. **Local Chat Test:**
   ```bash
   # Terminal 1
   ./server 8080 --chat
   
   # Terminal 2  
   ./client 127.0.0.1 8080 --chat
   ```

2. **File Transfer Test:**
   ```bash
   # Create test file
   echo "Test data for transfer" > input.txt
   
   # Terminal 1
   ./server 8080
   
   # Terminal 2
   ./client 127.0.0.1 8080 input.txt output.txt
   ```

3. **Reliability Test:**
   ```bash
   # Terminal 1 (with packet loss)
   RUDP_LOG=1 ./server 8080 0.2
   
   # Terminal 2 (with packet loss)
   RUDP_LOG=1 ./client 127.0.0.1 8080 large_file.bin 0.2
   ```

### Network Testing

Test across different machines:

```bash
# Server on machine A (IP: 192.168.1.100)
./server 8080

# Client on machine B
./client 192.168.1.100 8080 --chat
```

## Protocol Features

### Connection Management
- **3-way handshake** for connection establishment (SYN, SYN-ACK, ACK)
- **4-way handshake** for graceful connection termination (FIN, ACK, FIN, ACK)
- Timeout and retry mechanisms for reliability

### Flow Control
- Sliding window protocol with configurable window size
- Receiver window advertisements
- Buffer management and congestion avoidance

### Reliability Features
- Sequence numbering for packet ordering
- Cumulative acknowledgments
- Timeout-based retransmission
- Out-of-order packet buffering
- Duplicate detection

### Error Handling
- Automatic retransmission on timeout
- Maximum retry limits
- Connection state management
- Graceful degradation under packet loss

## Configuration Parameters

Key constants (defined in `sham.h`):

```c
#define MAX_PACKET_SIZE 1024        // Maximum packet size
#define MAX_DATA_SIZE 1024          // Maximum data payload
#define DEFAULT_WINDOW_SIZE 10      // Sliding window size  
#define BUFFER_SIZE 8192           // Receive buffer size
#define TIMEOUT_MS 500             // Retransmission timeout
#define MAX_RETRIES 5              // Maximum retry attempts
```

## Troubleshooting

### Common Issues

1. **"Address already in use" error:**
   ```bash
   # Wait a moment or use different port
   ./server 8081
   ```

2. **Permission denied on port < 1024:**
   ```bash
   # Use ports > 1024 or run with sudo
   ./server 8080
   ```

3. **Connection timeout:**
   - Check firewall settings
   - Verify IP address and port
   - Ensure server is running before client connects

4. **Build errors:**
   ```bash
   # Clean and rebuild
   make clean && make all
   ```

### Debug Information

Enable logging to diagnose issues:
```bash
export RUDP_LOG=1
./server 8080 --chat
# Check server_log.txt for detailed protocol events
```

### File Transfer Verification

The server automatically computes MD5 checksums for received files:
```bash
# Compare checksums
md5sum original_file.txt
# Server will print MD5 of received file
```

## Performance Notes

- Optimal window size depends on network latency and bandwidth
- Packet loss significantly impacts throughput
- Buffer sizes affect memory usage and flow control
- Timeout values should be adjusted based on network characteristics

## Example Sessions

### Chat Session
```
Server Terminal:
$ ./server 8080 --chat
Server listening on port 8080
Chat mode enabled
Connection established with client 127.0.0.1:54321
Chat mode started. Type messages or '/quit' to exit.
Hello from server!
Client: Hi there!
/quit

Client Terminal:
$ ./client 127.0.0.1 8080 --chat
Connecting to server 127.0.0.1:8080
Chat mode enabled  
Connection established with server
Chat mode started. Type messages or '/quit' to exit.
Server: Hello from server!
Hi there!
/quit
```

### File Transfer Session
```
Server Terminal:
$ ./server 8080
Server listening on port 8080
File transfer mode enabled
Connection established with client 127.0.0.1:54322
File transfer mode started. Receiving file...
Received 50 bytes...
File transfer completed. Total bytes received: 13
MD5: 5d41402abc4b2a76b9719d911017c592

Client Terminal:
$ echo "hello world" > test.txt
$ ./client 127.0.0.1 8080 test.txt
Connecting to server 127.0.0.1:8080
File transfer mode: test.txt
Connection established with server
File transfer mode started. Sending file: test.txt (12 bytes)
File transfer completed successfully. Total bytes sent: 12
```

## Help

For additional help:
```bash
make help          # Show available make targets
./client           # Show client usage
./server           # Show server usage
```