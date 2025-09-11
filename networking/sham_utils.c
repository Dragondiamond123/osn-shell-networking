#include "sham.h"

FILE* log_file = NULL;
int logging_enabled = 0;

void init_logging() {
    char* env_log = getenv("RUDP_LOG");
    if (env_log && strcmp(env_log, "1") == 0) {
        logging_enabled = 1;
    }
}

void open_log_file(const char* filename) {
    if (logging_enabled) {
        log_file = fopen(filename, "w");
        if (!log_file) {
            perror("Failed to open log file");
            logging_enabled = 0;
        }
    }
}

void close_logging() {
    if (log_file) {
        fclose(log_file);
        log_file = NULL;
    }
}

void log_event(const char* format, ...) {
    if (!logging_enabled || !log_file) return;
    
    char time_buffer[30];
    struct timeval tv;
    time_t curtime;
    
    gettimeofday(&tv, NULL);
    curtime = tv.tv_sec;
    
    strftime(time_buffer, 30, "%Y-%m-%d %H:%M:%S", localtime(&curtime));
    
    fprintf(log_file, "[%s.%06ld] [LOG] ", time_buffer, tv.tv_usec);
    
    va_list args;
    va_start(args, format);
    vfprintf(log_file, format, args);
    va_end(args);
    
    fprintf(log_file, "\n");
    fflush(log_file);
}

int create_packet(struct sham_packet* packet, uint32_t seq, uint32_t ack, 
                 uint16_t flags, uint16_t window, const char* data, size_t data_len) {
    if (!packet) return -1;
    
    packet->header.seq_num = htonl(seq);
    packet->header.ack_num = htonl(ack);
    packet->header.flags = htons(flags);
    packet->header.window_size = htons(window);
    
    if (data && data_len > 0) {
        if (data_len > MAX_DATA_SIZE) data_len = MAX_DATA_SIZE;
        memcpy(packet->data, data, data_len);
        packet->data_length = data_len;
    } else {
        packet->data_length = 0;
    }
    
    return 0;
}

int send_packet(int sockfd, struct sockaddr_in* addr, struct sham_packet* packet) {
    size_t packet_size = sizeof(struct sham_header) + packet->data_length;
    
    ssize_t sent = sendto(sockfd, packet, packet_size, 0, 
                         (struct sockaddr*)addr, sizeof(*addr));
    if (sent < 0) {
        perror("sendto failed");
        return -1;
    }
    
    return (int)sent;
}

int receive_packet(int sockfd, struct sockaddr_in* addr, socklen_t* addr_len, 
                  struct sham_packet* packet, double loss_rate) {
    ssize_t received = recvfrom(sockfd, packet, sizeof(struct sham_packet), 0, 
                               (struct sockaddr*)addr, addr_len);
    
    if (received < 0) {
        if (errno == EAGAIN || errno == EWOULDBLOCK) {
            return 0; 
        }
        perror("recvfrom failed");
        return -1;
    }
    
    if (received < (ssize_t)sizeof(struct sham_header)) {
        return -1; 
    }
    
   
    packet->header.seq_num = ntohl(packet->header.seq_num);
    packet->header.ack_num = ntohl(packet->header.ack_num);
    packet->header.flags = ntohs(packet->header.flags);
    packet->header.window_size = ntohs(packet->header.window_size);
    
    packet->data_length = received - sizeof(struct sham_header);
    
    
    if (loss_rate > 0.0 && packet->data_length > 0) {
        
        uint16_t control_flags = packet->header.flags & (SYN_FLAG | FIN_FLAG);
        
        if (control_flags == 0) { 
            double random_val = (double)rand() / RAND_MAX;
            if (random_val < loss_rate) {
                log_event("DROP DATA SEQ=%u", packet->header.seq_num);
                return 0; 
            }
        }
    }
    
    return (int)received;
}


#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wdeprecated-declarations"
void compute_md5(const char *filename, unsigned char *digest) {
    unsigned char buffer[BUFFER_SIZE];
    MD5_CTX ctx;
    MD5_Init(&ctx);

    FILE *file = fopen(filename, "rb");
    if (!file) {
        perror("File open failed for MD5");
        memset(digest, 0, MD5_DIGEST_LENGTH);
        return;
    }

    size_t bytes;
    while ((bytes = fread(buffer, 1, BUFFER_SIZE, file)) > 0) {
        MD5_Update(&ctx, buffer, bytes);
    }
    MD5_Final(digest, &ctx);
    fclose(file);
}
#pragma GCC diagnostic pop

void print_md5(unsigned char *digest) {
    printf("MD5: ");
    for (int i = 0; i < MD5_DIGEST_LENGTH; i++) {
        printf("%02x", digest[i]);
    }
    printf("\n");
}

long get_time_diff_ms(struct timeval *start, struct timeval *end) {
    return (end->tv_sec - start->tv_sec) * 1000 + 
           (end->tv_usec - start->tv_usec) / 1000;
}

void init_sliding_window(struct connection_state* conn) {
    conn->window_base = 0;
    conn->window_next = 0;
    conn->ooo_count = 0;
    conn->last_byte_sent = conn->seq_num;
    conn->last_byte_acked = conn->seq_num;
    conn->buffer_free = BUFFER_SIZE;
    conn->advertised_window = BUFFER_SIZE;
    
    for (int i = 0; i < DEFAULT_WINDOW_SIZE; i++) {
        conn->send_window[i].acked = 1;
        conn->send_window[i].retransmit_count = 0;
        conn->send_window[i].seq_start = 0;
        conn->send_window[i].seq_end = 0;
    }
}

int can_send_more_data(struct connection_state* conn) {
   
    if ((conn->window_next - conn->window_base) >= DEFAULT_WINDOW_SIZE) {
        return 0;
    }
    
    
    uint32_t unacked_bytes = conn->last_byte_sent - conn->last_byte_acked;
    if (unacked_bytes >= conn->window_size) {
        return 0;
    }
    
    return 1;
}

void update_advertised_window(struct connection_state* conn) {
    conn->advertised_window = conn->buffer_free;
    if (conn->advertised_window > BUFFER_SIZE) {
        conn->advertised_window = BUFFER_SIZE;
    }
}


int is_seq_before(uint32_t seq1, uint32_t seq2) {
    return (int32_t)(seq1 - seq2) < 0;
}

int is_seq_after(uint32_t seq1, uint32_t seq2) {
    return (int32_t)(seq1 - seq2) > 0;
}