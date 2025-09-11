#include "shell.h"

void init_shell(void) {
    if (getcwd(home_dir, sizeof(home_dir)) == NULL) {
        perror("getcwd");
        exit(1);
    }

    prev_dir[0] = '\0';
    strcpy(current_dir, home_dir);

    for (int i = 0; i < MAX_JOBS; i++) {
        jobs[i].job_id = -1;
        jobs[i].pid = -1;
        jobs[i].command = NULL;
        jobs[i].status = 2;
    }
}

void display_prompt(void) {
    if (getcwd(current_dir, sizeof(current_dir)) == NULL) {
        perror("getcwd");
        return;
    }
    
    struct passwd *pw = getpwuid(getuid());
    char *username = pw ? pw->pw_name : "user";
    
    char hostname[256];
    if (gethostname(hostname, sizeof(hostname)) != 0) {
        strcpy(hostname, "localhost");
    }
    
    char display_path[MAX_PATH_SIZE];
    int home_len = strlen(home_dir);
    
    if (strncmp(current_dir, home_dir, home_len) == 0 && 
        (current_dir[home_len] == '/' || current_dir[home_len] == '\0')) {
        if (current_dir[home_len] == '\0') {
            strcpy(display_path, "~");
        } else {
            snprintf(display_path, sizeof(display_path), "~%s", current_dir + home_len);
        }
    } else {
        strcpy(display_path, current_dir);
    }
    
    printf("<%s@%s:%s> ", username, hostname, display_path);
    fflush(stdout);
}

char* trim_whitespace(char *str) {
    char *end;
    
    while (isspace((unsigned char)*str)) str++;
    
    if (*str == 0) return str;
    
    end = str + strlen(str) - 1;
    while (end > str && isspace((unsigned char)*end)) end--;
    
    end[1] = '\0';
    return str;
}

int count_tokens(const char *str, const char *delim) {
    char *str_copy = strdup(str);
    char *token = strtok(str_copy, delim);
    int count = 0;
    
    while (token) {
        count++;
        token = strtok(NULL, delim);
    }
    
    free(str_copy);
    return count;
}

char** split_string(const char *str, const char *delim) {
    char *str_copy = strdup(str);
    int count = count_tokens(str, delim);
    char **tokens = malloc((count + 1) * sizeof(char*));
    
    char *token = strtok(str_copy, delim);
    int i = 0;
    
    while (token && i < count) {
        tokens[i] = strdup(token);
        token = strtok(NULL, delim);
        i++;
    }
    
    tokens[i] = NULL;
    free(str_copy);
    return tokens;
}

void free_string_array(char **array) {
    if (!array) return;
    
    for (int i = 0; array[i]; i++) {
        free(array[i]);
    }
    free(array);
}