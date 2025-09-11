#include "sham.h"

void handle_chat_mode(struct connection_state* conn) {
    char input_buffer[MAX_DATA_SIZE];
    char receive_buffer[MAX_DATA_SIZE];
    size_t received_len;
    fd_set readfds;
    int max_fd;
    
    printf("Chat mode started. Type messages or '/quit' to exit.\n");
    fflush(stdout);
    
    while (conn->connected && conn->state == CONN_ESTABLISHED) {
        FD_ZERO(&readfds);
        FD_SET(STDIN_FILENO, &readfds);
        FD_SET(conn->sockfd, &readfds);
        max_fd = (conn->sockfd > STDIN_FILENO) ? conn->sockfd : STDIN_FILENO;
        
        struct timeval timeout;
        timeout.tv_sec = 1;
        timeout.tv_usec = 0;
        
        int activity = select(max_fd + 1, &readfds, NULL, NULL, &timeout);
        
        if (activity < 0) {
            perror("select error");
            break;
        }
        
        
        if (FD_ISSET(STDIN_FILENO, &readfds)) {
            if (fgets(input_buffer, sizeof(input_buffer), stdin)) {
                
                input_buffer[strcspn(input_buffer, "\n")] = 0;
                
                if (strcmp(input_buffer, "/quit") == 0) {
                    printf("Initiating connection close...\n");
                    close_connection(conn, 1);
                    break;
                }
                
                if (strlen(input_buffer) > 0) {
                    if (send_data_reliable(conn, input_buffer, strlen(input_buffer)) < 0) {
                        printf("Failed to send message\n");
                        break;
                    }
                }
            }
        }
        
        
        if (FD_ISSET(conn->sockfd, &readfds)) {
            int result = receive_data_reliable(conn, receive_buffer, &received_len);
            if (result > 0) {
                receive_buffer[received_len] = '\0';
                printf("Server: %s\n", receive_buffer);
                fflush(stdout);
                
                
                conn->buffer_used = (conn->buffer_used > received_len) ? 
                                   (conn->buffer_used - received_len) : 0;
                conn->buffer_free = BUFFER_SIZE - conn->buffer_used;
                update_advertised_window(conn);
                
            } else if (result < 0) {
                printf("Connection closed by server\n");
                break;
            }
        }
        
        
        if (conn->window_base < conn->window_next) {
            if (send_window_data(conn) < 0) {
                printf("Connection error\n");
                break;
            }
        }
    }
}

void handle_file_transfer(struct connection_state* conn, const char* input_file) {
    FILE* file = fopen(input_file, "rb");
    if (!file) {
        perror("Failed to open input file");
        return;
    }
    
    
    fseek(file, 0, SEEK_END);
    long file_size = ftell(file);
    fseek(file, 0, SEEK_SET);
    
    char buffer[MAX_DATA_SIZE];
    size_t bytes_read;
    size_t total_sent = 0;
    
    printf("File transfer mode started. Sending file: %s (%ld bytes)\n", input_file, file_size);
    
    while ((bytes_read = fread(buffer, 1, MAX_DATA_SIZE, file)) > 0 && conn->connected) {
        if (send_data_reliable(conn, buffer, bytes_read) < 0) {
            printf("Failed to send data chunk\n");
            break;
        }
        total_sent += bytes_read;
        
        
        if (total_sent % (10 * MAX_DATA_SIZE) == 0 || bytes_read < MAX_DATA_SIZE) {
            printf("Sent %zu bytes (total: %zu bytes, %.1f%%)\n", 
                   bytes_read, total_sent, (double)total_sent / file_size * 100);
        }
    }
    
    fclose(file);
    
    if (total_sent == (size_t)file_size && conn->connected) {
        printf("File transfer completed successfully. Total bytes sent: %zu\n", total_sent);
        
        
        usleep(100000);
        
        
        close_connection(conn, 1);
    } else {
        printf("File transfer incomplete. Sent: %zu / %ld bytes\n", total_sent, file_size);
    }
}
 // LLM GENERATED CODE BELOW 
