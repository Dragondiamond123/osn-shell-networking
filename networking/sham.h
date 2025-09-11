#ifndef SHAM_H
#define SHAM_H

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <errno.h>
#include <time.h>
#include <fcntl.h>
#include <sys/select.h>
#include <openssl/md5.h>
#include <stdarg.h>


struct sham_header {
    uint32_t seq_num;      
    uint32_t ack_num;     
    uint16_t flags;       
    uint16_t window_size; 
};


#define SYN_FLAG 0x1
#define ACK_FLAG 0x2
#define FIN_FLAG 0x4

#define MAX_PACKET_SIZE 1024
#define MAX_DATA_SIZE 1024
#define DEFAULT_WINDOW_SIZE 10
#define BUFFER_SIZE 8192
#define TIMEOUT_MS 500
#define MAX_RETRIES 5


typedef enum {
    CONN_ESTABLISHED,
    CONN_FIN_WAIT_1,
    CONN_FIN_WAIT_2,
    CONN_CLOSE_WAIT,
    CONN_CLOSING,
    CONN_LAST_ACK,
    CONN_TIME_WAIT,
    CONN_CLOSED
} connection_state_t;


struct sham_packet {
    struct sham_header header;
    char data[MAX_DATA_SIZE];
    size_t data_length;
};


struct window_entry {
    struct sham_packet packet;
    struct timeval timestamp;
    int acked;
    int retransmit_count;
    uint32_t seq_start;
    uint32_t seq_end;
};


struct connection_state {
    int sockfd;
    struct sockaddr_in addr;
    socklen_t addr_len;
    uint32_t seq_num;
    uint32_t ack_num;
    uint32_t expected_seq;
    uint16_t window_size;
    uint16_t advertised_window;
    connection_state_t state;
    int connected;
    char receive_buffer[BUFFER_SIZE];
    size_t buffer_used;
    size_t buffer_free;
    
   
    struct window_entry send_window[DEFAULT_WINDOW_SIZE];
    int window_base;
    int window_next;
    uint32_t last_byte_sent;
    uint32_t last_byte_acked;
    
    
    struct sham_packet ooo_buffer[DEFAULT_WINDOW_SIZE];
    int ooo_count;
    
   
    double loss_rate;
    
   
    int fin_received;
    int fin_sent;
    uint32_t fin_seq;
};


void log_event(const char* format, ...);
void init_logging();
void close_logging();
void open_log_file(const char* filename);

int create_packet(struct sham_packet* packet, uint32_t seq, uint32_t ack, 
                 uint16_t flags, uint16_t window, const char* data, size_t data_len);
int send_packet(int sockfd, struct sockaddr_in* addr, struct sham_packet* packet);
int receive_packet(int sockfd, struct sockaddr_in* addr, socklen_t* addr_len, 
                  struct sham_packet* packet, double loss_rate);
int perform_handshake_client(struct connection_state* conn);
int perform_handshake_server(struct connection_state* conn);
int send_data_reliable(struct connection_state* conn, const char* data, size_t data_len);
int receive_data_reliable(struct connection_state* conn, char* buffer, size_t* received_len);
int close_connection(struct connection_state* conn, int is_initiator);


void init_sliding_window(struct connection_state* conn);
int send_window_data(struct connection_state* conn);
void handle_ack(struct connection_state* conn, uint32_t ack_num, uint16_t window_size);
void check_timeouts(struct connection_state* conn);
int can_send_more_data(struct connection_state* conn);
void update_advertised_window(struct connection_state* conn);


void compute_md5(const char *filename, unsigned char *digest);
void print_md5(unsigned char *digest);
long get_time_diff_ms(struct timeval *start, struct timeval *end);
int is_seq_before(uint32_t seq1, uint32_t seq2);
int is_seq_after(uint32_t seq1, uint32_t seq2);


extern FILE* log_file;
extern int logging_enabled;

#endif