#include "shell.h"

static pid_t foreground_pid = -1;

void setup_redirection(Command *cmd) {
    
    if (cmd->input_file_count > 0) {
        int valid_fd = -1;
        for (int i = 0; i < cmd->input_file_count; i++) {
            int fd = open(cmd->input_files[i], O_RDONLY);
            if (fd < 0) {
                perror("No such file or directory");
                exit(1);
            }
            if (valid_fd != -1) {
                close(valid_fd); 
            }
            valid_fd = fd;
        }
        if (valid_fd != -1) {
            dup2(valid_fd, STDIN_FILENO);
            close(valid_fd);
        }
    }
    
    
    for (int i = 0; i < cmd->output_file_count; i++) {
        int flags = O_WRONLY | O_CREAT;
        if (cmd->append_outputs[i]) {
            flags |= O_APPEND;
        } else {
            flags |= O_TRUNC;
        }
        
        int fd = open(cmd->output_files[i], flags, 0644);
        if (fd < 0) {
            perror("Unable to create file for writing");
            exit(1);
        }
        
        
        if (i == cmd->output_file_count - 1) {
            dup2(fd, STDOUT_FILENO);
        }
        close(fd);
    }
}

int execute_single_command(Command *cmd) {
    if (is_builtin(cmd->name)) {
        
        int saved_stdin = -1, saved_stdout = -1;
        
        
        if (cmd->output_file_count > 0) {
            saved_stdout = dup(STDOUT_FILENO);
            
            
            for (int i = 0; i < cmd->output_file_count; i++) {
                int flags = O_WRONLY | O_CREAT;
                if (cmd->append_outputs[i]) {
                    flags |= O_APPEND;
                } else {
                    flags |= O_TRUNC;
                }
                
                int fd = open(cmd->output_files[i], flags, 0644);
                if (fd < 0) {
                    printf("Unable to create file for writing\n");
                    if (saved_stdin != -1) {
                        dup2(saved_stdin, STDIN_FILENO);
                        close(saved_stdin);
                    }
                    return 1;
                }
                
                
                if (i == cmd->output_file_count - 1) {
                    dup2(fd, STDOUT_FILENO);
                }
                close(fd);
            }
        }
        
        if (cmd->input_file_count > 0) {
            saved_stdin = dup(STDIN_FILENO);
            int valid_fd = -1;
            for (int i = 0; i < cmd->input_file_count; i++) {
                int fd = open(cmd->input_files[i], O_RDONLY);
                if (fd < 0) {
                    printf("No such file or directory\n");
                    if (saved_stdout != -1) {
                        dup2(saved_stdout, STDOUT_FILENO);
                        close(saved_stdout);
                    }
                    return 1;
                }
                if (valid_fd != -1) {
                    close(valid_fd); 
                }
                valid_fd = fd;
            }
            if (valid_fd != -1) {
                dup2(valid_fd, STDIN_FILENO);
                close(valid_fd);
            }
        }
        
        int result = execute_builtin(cmd);
        
        
        if (saved_stdin != -1) {
            dup2(saved_stdin, STDIN_FILENO);
            close(saved_stdin);
        }
        if (saved_stdout != -1) {
            dup2(saved_stdout, STDOUT_FILENO);
            close(saved_stdout);
        }
        
        return result;
    }
    
    
    pid_t pid = fork();
    if (pid == 0) {
        
        setup_redirection(cmd);
        
        if (execvp(cmd->name, cmd->args) == -1) {
            printf("Command not found!\n");
            exit(1);
        }
    } else if (pid > 0) {
        
        foreground_pid = pid;
        int status;
        waitpid(pid, &status, WUNTRACED);
        foreground_pid = -1;
        
        if (WIFSTOPPED(status)) {
            
            add_job(pid, cmd->name);
            Job *job = find_job_by_pid(pid);
            if (job) {
                job->status = 1; 
                printf("[%d] Stopped %s\n", job->job_id, job->command);
            }
        }
        
        return WEXITSTATUS(status);
    } else {
        perror("fork");
        return 1;
    }
    
    return 1;
}

