#include "sham.h"

int perform_handshake_client(struct connection_state* conn) {
    struct sham_packet packet;
    struct timeval timeout;
    fd_set readfds;
    int retries = 0;
    
    // Initialize random sequence number
    srand(time(NULL) + getpid());
    conn->seq_num = rand() % 10000;
    
    // LLM GENERATED CODE BELOW
    while (retries < MAX_RETRIES) {
        create_packet(&packet, conn->seq_num, 0, SYN_FLAG, BUFFER_SIZE, NULL, 0);
        if (send_packet(conn->sockfd, &conn->addr, &packet) < 0) {
            return -1;
        }
        log_event("SND SYN SEQ=%u", conn->seq_num);
        
        // Wait for SYN-ACK
        FD_ZERO(&readfds);
        FD_SET(conn->sockfd, &readfds);
        timeout.tv_sec = 0;
        timeout.tv_usec = TIMEOUT_MS * 1000;
        
        if (select(conn->sockfd + 1, &readfds, NULL, NULL, &timeout) > 0) {
            if (receive_packet(conn->sockfd, &conn->addr, &conn->addr_len, &packet, 0.0) > 0) {
                if ((packet.header.flags & (SYN_FLAG | ACK_FLAG)) == (SYN_FLAG | ACK_FLAG) &&
                    packet.header.ack_num == conn->seq_num + 1) {
                    
                    log_event("RCV SYN-ACK SEQ=%u ACK=%u", packet.header.seq_num, packet.header.ack_num);
                    
                    // Step 3: Send ACK
                    uint32_t server_seq = packet.header.seq_num;
                    conn->ack_num = server_seq + 1;
                    conn->seq_num++;
                    conn->window_size = packet.header.window_size;
                    conn->expected_seq = conn->ack_num; // Fixed: expect server's next seq
                    
                    create_packet(&packet, conn->seq_num, conn->ack_num, ACK_FLAG, BUFFER_SIZE, NULL, 0);
                    if (send_packet(conn->sockfd, &conn->addr, &packet) < 0) {
                        return -1;
                    }
                    log_event("SND ACK FOR SYN");
                    
                    conn->connected = 1;
                    conn->state = CONN_ESTABLISHED;
                    init_sliding_window(conn);
                    return 0;
                }
            }
        }
        retries++;
    }
    
    return -1; // Handshake failed
}

int perform_handshake_server(struct connection_state* conn) {
    struct sham_packet packet;
    struct timeval timeout;
    fd_set readfds;
    
    // Wait for SYN
    while (1) {
        FD_ZERO(&readfds);
        FD_SET(conn->sockfd, &readfds);
        timeout.tv_sec = 30; // Long timeout for server
        timeout.tv_usec = 0;
        
        if (select(conn->sockfd + 1, &readfds, NULL, NULL, &timeout) > 0) {
            if (receive_packet(conn->sockfd, &conn->addr, &conn->addr_len, &packet, conn->loss_rate) > 0) {
                if (packet.header.flags & SYN_FLAG) {
                    log_event("RCV SYN SEQ=%u", packet.header.seq_num);
                    
                    // Initialize server sequence number
                    srand(time(NULL) + getpid());
                    conn->seq_num = rand() % 10000;
                    uint32_t client_seq = packet.header.seq_num;
                    conn->ack_num = client_seq + 1;
                    conn->expected_seq = conn->ack_num; // Fixed: expect client's next seq
                    
                    // Send SYN-ACK
                    create_packet(&packet, conn->seq_num, conn->ack_num, 
                                SYN_FLAG | ACK_FLAG, BUFFER_SIZE, NULL, 0);
                    if (send_packet(conn->sockfd, &conn->addr, &packet) < 0) {
                        return -1;
                    }
                    log_event("SND SYN-ACK SEQ=%u ACK=%u", conn->seq_num, conn->ack_num);
                    
                    // Wait for ACK
                    FD_ZERO(&readfds);
                    FD_SET(conn->sockfd, &readfds);
                    timeout.tv_sec = 5;
                    timeout.tv_usec = 0;
                    
                    if (select(conn->sockfd + 1, &readfds, NULL, NULL, &timeout) > 0) {
                        if (receive_packet(conn->sockfd, &conn->addr, &conn->addr_len, &packet, conn->loss_rate) > 0) {
                            if ((packet.header.flags & ACK_FLAG) && 
                                packet.header.ack_num == conn->seq_num + 1) {
                                log_event("RCV ACK FOR SYN");
                                conn->seq_num++;
                                conn->connected = 1;
                                conn->state = CONN_ESTABLISHED;
                                init_sliding_window(conn);
                                return 1;
                            }
                        }
                    }
                }
            }
        } else {
            return -1; // Timeout
        }
    }
}
//LLM CODE GENERATED ABOVE

