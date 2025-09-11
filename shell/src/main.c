#include "shell.h"

char home_dir[MAX_PATH_SIZE];
char prev_dir[MAX_PATH_SIZE];
char current_dir[MAX_PATH_SIZE];
int job_count = 0;
Job jobs[MAX_JOBS];

int main() {
    char input[MAX_INPUT_SIZE];
    ShellCmd cmd;
    
    init_shell();
    setup_signal_handlers();
    load_history();
    
    while (1) {
        update_job_status();
        display_prompt();
        
        if (!fgets(input, sizeof(input), stdin)) {
            printf("logout\n");
            break;
        }
        
        input[strcspn(input, "\n")] = 0;
        
        if (strlen(trim_whitespace(input)) == 0) {
            continue;
        }
        
        if (parse_command(input, &cmd)) {
            int is_log_cmd = 0;
            for (int i = 0; i < cmd.group_count && !is_log_cmd; i++) {
                for (int j = 0; j < cmd.groups[i].cmd_count; j++) {
                    if (strcmp(cmd.groups[i].commands[j].name, "log") == 0) {
                        is_log_cmd = 1;
                        break;
                    }
                }
            }
            
            if (!is_log_cmd) {
                add_to_history(input);
            }
            
            execute_command(&cmd);
            free_shell_cmd(&cmd);
        } else {
            printf("Invalid Syntax!\n");
        }
    }
    
    save_history();
    
    for (int i = 0; i < job_count; i++) {
        if (jobs[i].status == 0) {
            kill(jobs[i].pid, SIGKILL);
        }
    }
    
    return 0;
}