int main(int argc, char* argv[]) {
    if (argc < 3) {
        fprintf(stderr, "Usage: %s <server_ip> <server_port> [<input_file> [<output_file_name>]] [--chat] [loss_rate]\n", argv[0]);
        fprintf(stderr, "Examples:\n");
        fprintf(stderr, "  %s 127.0.0.1 8080 --chat\n", argv[0]);
        fprintf(stderr, "  %s 127.0.0.1 8080 input.txt output.txt\n", argv[0]);
        fprintf(stderr, "  %s 127.0.0.1 8080 input.txt output.txt 0.1\n", argv[0]);
        exit(1);
    }
    
    char* server_ip = argv[1];
    int server_port = atoi(argv[2]);
    int chat_mode = 0;
    char* input_file = NULL;
    char* output_file = NULL;
    double loss_rate = 0.0;
    
   

    for (int i = 3; i < argc; i++) {
        if (strcmp(argv[i], "--chat") == 0) {
            chat_mode = 1;
        } else {
            
            char* endptr;
            double rate = strtod(argv[i], &endptr);
            
            if (*endptr == '\0' && rate >= 0.0 && rate <= 1.0) {
                loss_rate = rate;
            } else if (!input_file && !chat_mode) {
                input_file = argv[i];
            } else if (!output_file && input_file && !chat_mode) {
                output_file = argv[i];
            }
        }
    }
   
    
    if (!chat_mode && !input_file) {
        fprintf(stderr, "Error: Must specify input file for file transfer mode or use --chat flag\n");
        exit(1);
    }
    
    if (server_port <= 0 || server_port > 65535) {
        fprintf(stderr, "Error: Invalid port number: %d\n", server_port);
        exit(1);
    }
    
    
    init_logging();
    open_log_file("client_log.txt");
    
    
    srand(time(NULL));
     //LLM GENERATED CODE ABOVE
    
    int sockfd = socket(AF_INET, SOCK_DGRAM, 0);
    if (sockfd < 0) {
        perror("socket creation failed");
        close_logging();
        exit(1);
    }
    
    
    int flags = fcntl(sockfd, F_GETFL, 0);
    if (fcntl(sockfd, F_SETFL, flags | O_NONBLOCK) < 0) {
        perror("fcntl failed");
        close(sockfd);
        close_logging();
        exit(1);
    }
    
    
    struct sockaddr_in server_addr;
    memset(&server_addr, 0, sizeof(server_addr));
    server_addr.sin_family = AF_INET;
    server_addr.sin_port = htons(server_port);
    
    if (inet_pton(AF_INET, server_ip, &server_addr.sin_addr) <= 0) {
        perror("Invalid address/ Address not supported");
        close(sockfd);
        close_logging();
        exit(1);
    }
    
    printf("Connecting to server %s:%d\n", server_ip, server_port);
    if (chat_mode) {
        printf("Chat mode enabled\n");
    } else {
        printf("File transfer mode: %s\n", input_file);
        if (output_file) {
            printf("Output file name: %s\n", output_file);
        }
    }
    if (loss_rate > 0.0) {
        printf("Packet loss simulation: %.2f%%\n", loss_rate * 100);
    }
    
    
    struct connection_state conn;
    memset(&conn, 0, sizeof(conn));
    conn.sockfd = sockfd;
    conn.addr = server_addr;
    conn.addr_len = sizeof(server_addr);
    conn.window_size = DEFAULT_WINDOW_SIZE;
    conn.buffer_used = 0;
    conn.buffer_free = BUFFER_SIZE;
    conn.loss_rate = loss_rate;
    conn.state = CONN_CLOSED;
    
    
    if (perform_handshake_client(&conn) < 0) {
        printf("Handshake failed\n");
        close(sockfd);
        close_logging();
        exit(1);
    }
    
    printf("Connection established with server\n");
    
    
    if (chat_mode) {
        handle_chat_mode(&conn);
    } else {
        handle_file_transfer(&conn, input_file);
    }
    
    printf("Connection closed\n");
    close(sockfd);
    close_logging();
    return 0;
}