int send_data_reliable(struct connection_state* conn, const char* data, size_t data_len) {
    if (!conn->connected || !data || data_len == 0) return -1;
    
    size_t offset = 0;
    while (offset < data_len && conn->connected) {
        // Wait for window space
        while (!can_send_more_data(conn) && conn->connected) {
            if (send_window_data(conn) < 0) return -1;
            usleep(1000); // Brief delay
        }
        
        if (!conn->connected) break;
        
        size_t chunk_size = (data_len - offset > MAX_DATA_SIZE) ? 
                           MAX_DATA_SIZE : (data_len - offset);
        
        // Add packet to sliding window
        int window_index = conn->window_next % DEFAULT_WINDOW_SIZE;
        struct window_entry* entry = &conn->send_window[window_index];
        
        create_packet(&entry->packet, conn->seq_num, conn->ack_num, 0, 
                     conn->advertised_window, data + offset, chunk_size);
        gettimeofday(&entry->timestamp, NULL);
        entry->acked = 0;
        entry->retransmit_count = 0;
        entry->seq_start = conn->seq_num;
        entry->seq_end = conn->seq_num + chunk_size;
        
        // Send packet
        if (send_packet(conn->sockfd, &conn->addr, &entry->packet) < 0) {
            return -1;
        }
        log_event("SND DATA SEQ=%u LEN=%zu", conn->seq_num, chunk_size);
        
        conn->seq_num += chunk_size;
        conn->last_byte_sent += chunk_size;
        conn->window_next++;
        offset += chunk_size;
    }
    
    // Wait for all packets to be acknowledged
    while (conn->window_base < conn->window_next && conn->connected) {
        if (send_window_data(conn) < 0) return -1;
        usleep(10000); // 10ms delay to prevent busy waiting
    }
    
    return conn->connected ? 0 : -1;
}

int send_window_data(struct connection_state* conn) {
    struct sham_packet packet;
    struct timeval timeout;
    fd_set readfds;
    
    // Check for ACKs with longer timeout for better reliability
    FD_ZERO(&readfds);
    FD_SET(conn->sockfd, &readfds);
    timeout.tv_sec = 0;
    timeout.tv_usec = 50000; // 50ms instead of 10ms
    
    if (select(conn->sockfd + 1, &readfds, NULL, NULL, &timeout) > 0) {
        if (receive_packet(conn->sockfd, &conn->addr, &conn->addr_len, &packet, conn->loss_rate) > 0) {
            if (packet.header.flags & ACK_FLAG) {
                handle_ack(conn, packet.header.ack_num, packet.header.window_size);
            } else if (packet.header.flags & FIN_FLAG) {
                log_event("RCV FIN SEQ=%u", packet.header.seq_num);
                // Handle FIN in connection termination logic
                return -1;
            }
        }
    }
    
    // Check for timeouts and retransmit
    check_timeouts(conn);
    
    return 0;
}

void handle_ack(struct connection_state* conn, uint32_t ack_num, uint16_t window_size) {
    log_event("RCV ACK=%u", ack_num);
    
    // Update receiver window size for flow control
    conn->window_size = window_size;
    if (conn->window_size == 0) {
        log_event("FLOW WIN UPDATE=0");
    } else if (window_size != conn->window_size) {
        log_event("FLOW WIN UPDATE=%u", window_size);
    }
    
    // Fixed cumulative ACK handling
    int acked_packets = 0;
    while (conn->window_base < conn->window_next) {
        int window_index = conn->window_base % DEFAULT_WINDOW_SIZE;
        struct window_entry* entry = &conn->send_window[window_index];
        
        // Cumulative ACK: acknowledge all packets with seq_end <= ack_num
        if (entry->seq_end <= ack_num) {
            if (!entry->acked) {
                entry->acked = 1;
                conn->last_byte_acked = entry->seq_end;
                acked_packets++;
            }
            conn->window_base++;
        } else {
            break; // Stop at first unacknowledged packet
        }
    }
    
    if (acked_packets > 0) {
        log_event("ACK processed, %d packets acknowledged", acked_packets);
    }
}