int execute_pipeline(CmdGroup *group) {
    if (group->cmd_count == 1) {
        return execute_single_command(&group->commands[0]);
    }
    
    int pipes[group->cmd_count - 1][2];
    pid_t pids[group->cmd_count];
    
    
    for (int i = 0; i < group->cmd_count - 1; i++) {
        if (pipe(pipes[i]) == -1) {
            perror("pipe");
            return 1;
        }
    }
    
    
    for (int i = 0; i < group->cmd_count; i++) {
        pids[i] = fork();
        
        if (pids[i] == 0) {
            
            
            
            if (i > 0) {
                
                dup2(pipes[i-1][0], STDIN_FILENO);
            }
            
            if (i < group->cmd_count - 1) {
                
                dup2(pipes[i][1], STDOUT_FILENO);
            }
            
            
            for (int j = 0; j < group->cmd_count - 1; j++) {
                close(pipes[j][0]);
                close(pipes[j][1]);
            }
            
            
            if (i == 0 && group->commands[i].input_file_count > 0) {
                int valid_fd = -1;
                for (int j = 0; j < group->commands[i].input_file_count; j++) {
                    int fd = open(group->commands[i].input_files[j], O_RDONLY);
                    if (fd < 0) {
                        perror("No such file or directory");
                        exit(1);
                    }
                    if (valid_fd != -1) {
                        close(valid_fd); 
                    }
                    valid_fd = fd;
                }
                if (valid_fd != -1) {
                    dup2(valid_fd, STDIN_FILENO);
                    close(valid_fd);
                }
            }
            
            if (i == group->cmd_count - 1 && group->commands[i].output_file_count > 0) {
                
                for (int j = 0; j < group->commands[i].output_file_count; j++) {
                    int flags = O_WRONLY | O_CREAT;
                    if (group->commands[i].append_outputs[j]) {
                        flags |= O_APPEND;
                    } else {
                        flags |= O_TRUNC;
                    }
                    
                    int fd = open(group->commands[i].output_files[j], flags, 0644);
                    if (fd < 0) {
                        perror("Unable to create file for writing");
                        exit(1);
                    }
                    
                    
                    if (j == group->commands[i].output_file_count - 1) {
                        dup2(fd, STDOUT_FILENO);
                    }
                    close(fd);
                }
            }
            
            
            if (is_builtin(group->commands[i].name)) {
                exit(execute_builtin(&group->commands[i]));
            } else {
                if (execvp(group->commands[i].name, group->commands[i].args) == -1) {
                    printf("Command not found!\n");
                    exit(1);
                }
            }
        } else if (pids[i] < 0) {
            perror("fork");
            return 1;
        }
    }
    
    
    for (int i = 0; i < group->cmd_count - 1; i++) {
        close(pipes[i][0]);
        close(pipes[i][1]);
    }
    
    
    int final_status = 0;
    for (int i = 0; i < group->cmd_count; i++) {
        int status;
        waitpid(pids[i], &status, 0);
        if (i == group->cmd_count - 1) {
            final_status = WEXITSTATUS(status);
        }
    }
    
    return final_status;
}
// LLM GENERATED CODE BELOW
int execute_command(ShellCmd *cmd) {
    if (cmd->group_count == 0) {
        return 0;
    }
    
    if (cmd->background) {
        
        
        if (cmd->group_count > 1) {
            
            pid_t pid = fork();
            if (pid == 0) {
                
                
                
                int null_fd = open("/dev/null", O_RDONLY);
                if (null_fd != -1) {
                    dup2(null_fd, STDIN_FILENO);
                    close(null_fd);
                }
                
                
                setpgid(0, 0);
                
                
                int result = execute_pipeline(&cmd->groups[0]);
                exit(result);
                
            } else if (pid > 0) {
                
                setpgid(pid, pid); 
                
                add_job(pid, cmd->groups[0].commands[0].name);
                Job *job = find_job_by_pid(pid);
                if (job) {
                    printf("[%d] %d\n", job->job_id, pid);
                }
                
                
                int result = 0;
                for (int i = 1; i < cmd->group_count; i++) {
                    result = execute_pipeline(&cmd->groups[i]);
                }
                return result;
                
            } else {
                perror("fork");
                return 1;
            }
        } else {
            
            pid_t pid = fork();
            if (pid == 0) {
                
                
                
                int null_fd = open("/dev/null", O_RDONLY);
                if (null_fd != -1) {
                    dup2(null_fd, STDIN_FILENO);
                    close(null_fd);
                }
                
                
                setpgid(0, 0);
                
                
                int result = execute_pipeline(&cmd->groups[0]);
                exit(result);
                
            } else if (pid > 0) {
                
                setpgid(pid, pid); 
                
                add_job(pid, cmd->raw_input);
                Job *job = find_job_by_pid(pid);
                if (job) {
                    printf("[%d] %d\n", job->job_id, pid);
                }
                return 0;
                
            } else {
                perror("fork");
                return 1;
            }
        }
    } else {
        
        int result = 0;
        for (int i = 0; i < cmd->group_count; i++) {
            result = execute_pipeline(&cmd->groups[i]);
        }
        return result;
    }
}
// LLM GENERATED CODE ABOVE


pid_t get_foreground_pid(void) {
    return foreground_pid;
}