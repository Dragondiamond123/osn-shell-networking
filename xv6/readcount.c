#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/fcntl.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
  int fd;
  char buf[100];
  int initial_count, final_count;
  
  // Get initial read count
  initial_count = getreadcount();
  printf("Initial read count: %d\n", initial_count);
  
  // Create a test file with some content
  fd = open("test_file.txt", O_CREATE | O_WRONLY);
  if(fd < 0) {
    printf("Error: cannot create test file\n");
    exit(1);
  }
  
  // Write exactly 100 bytes to the file
  for(int i = 0; i < 100; i++) {
    buf[i] = 'A' + (i % 26);  // Fill with A-Z pattern
  }
  
  if(write(fd, buf, 100) != 100) {
    printf("Error: cannot write to test file\n");
    close(fd);
    exit(1);
  }
  close(fd);
  
  // Read 100 bytes from the file
  fd = open("test_file.txt", O_RDONLY);
  if(fd < 0) {
    printf("Error: cannot open test file for reading\n");
    exit(1);
  }
  
  if(read(fd, buf, 100) != 100) {
    printf("Error: cannot read from test file\n");
    close(fd);
    exit(1);
  }
  close(fd);
  
  // Get final read count
  final_count = getreadcount();
  printf("Final read count: %d\n", final_count);
  
  // Verify the increase
  int increase = final_count - initial_count;
  printf("Read count increased by: %d bytes\n", increase);
  
  if(increase >= 100) {
    printf("SUCCESS: Read count increased by at least 100 bytes as expected\n");
  } else {
    printf("FAILURE: Read count increased by only %d bytes, expected at least 100\n", increase);
  }
  
  // Clean up
  unlink("test_file.txt");
  
  exit(0);
}
