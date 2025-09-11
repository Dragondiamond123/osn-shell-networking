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
                        printf("Failed to send message, connection may be closed\n");
                        break;
                    }
                }
            }
        }

        if (FD_ISSET(conn->sockfd, &readfds)) {
            int result = receive_data_reliable(conn, receive_buffer, &received_len);
            if (result > 0) {
                receive_buffer[received_len] = '\0';
                printf("Client: %s\n", receive_buffer);
                fflush(stdout);
                
               
                conn->buffer_used = (conn->buffer_used > received_len) ? 
                                   (conn->buffer_used - received_len) : 0;
                conn->buffer_free = BUFFER_SIZE - conn->buffer_used;
                update_advertised_window(conn);
                
            } else if (result < 0) {
                printf("Connection closed by client\n");
              
                if (conn->fin_received && !conn->fin_sent) {
                    close_connection(conn, 0);
                }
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

void handle_file_transfer(struct connection_state* conn) {
    char filename[256] = "received_file";
    FILE* output_file = fopen(filename, "wb");
    if (!output_file) {
        perror("Failed to create output file");
        return;
    }

    char receive_buffer[MAX_DATA_SIZE];
    size_t total_received = 0;
    size_t received_len;
    int connection_closed = 0;
    int consecutive_timeouts = 0;
    const int max_consecutive_timeouts = 10;

    printf("File transfer mode started. Receiving file...\n");

    while (conn->connected && !connection_closed && 
           consecutive_timeouts < max_consecutive_timeouts) {
        
        int result = receive_data_reliable(conn, receive_buffer, &received_len);

        if (result > 0) {
            consecutive_timeouts = 0; 
            
            size_t written = fwrite(receive_buffer, 1, received_len, output_file);
            if (written != received_len) {
                perror("Failed to write to file");
                break;
            }
            
            total_received += received_len;
            
            
            if (total_received % (50 * MAX_DATA_SIZE) == 0 || received_len < MAX_DATA_SIZE) {
                printf("Received %zu bytes...\n", total_received);
            }
            
            conn->buffer_used = (conn->buffer_used > received_len) ? 
                               (conn->buffer_used - received_len) : 0;
            conn->buffer_free = BUFFER_SIZE - conn->buffer_used;
            update_advertised_window(conn);
            
        } else if (result < 0) {
            connection_closed = 1;
            printf("Connection close initiated\n");
            
            
            if (conn->fin_received && !conn->fin_sent) {
                close_connection(conn, 0);
            }
            break;
            
        } else {
           
            consecutive_timeouts++;
            if (consecutive_timeouts >= max_consecutive_timeouts) {
                printf("Too many consecutive timeouts, assuming transfer complete\n");
                break;
            }
        }
        
        
        if (conn->window_base < conn->window_next) {
            send_window_data(conn);
        }
        
       
        usleep(1000);
    }

    fclose(output_file);

    if (total_received > 0) {
        printf("File transfer completed. Total bytes received: %zu\n", total_received);
        
       
        usleep(50000);
        
        
        unsigned char digest[MD5_DIGEST_LENGTH];
        compute_md5(filename, digest);
        print_md5(digest);
    } else {
        printf("No data received or connection closed unexpectedly\n");
        unlink(filename);
    }
}

int main(int argc, char* argv[]) {
    if (argc < 2 || argc > 4) {
        fprintf(stderr, "Usage: %s <port> [--chat] [loss_rate]\n", argv[0]);
        fprintf(stderr, "Examples:\n");
        fprintf(stderr, "  %s 8080\n", argv[0]);
        fprintf(stderr, "  %s 8080 --chat\n", argv[0]);
        fprintf(stderr, "  %s 8080 0.1\n", argv[0]);
        fprintf(stderr, "  %s 8080 --chat 0.1\n", argv[0]);
        exit(1);
    }

    int port = atoi(argv[1]);
    int chat_mode = 0;
    double loss_rate = 0.0;

  //LLM GENERATED CODE BELOW
    for (int i = 2; i < argc; i++) {
        if (strcmp(argv[i], "--chat") == 0) {
            chat_mode = 1;
        } else {
            char* endptr;
            double rate = strtod(argv[i], &endptr);
            if (*endptr == '\0' && rate >= 0.0 && rate <= 1.0) {
                loss_rate = rate;
            } else {
                fprintf(stderr, "Invalid loss rate: %s\n", argv[i]);
                exit(1);
            }
        }
    }

   
    if (port <= 0 || port > 65535) {
        fprintf(stderr, "Invalid port number: %d\n", port);
        exit(1);
    }

  
    init_logging();
    open_log_file("server_log.txt");

  
    srand(time(NULL) + getpid());

   
    int sockfd = socket(AF_INET, SOCK_DGRAM, 0);
    if (sockfd < 0) {
        perror("socket creation failed");
        close_logging();
        exit(1);
    }

    int reuse = 1;
    if (setsockopt(sockfd, SOL_SOCKET, SO_REUSEADDR, &reuse, sizeof(reuse)) < 0) {
        perror("setsockopt failed");
        close(sockfd);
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
    server_addr.sin_addr.s_addr = INADDR_ANY;
    server_addr.sin_port = htons(port);

   
    if (bind(sockfd, (struct sockaddr*)&server_addr, sizeof(server_addr)) < 0) {
        perror("bind failed");
        close(sockfd);
        close_logging();
        exit(1);
    }

    printf("Server listening on port %d\n", port);
    if (chat_mode) {
        printf("Chat mode enabled\n");
    } else {
        printf("File transfer mode enabled\n");
    }
    if (loss_rate > 0.0) {
        printf("Packet loss simulation: %.2f%%\n", loss_rate * 100);
    }
    //LLM GENERATED CODE ABOVE
    
    struct connection_state conn;
    memset(&conn, 0, sizeof(conn));
    conn.sockfd = sockfd;
    conn.addr_len = sizeof(conn.addr);
    conn.window_size = BUFFER_SIZE;
    conn.buffer_used = 0;
    conn.buffer_free = BUFFER_SIZE;
    conn.loss_rate = loss_rate;
    conn.state = CONN_CLOSED;

  
    int handshake_result = perform_handshake_server(&conn);
    if (handshake_result <= 0) {
        printf("Handshake failed or timeout\n");
        close(sockfd);
        close_logging();
        return 1;
    }

    printf("Connection established with client %s:%d\n", 
           inet_ntoa(conn.addr.sin_addr), ntohs(conn.addr.sin_port));

    
    if (chat_mode) {
        handle_chat_mode(&conn);
    } else {
        handle_file_transfer(&conn);
    }

    printf("Connection terminated\n");
    close(sockfd);
    close_logging();
    return 0;
}