void check_timeouts(struct connection_state* conn) {
    struct timeval current_time;
    gettimeofday(&current_time, NULL);
    
    for (int i = conn->window_base; i < conn->window_next; i++) {
        int window_index = i % DEFAULT_WINDOW_SIZE;
        struct window_entry* entry = &conn->send_window[window_index];
        
        if (!entry->acked && 
            get_time_diff_ms(&entry->timestamp, &current_time) > TIMEOUT_MS) {
            
            if (entry->retransmit_count < MAX_RETRIES) {
                log_event("TIMEOUT SEQ=%u", entry->seq_start);
                log_event("RETX DATA SEQ=%u LEN=%zu", entry->seq_start, entry->packet.data_length);
                
                // Update packet with current ACK and window before retransmit
                entry->packet.header.ack_num = htonl(conn->ack_num);
                entry->packet.header.window_size = htons(conn->advertised_window);
                
                // Retransmit packet
                send_packet(conn->sockfd, &conn->addr, &entry->packet);
                gettimeofday(&entry->timestamp, NULL);
                entry->retransmit_count++;
            } else {
                // Too many retransmissions, connection may be lost
                log_event("MAX RETRIES EXCEEDED SEQ=%u", entry->seq_start);
                conn->connected = 0;
                return;
            }
        }
    }
}

