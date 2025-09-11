#include "shell.h"

int is_builtin(const char *command) {
    const char *builtins[] = {"hop", "reveal", "log", "activities", "ping", "fg", "bg", "echo", NULL};
    
    for (int i = 0; builtins[i]; i++) {
        if (strcmp(command, builtins[i]) == 0) {
            return 1;
        }
    }
    return 0;
}

int execute_builtin(Command *cmd) {
    if (strcmp(cmd->name, "hop") == 0) {
        return hop_command(cmd->args);
    } else if (strcmp(cmd->name, "reveal") == 0) {
        return reveal_command(cmd->args);
    } else if (strcmp(cmd->name, "log") == 0) {
        return log_command(cmd->args);
    } else if (strcmp(cmd->name, "activities") == 0) {
        return activities_command(cmd->args);
    } else if (strcmp(cmd->name, "ping") == 0) {
        return ping_command(cmd->args);
    } else if (strcmp(cmd->name, "fg") == 0) {
        return fg_command(cmd->args);
    } else if (strcmp(cmd->name, "bg") == 0) {
        return bg_command(cmd->args);
    } else if (strcmp(cmd->name, "echo") == 0) {
        for (int i = 1; cmd->args[i]; i++) {
            char *arg = cmd->args[i];
            
            
            int len = strlen(arg);
            if (len >= 2 && 
                ((arg[0] == '\'' && arg[len-1] == '\'') ||
                 (arg[0] == '"' && arg[len-1] == '"'))) {
                
                printf("%.*s", len-2, arg+1);
            } else {
                printf("%s", arg);
            }
            
            if (cmd->args[i + 1]) printf(" ");
        }
        printf("\n");
        return 0;
    }
    return 1;
}

int hop_command(char **args) {
    char target_dir[MAX_PATH_SIZE];
    char new_prev_dir[MAX_PATH_SIZE];
    
    
    if (getcwd(new_prev_dir, sizeof(new_prev_dir)) == NULL) {
        perror("getcwd");
        return 1;
    }
    
    
    if (!args[1]) {
        strcpy(target_dir, home_dir);
    } else {
        
        for (int i = 1; args[i]; i++) {
            if (strcmp(args[i], "~") == 0) {
                strcpy(target_dir, home_dir);
            } else if (strcmp(args[i], ".") == 0) {
                continue; 
            } else if (strcmp(args[i], "..") == 0) {
                if (getcwd(target_dir, sizeof(target_dir)) == NULL) {
                    perror("getcwd");
                    return 1;
                }
                char *last_slash = strrchr(target_dir, '/');
                if (last_slash && last_slash != target_dir) {
                    *last_slash = '\0';
                } else if (last_slash == target_dir) {
                    strcpy(target_dir, "/");
                }
            } else if (strcmp(args[i], "-") == 0) {
                if (strlen(prev_dir) == 0) {
                    continue; 
                }
                strcpy(target_dir, prev_dir);
            } else {
                
                if (args[i][0] == '/') {
                    strcpy(target_dir, args[i]);
                } else {
                    if (getcwd(target_dir, sizeof(target_dir)) == NULL) {
                        perror("getcwd");
                        return 1;
                    }
                    strcat(target_dir, "/");
                    strcat(target_dir, args[i]);
                }
            }
            
            
            if (chdir(target_dir) != 0) {
                printf("No such directory!\n");
                return 1;
            }
            
            
            if (getcwd(target_dir, sizeof(target_dir)) == NULL) {
                perror("getcwd");
                return 1;
            }
        }
    }
    
    
    if (chdir(target_dir) != 0) {
        printf("No such directory!\n");
        return 1;
    }
    
    
    strcpy(prev_dir, new_prev_dir);
    
    return 0;
}

static int compare_strings(const void *a, const void *b) {
    return strcmp(*(const char**)a, *(const char**)b);
}

static void list_directory(const char *dir_path, int show_all) {
    DIR *dir = opendir(dir_path);
    if (!dir) {
        printf("No such directory!\n");
        return;
    }
    
    
    char **entries = malloc(1000 * sizeof(char*));
    int entry_count = 0;
    struct dirent *entry;
    
    while ((entry = readdir(dir)) != NULL && entry_count < 999) {
        
        if (!show_all && entry->d_name[0] == '.') {
            continue;
        }
        
        entries[entry_count] = strdup(entry->d_name);
        entry_count++;
    }
    
    closedir(dir);
    
    
    qsort(entries, entry_count, sizeof(char*), compare_strings);
    
    
    for (int i = 0; i < entry_count; i++) {
        printf("%s\n", entries[i]);
        free(entries[i]);
    }
    
    free(entries);
}

