#include "shell.h"

static char history[MAX_HISTORY][MAX_INPUT_SIZE];
static int history_count = 0;
static int history_start = 0;

void load_history(void) {
    char history_path[MAX_PATH_SIZE];
    int ret = snprintf(history_path, sizeof(history_path), "%s/%s", home_dir, HISTORY_FILE);
    if (ret >= (int)sizeof(history_path)) {
        return; 
    }
    
    FILE *file = fopen(history_path, "r");
    if (!file) {
        return; 
    }
    
    char line[MAX_INPUT_SIZE];
    while (fgets(line, sizeof(line), file) && history_count < MAX_HISTORY) {
        
        line[strcspn(line, "\n")] = 0;
        
        if (strlen(line) > 0) {
            strcpy(history[(history_start + history_count) % MAX_HISTORY], line);
            history_count++;
        }
    }
    
    fclose(file);
}

void save_history(void) {
    char history_path[MAX_PATH_SIZE];
    int ret = snprintf(history_path, sizeof(history_path), "%s/%s", home_dir, HISTORY_FILE);
    if (ret >= (int)sizeof(history_path)) {
        return; 
    }
    
    FILE *file = fopen(history_path, "w");
    if (!file) {
        perror("Failed to save history");
        return;
    }
    
    int count = (history_count < MAX_HISTORY) ? history_count : MAX_HISTORY;
    for (int i = 0; i < count; i++) {
        int index = (history_start + i) % MAX_HISTORY;
        fprintf(file, "%s\n", history[index]);
    }
    
    fclose(file);
}
// LLM GENERATED CODE BELOW
void add_to_history(const char *command) {
    
    if (history_count > 0) {
        int last_index = (history_start + history_count - 1) % MAX_HISTORY;
        if (strcmp(history[last_index], command) == 0) {
            return; 
        }
    }
    
    if (history_count < MAX_HISTORY) {
        
        strcpy(history[(history_start + history_count) % MAX_HISTORY], command);
        history_count++;
    } else {
        
        strcpy(history[history_start], command);
        history_start = (history_start + 1) % MAX_HISTORY;
    }
}
// LLM GENERATED CODE ABOVE
void print_history(void) {
    int count = (history_count < MAX_HISTORY) ? history_count : MAX_HISTORY;
    for (int i = 0; i < count; i++) {
        int index = (history_start + i) % MAX_HISTORY;
        printf("%s\n", history[index]);
    }
}

void clear_history(void) {
    history_count = 0;
    history_start = 0;
}

int execute_from_history(int index) {
    if (index <= 0) {
        return 1;
    }
    
    int count = (history_count < MAX_HISTORY) ? history_count : MAX_HISTORY;
    
    
    if (index > count) {
        return 1;
    }
    
    
    int actual_index = (history_start + count - index) % MAX_HISTORY;
    
    printf("%s\n", history[actual_index]);
    
    
    ShellCmd cmd;
    if (parse_command(history[actual_index], &cmd)) {
        int result = execute_command(&cmd);
        free_shell_cmd(&cmd);
        return result;
    }
    
    return 1;
}