int receive_data_reliable(struct connection_state* conn, char* buffer, size_t* received_len) {
    struct sham_packet packet;
    struct timeval timeout;
    fd_set readfds;
    
    *received_len = 0;
    
    FD_ZERO(&readfds);
    FD_SET(conn->sockfd, &readfds);
    timeout.tv_sec = 0;
    timeout.tv_usec = 100000; // 100ms timeout
    
    if (select(conn->sockfd + 1, &readfds, NULL, NULL, &timeout) > 0) {
        if (receive_packet(conn->sockfd, &conn->addr, &conn->addr_len, &packet, conn->loss_rate) > 0) {
            
            // Handle FIN packet for connection termination
            if (packet.header.flags & FIN_FLAG) {
                log_event("RCV FIN SEQ=%u", packet.header.seq_num);
                conn->fin_received = 1;
                conn->fin_seq = packet.header.seq_num;
                
                // Send ACK for the FIN
                struct sham_packet ack_packet;
                create_packet(&ack_packet, conn->seq_num, packet.header.seq_num + 1, 
                             ACK_FLAG, conn->advertised_window, NULL, 0);
                send_packet(conn->sockfd, &conn->addr, &ack_packet);
                log_event("SND ACK FOR FIN");
                
                conn->state = CONN_CLOSE_WAIT;
                conn->expected_seq = packet.header.seq_num + 1;
                return -1; // Signal connection closing
            }
            
            // Handle pure ACK packets (no data)
            if ((packet.header.flags & ACK_FLAG) && packet.data_length == 0) {
                handle_ack(conn, packet.header.ack_num, packet.header.window_size);
                return 0;
            }
            
            // Handle data packets
            if (packet.data_length > 0) {
                log_event("RCV DATA SEQ=%u LEN=%zu", packet.header.seq_num, packet.data_length);
                
                if (packet.header.seq_num == conn->expected_seq) {
                    // In-order packet - deliver immediately
                    memcpy(buffer, packet.data, packet.data_length);
                    *received_len = packet.data_length;
                    conn->expected_seq += packet.data_length;
                    conn->ack_num = conn->expected_seq;
                    
                    // Update buffer space for flow control
                    if (conn->buffer_used + packet.data_length <= BUFFER_SIZE) {
                        conn->buffer_used += packet.data_length;
                        conn->buffer_free = BUFFER_SIZE - conn->buffer_used;
                    }
                    update_advertised_window(conn);
                    
                    // Check for buffered out-of-order packets that are now in order
                    int delivered_more = 1;
                    while (delivered_more && *received_len < MAX_DATA_SIZE) {
                        delivered_more = 0;
                        for (int i = 0; i < conn->ooo_count; i++) {
                            if (conn->ooo_buffer[i].header.seq_num == conn->expected_seq) {
                                size_t remaining_space = MAX_DATA_SIZE - *received_len;
                                if (conn->ooo_buffer[i].data_length <= remaining_space) {
                                    memcpy(buffer + *received_len, conn->ooo_buffer[i].data, 
                                          conn->ooo_buffer[i].data_length);
                                    *received_len += conn->ooo_buffer[i].data_length;
                                    conn->expected_seq += conn->ooo_buffer[i].data_length;
                                    conn->ack_num = conn->expected_seq;
                                    
                                    // Update buffer usage
                                    if (conn->buffer_used + conn->ooo_buffer[i].data_length <= BUFFER_SIZE) {
                                        conn->buffer_used += conn->ooo_buffer[i].data_length;
                                        conn->buffer_free = BUFFER_SIZE - conn->buffer_used;
                                    }
                                    update_advertised_window(conn);
                                    
                                    // Remove from out-of-order buffer
                                    for (int j = i; j < conn->ooo_count - 1; j++) {
                                        conn->ooo_buffer[j] = conn->ooo_buffer[j + 1];
                                    }
                                    conn->ooo_count--;
                                    delivered_more = 1;
                                    break;
                                }
                            }
                        }
                    }
                    
                    // Send cumulative ACK
                    struct sham_packet ack_packet;
                    create_packet(&ack_packet, conn->seq_num, conn->ack_num, ACK_FLAG, 
                                conn->advertised_window, NULL, 0);
                    send_packet(conn->sockfd, &conn->addr, &ack_packet);
                    log_event("SND ACK=%u WIN=%u", conn->ack_num, conn->advertised_window);
                    
                    return 1; // Data received
                    
                } else if (packet.header.seq_num > conn->expected_seq) {
                    // Out-of-order packet - buffer it if we have space
                    if (conn->ooo_count < DEFAULT_WINDOW_SIZE) {
                        // Check if we already have this packet
                        int duplicate = 0;
                        for (int i = 0; i < conn->ooo_count; i++) {
                            if (conn->ooo_buffer[i].header.seq_num == packet.header.seq_num) {
                                duplicate = 1;
                                break;
                            }
                        }
                        
                        if (!duplicate) {
                            conn->ooo_buffer[conn->ooo_count] = packet;
                            conn->ooo_count++;
                        }
                    }
                    
                    // Send duplicate ACK for fast retransmit
                    struct sham_packet ack_packet;
                    create_packet(&ack_packet, conn->seq_num, conn->expected_seq, ACK_FLAG, 
                                conn->advertised_window, NULL, 0);
                    send_packet(conn->sockfd, &conn->addr, &ack_packet);
                    log_event("SND ACK=%u WIN=%u", conn->expected_seq, conn->advertised_window);
                }
                // Ignore duplicate packets (seq_num < expected_seq)
            }
        }
    }
    
    return 0; // No data or timeout
}

