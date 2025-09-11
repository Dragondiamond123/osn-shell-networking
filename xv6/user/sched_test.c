#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/fcntl.h"

#define NFORK 10
#define IO 5

// Simple delay function instead of sleep
void delay(int cycles) {
  for (volatile int i = 0; i < cycles; i++) {
    // Busy wait
  }
}

int main() {
  int n, pid;
  
  printf("Starting scheduler test with %d processes\n", NFORK);
  printf("First %d processes: IO-bound, Next %d: CPU-bound\n", IO, NFORK - IO);
  
  for (n = 0; n < NFORK; n++) {
    pid = fork();
    if (pid < 0)
      break;
    if (pid == 0) {
      printf("Process %d starting (%s)\n", n, (n < IO) ? "IO-bound" : "CPU-bound");
      
      if (n < IO) {
        // IO-bound process - simulate with shorter bursts and delays
        for (int j = 0; j < 10; j++) {
          delay(50000); // Short computation
          // Yield to simulate IO wait
          if (j % 3 == 0) {
            // printf("Process %d yielding...\n", n);
          }
        }
      } else {
        // CPU-bound process - intensive computation
        for (volatile int i = 0; i < 1000000000; i++) {
          if (i % 100000000 == 0) {
            // printf("Process %d working... (%d%%)\n", n, (i / 10000000));
          }
        }
      }
      
      printf("Process %d finished\n", n);
      exit(0);
    }
    delay(10000); // Small delay between forks
  }
  
  // Wait for all children to complete
  for (n = 0; n < NFORK; n++) {
    wait(0);
  }
  
  printf("All processes completed\n");
  exit(0);
}