int reveal_command(char **args) {
    int show_all = 0;
    char target_dir[MAX_PATH_SIZE];
    char *path_arg = NULL;
    
    
    for (int i = 1; args[i]; i++) {
        if (strcmp(args[i], "-") == 0) {
            
            if (path_arg != NULL) {
                printf("reveal: Invalid Syntax!\n");
                return 1;
            }
            path_arg = args[i];
        } else if (args[i][0] == '-') {
            
            for (int j = 1; args[i][j]; j++) {
                if (args[i][j] == 'a') {
                    show_all = 1;
                }
                
            }
        } else {
            if (path_arg != NULL) {
                printf("reveal: Invalid Syntax!\n");
                return 1;
            }
            path_arg = args[i];
        }
    }
    
    
    if (path_arg == NULL) {
        
        if (getcwd(target_dir, sizeof(target_dir)) == NULL) {
            perror("getcwd");
            return 1;
        }
        list_directory(target_dir, show_all);
        
    } else if (strcmp(path_arg, "~") == 0) {
        strcpy(target_dir, home_dir);
        list_directory(target_dir, show_all);
        
    } else if (strcmp(path_arg, ".") == 0) {
        if (getcwd(target_dir, sizeof(target_dir)) == NULL) {
            perror("getcwd");
            return 1;
        }
        list_directory(target_dir, show_all);
        
    } else if (strcmp(path_arg, "..") == 0) {
        if (getcwd(target_dir, sizeof(target_dir)) == NULL) {
            perror("getcwd");
            return 1;
        }
        char *last_slash = strrchr(target_dir, '/');
        if (last_slash && last_slash != target_dir) {
            *last_slash = '\0';
        } else if (last_slash == target_dir) {
            strcpy(target_dir, "/");
        }
        list_directory(target_dir, show_all);
        
    } else if (strcmp(path_arg, "-") == 0) {
        
        if (prev_dir[0] == '\0') {
            printf("No such directory!\n");
            return 1;
        }
        
        
        list_directory(prev_dir, show_all);
        
    } else {
        
        if (path_arg[0] == '/') {
            strcpy(target_dir, path_arg);
        } else {
            if (getcwd(target_dir, sizeof(target_dir)) == NULL) {
                perror("getcwd");
                return 1;
            }
            strcat(target_dir, "/");
            strcat(target_dir, path_arg);
        }
        list_directory(target_dir, show_all);
    }
    
    return 0;
}

int log_command(char **args) {
    if (!args[1]) {
        
        print_history();
        return 0;
    } else if (strcmp(args[1], "purge") == 0) {
        
        clear_history();
        return 0;
    } else if (strcmp(args[1], "execute") == 0 && args[2]) {
        
        int index = atoi(args[2]);
        return execute_from_history(index);
    }
    
    printf("log: Invalid usage\n");
    return 1;
}

int activities_command(char **args) {
    (void)args; 
    print_jobs();
    return 0;
}

int ping_command(char **args) {
    if (!args[1]) {
        printf("ping: missing pid argument\n");
        return 1;
    }
    
    pid_t pid = atoi(args[1]);
    if (kill(pid, 0) == 0) {
        printf("Process %d is alive\n", pid);
    } else {
        printf("Process %d does not exist\n", pid);
    }
    return 0;
}

int fg_command(char **args) {
    if (!args[1]) {
        printf("fg: missing job argument\n");
        return 1;
    }
    
    int job_id = atoi(args[1]);
    Job *job = find_job_by_id(job_id);
    
    if (!job || job->status == 2) {
        printf("No such job\n");
        return 1;
    }
    
    
    if (job->status == 1) { 
        kill(job->pid, SIGCONT);
    }
    
    job->status = 0; 
    
    
    int status;
    waitpid(job->pid, &status, WUNTRACED);
    
    if (WIFSTOPPED(status)) {
        job->status = 1; 
        printf("[%d] Stopped %s\n", job->job_id, job->command);
    } else {
        
        remove_job(job->pid);
    }
    
    return 0;
}

int bg_command(char **args) {
    if (!args[1]) {
        printf("bg: missing job argument\n");
        return 1;
    }
    
    int job_id = atoi(args[1]);
    Job *job = find_job_by_id(job_id);
    
    if (!job || job->status == 2) {
        printf("No such job\n");
        return 1;
    }
    
    if (job->status == 0) {
        printf("Job already running\n");
        return 0;
    }
    
    
    kill(job->pid, SIGCONT);
    job->status = 0; 
    
    printf("%s &\n", job->command);
    return 0;
}