int close_connection(struct connection_state* conn, int is_initiator) {
    struct sham_packet packet;
    struct timeval timeout;
    fd_set readfds;
    int retries = 0;
    
    if (!conn->connected && conn->state == CONN_CLOSED) return 0;
    
    if (is_initiator) {
        // INITIATOR SIDE: Start four-way handshake
        conn->state = CONN_FIN_WAIT_1;
        
        // Step 1: Send FIN
        while (retries < MAX_RETRIES && conn->state != CONN_CLOSED) {
            create_packet(&packet, conn->seq_num, conn->ack_num, FIN_FLAG, 
                         conn->advertised_window, NULL, 0);
            send_packet(conn->sockfd, &conn->addr, &packet);
            log_event("SND FIN SEQ=%u", conn->seq_num);
            conn->fin_sent = 1;
            
            // Wait for ACK of our FIN
            FD_ZERO(&readfds);
            FD_SET(conn->sockfd, &readfds);
            timeout.tv_sec = 2;
            timeout.tv_usec = 0;
            
            if (select(conn->sockfd + 1, &readfds, NULL, NULL, &timeout) > 0) {
                if (receive_packet(conn->sockfd, &conn->addr, &conn->addr_len, 
                                 &packet, conn->loss_rate) > 0) {
                    
                    if (packet.header.flags & ACK_FLAG && 
                        packet.header.ack_num == conn->seq_num + 1) {
                        log_event("RCV ACK FOR FIN");
                        conn->state = CONN_FIN_WAIT_2;
                        break;
                    }
                    
                    // Handle simultaneous FIN
                    if (packet.header.flags & FIN_FLAG) {
                        log_event("RCV FIN SEQ=%u", packet.header.seq_num);
                        
                        // Send ACK for their FIN
                        struct sham_packet ack_packet;
                        create_packet(&ack_packet, conn->seq_num + 1, packet.header.seq_num + 1, 
                                     ACK_FLAG, conn->advertised_window, NULL, 0);
                        send_packet(conn->sockfd, &conn->addr, &ack_packet);
                        log_event("SND ACK FOR FIN");
                        
                        conn->state = CONN_CLOSING;
                        conn->expected_seq = packet.header.seq_num + 1;
                        break;
                    }
                }
            }
            retries++;
        }
        
        // Step 2: Wait for their FIN (if in FIN_WAIT_2)
        if (conn->state == CONN_FIN_WAIT_2) {
            retries = 0;
            while (retries < MAX_RETRIES) {
                FD_ZERO(&readfds);
                FD_SET(conn->sockfd, &readfds);
                timeout.tv_sec = 5;
                timeout.tv_usec = 0;
                
                if (select(conn->sockfd + 1, &readfds, NULL, NULL, &timeout) > 0) {
                    if (receive_packet(conn->sockfd, &conn->addr, &conn->addr_len, 
                                     &packet, conn->loss_rate) > 0) {
                        if (packet.header.flags & FIN_FLAG) {
                            log_event("RCV FIN SEQ=%u", packet.header.seq_num);
                            
                            // Send final ACK
                            create_packet(&packet, conn->seq_num + 1, packet.header.seq_num + 1, 
                                        ACK_FLAG, conn->advertised_window, NULL, 0);
                            send_packet(conn->sockfd, &conn->addr, &packet);
                            log_event("SND ACK FOR FIN");
                            
                            conn->state = CONN_TIME_WAIT;
                            break;
                        }
                    }
                }
                retries++;
            }
        }
        
        // Wait in TIME_WAIT state briefly
        if (conn->state == CONN_TIME_WAIT || conn->state == CONN_CLOSING) {
            usleep(100000); // 100ms
        }
        
    } else {
        // RESPONDER SIDE: Complete four-way handshake
        if (conn->fin_received && conn->state == CONN_CLOSE_WAIT) {
            // Send our FIN
            create_packet(&packet, conn->seq_num, conn->expected_seq, FIN_FLAG, 
                         conn->advertised_window, NULL, 0);
            send_packet(conn->sockfd, &conn->addr, &packet);
            log_event("SND FIN SEQ=%u", conn->seq_num);
            
            conn->state = CONN_LAST_ACK;
            
            // Wait for final ACK
            retries = 0;
            while (retries < MAX_RETRIES) {
                FD_ZERO(&readfds);
                FD_SET(conn->sockfd, &readfds);
                timeout.tv_sec = 2;
                timeout.tv_usec = 0;
                
                if (select(conn->sockfd + 1, &readfds, NULL, NULL, &timeout) > 0) {
                    if (receive_packet(conn->sockfd, &conn->addr, &conn->addr_len, 
                                     &packet, conn->loss_rate) > 0) {
                        if (packet.header.flags & ACK_FLAG && 
                            packet.header.ack_num == conn->seq_num + 1) {
                            log_event("RCV ACK FOR FIN");
                            break;
                        }
                    }
                }
                
                // Retransmit FIN if no ACK received
                send_packet(conn->sockfd, &conn->addr, &packet);
                log_event("RETX FIN SEQ=%u", conn->seq_num);
                retries++;
            }
        }
    }
    
    conn->connected = 0;
    conn->state = CONN_CLOSED;
    return 0;
}