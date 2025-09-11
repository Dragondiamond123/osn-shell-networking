# Compiler and flags
CC = gcc
CFLAGS = -Wall -Wextra -Werror -std=c99 -D_POSIX_C_SOURCE=200809L -D_DEFAULT_SOURCE
LDFLAGS = -lcrypto

# Source files
COMMON_SOURCES = sham_utils.c sham_protocol.c
CLIENT_SOURCES = client.c $(COMMON_SOURCES)
SERVER_SOURCES = server.c $(COMMON_SOURCES)

# Object files
CLIENT_OBJECTS = $(CLIENT_SOURCES:.c=.o)
SERVER_OBJECTS = $(SERVER_SOURCES:.c=.o)

# Targets
CLIENT_TARGET = client
SERVER_TARGET = server

# Default target
all: $(CLIENT_TARGET) $(SERVER_TARGET)

# Client target
$(CLIENT_TARGET): $(CLIENT_OBJECTS)
	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)

# Server target
$(SERVER_TARGET): $(SERVER_OBJECTS)
	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)

# Generic rule for object files
%.o: %.c sham.h
	$(CC) $(CFLAGS) -c $< -o $@

# Clean target
clean:
	rm -f $(CLIENT_OBJECTS) $(SERVER_OBJECTS) $(CLIENT_TARGET) $(SERVER_TARGET)
	rm -f client_log.txt server_log.txt received_file

# Test targets
test-local: $(CLIENT_TARGET) $(SERVER_TARGET)
	@echo "Starting local test..."
	@echo "Run in separate terminals:"
	@echo "Terminal 1: ./$(SERVER_TARGET) 8080"
	@echo "Terminal 2: ./$(CLIENT_TARGET) 127.0.0.1 8080 --chat"

test-file: $(CLIENT_TARGET) $(SERVER_TARGET)
	@echo "Testing file transfer..."
	@echo "Create a test file first: echo 'Hello World' > test.txt"
	@echo "Terminal 1: ./$(SERVER_TARGET) 8080"
	@echo "Terminal 2: ./$(CLIENT_TARGET) 127.0.0.1 8080 test.txt output.txt"

test-loss: $(CLIENT_TARGET) $(SERVER_TARGET)
	@echo "Testing with packet loss..."
	@echo "Terminal 1: RUDP_LOG=1 ./$(SERVER_TARGET) 8080 0.1"
	@echo "Terminal 2: RUDP_LOG=1 ./$(CLIENT_TARGET) 127.0.0.1 8080 --chat 0.1"

# Help target
help:
	@echo "Available targets:"
	@echo "  all        - Build both client and server"
	@echo "  client     - Build client only"
	@echo "  server     - Build server only"
	@echo "  clean      - Remove built files and logs"
	@echo "  test-local - Instructions for local testing"
	@echo "  test-file  - Instructions for file transfer test"
	@echo "  test-loss  - Instructions for packet loss test"
	@echo "  help       - Show this help message"

.PHONY: all clean test-local test-file test-loss help