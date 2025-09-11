#include "shell.h"

static int is_valid_name(const char *name) {
    for (int i = 0; name[i]; i++) {
        char c = name[i];
        if (c == '|' || c == '&' || c == '>' || c == '<' || c == ';' || isspace(c)) {
            return 0;
        }
    }
    return strlen(name) > 0;
}

static int parse_atomic(const char *input, Command *cmd) {
    char *input_copy = strdup(input);
    char *trimmed = trim_whitespace(input_copy);
    
    cmd->name = NULL;
    cmd->args = malloc(MAX_ARGS * sizeof(char*));
    cmd->input_files = malloc(MAX_ARGS * sizeof(char*));
    cmd->output_files = malloc(MAX_ARGS * sizeof(char*));
    cmd->append_outputs = malloc(MAX_ARGS * sizeof(int));
    cmd->input_file_count = 0;
    cmd->output_file_count = 0;
    cmd->arg_count = 0;
    
    char *ptr = trimmed;
    int arg_index = 0;
    
    while (*ptr && arg_index < MAX_ARGS - 1) {
        while (*ptr && isspace(*ptr)) ptr++;
        if (!*ptr) break;
        
        if (*ptr == '<') {
            ptr++;
            while (*ptr && isspace(*ptr)) ptr++;
            if (!*ptr) goto error;
            
            char *filename = ptr;
            while (*ptr && !isspace(*ptr) && *ptr != '>' && *ptr != '<' && *ptr != '|' && *ptr != '&' && *ptr != ';') ptr++;
            if (ptr == filename) goto error;
            
            char saved = *ptr;
            *ptr = '\0';
            
            cmd->input_files[cmd->input_file_count] = strdup(filename);
            cmd->input_file_count++;
            
            *ptr = saved;
        }
        else if (*ptr == '>') {
            ptr++;
            int append = 0;
            if (*ptr == '>') {
                append = 1;
                ptr++;
            }
            while (*ptr && isspace(*ptr)) ptr++;
            if (!*ptr) goto error;
            
            char *filename = ptr;
            while (*ptr && !isspace(*ptr) && *ptr != '>' && *ptr != '<' && *ptr != '|' && *ptr != '&' && *ptr != ';') ptr++;
            if (ptr == filename) goto error;
            
            char saved = *ptr;
            *ptr = '\0';
            
            cmd->output_files[cmd->output_file_count] = strdup(filename);
            cmd->append_outputs[cmd->output_file_count] = append;
            cmd->output_file_count++;
            
            *ptr = saved;
        }
        else {
            char *arg_start = ptr;
            while (*ptr && !isspace(*ptr) && *ptr != '>' && *ptr != '<' && 
                   *ptr != '|' && *ptr != '&' && *ptr != ';') ptr++;
            
            if (ptr == arg_start) break;
            
            char saved = *ptr;
            *ptr = '\0';
            
            if (!is_valid_name(arg_start)) goto error;
            
            cmd->args[arg_index] = strdup(arg_start);
            if (arg_index == 0) {
                cmd->name = strdup(arg_start);
            }
            arg_index++;
            
            *ptr = saved;
        }
    }
    
    cmd->args[arg_index] = NULL;
    cmd->arg_count = arg_index;
    
    free(input_copy);
    return cmd->name != NULL;

error:
    free(cmd->name);
    for (int i = 0; i < cmd->input_file_count; i++) {
        free(cmd->input_files[i]);
    }
    for (int i = 0; i < cmd->output_file_count; i++) {
        free(cmd->output_files[i]);
    }
    free(cmd->input_files);
    free(cmd->output_files);
    free(cmd->append_outputs);
    for (int i = 0; i < arg_index; i++) {
        free(cmd->args[i]);
    }
    free(cmd->args);
    free(input_copy);
    return 0;
}

static int parse_cmd_group(const char *input, CmdGroup *group) {
    char *input_copy = strdup(input);
    char *trimmed = trim_whitespace(input_copy);
    
    int pipe_count = 0;
    for (char *p = trimmed; *p; p++) {
        if (*p == '|') pipe_count++;
    }
    
    int cmd_count = pipe_count + 1;
    group->commands = malloc(cmd_count * sizeof(Command));
    group->cmd_count = 0;
    
    char *cmd_start = trimmed;
    char *ptr = trimmed;
    
    while (group->cmd_count < cmd_count) {
        while (*ptr && *ptr != '|') ptr++;
        
        char saved = *ptr;
        *ptr = '\0';
        
        if (!parse_atomic(cmd_start, &group->commands[group->cmd_count])) {
            goto error;
        }
        
        group->cmd_count++;
        
        if (saved == '\0') break;
        
        *ptr = saved;
        ptr++;
        cmd_start = ptr;
    }
    
    free(input_copy);
    return 1;

error:
    for (int i = 0; i < group->cmd_count; i++) {
        free(group->commands[i].name);
        for (int j = 0; j < group->commands[i].input_file_count; j++) {
            free(group->commands[i].input_files[j]);
        }
        for (int j = 0; j < group->commands[i].output_file_count; j++) {
            free(group->commands[i].output_files[j]);
        }
        free(group->commands[i].input_files);
        free(group->commands[i].output_files);
        free(group->commands[i].append_outputs);
        free_string_array(group->commands[i].args);
    }
    free(group->commands);
    free(input_copy);
    return 0;
}
// LLM GENERATED CODE BELOW
int parse_command(const char *input, ShellCmd *cmd) {
    if (!is_valid_syntax(input)) {
        return 0;
    }
    
    char *input_copy = strdup(input);
    char *trimmed = trim_whitespace(input_copy);
    
    cmd->background = 0;
    cmd->raw_input = strdup(input);
    
    int len = strlen(trimmed);
    if (len > 0 && trimmed[len - 1] == '&') {
        cmd->background = 1;
        trimmed[len - 1] = '\0';
        trimmed = trim_whitespace(trimmed);
        len = strlen(trimmed);
    }
    
    int semicolon_count = 0;
    for (char *p = trimmed; *p; p++) {
        if (*p == ';') semicolon_count++;
    }
    
    int group_count = semicolon_count + 1;
    cmd->groups = malloc(group_count * sizeof(CmdGroup));
    cmd->group_count = 0;
    
    char *group_start = trimmed;
    char *ptr = trimmed;
    
    while (cmd->group_count < group_count) {
        while (*ptr && *ptr != ';') ptr++;
        
        char saved = *ptr;
        *ptr = '\0';
        
        char *group_trimmed = trim_whitespace(group_start);
        int group_len = strlen(group_trimmed);
        int group_background = 0;
        
        if (group_len > 0 && group_trimmed[group_len - 1] == '&') {
            group_background = 1;
            group_trimmed[group_len - 1] = '\0';
            group_trimmed = trim_whitespace(group_trimmed);
        }
        
        if (!parse_cmd_group(group_trimmed, &cmd->groups[cmd->group_count])) {
            goto error;
        }
        
        if (cmd->group_count == 0 && group_background) {
            cmd->background = 1;
        }
        
        cmd->group_count++;
        
        if (saved == '\0') break;
        
        *ptr = saved;
        ptr++;
        group_start = ptr;
    }
    
    free(input_copy);
    return 1;
// LLM GENERATED CODE ABOVE
error:
    for (int i = 0; i < cmd->group_count; i++) {
        for (int j = 0; j < cmd->groups[i].cmd_count; j++) {
            free(cmd->groups[i].commands[j].name);
            for (int k = 0; k < cmd->groups[i].commands[j].input_file_count; k++) {
                free(cmd->groups[i].commands[j].input_files[k]);
            }
            for (int k = 0; k < cmd->groups[i].commands[j].output_file_count; k++) {
                free(cmd->groups[i].commands[j].output_files[k]);
            }
            free(cmd->groups[i].commands[j].input_files);
            free(cmd->groups[i].commands[j].output_files);
            free(cmd->groups[i].commands[j].append_outputs);
            free_string_array(cmd->groups[i].commands[j].args);
        }
        free(cmd->groups[i].commands);
    }
    free(cmd->groups);
    free(cmd->raw_input);
    free(input_copy);
    return 0;
}

int is_valid_syntax(const char *input) {
    if (!input || strlen(input) == 0) return 0;
    
    char *input_copy = strdup(input);
    char *trimmed = trim_whitespace(input_copy);
    
    int len = strlen(trimmed);
    if (len == 0) {
        free(input_copy);
        return 0;
    }
    
    for (int i = 0; i < len - 1; i++) {
        char c = trimmed[i];
        char next = trimmed[i + 1];
        
        if (c == '|' && (next == '|' || next == ';' || next == '&')) {
            free(input_copy);
            return 0;
        }
        
        if (c == ';' && next == '|') {
            free(input_copy);
            return 0;
        }
    }
    
    if (trimmed[0] == '|' || trimmed[0] == ';' || trimmed[0] == '&') {
        free(input_copy);
        return 0;
    }
    
    if (len > 1 && trimmed[len - 1] == '|') {
        free(input_copy);
        return 0;
    }
    
    free(input_copy);
    return 1;
}

void free_shell_cmd(ShellCmd *cmd) {
    if (!cmd) return;
    
    for (int i = 0; i < cmd->group_count; i++) {
        for (int j = 0; j < cmd->groups[i].cmd_count; j++) {
            free(cmd->groups[i].commands[j].name);
            for (int k = 0; k < cmd->groups[i].commands[j].input_file_count; k++) {
                free(cmd->groups[i].commands[j].input_files[k]);
            }
            for (int k = 0; k < cmd->groups[i].commands[j].output_file_count; k++) {
                free(cmd->groups[i].commands[j].output_files[k]);
            }
            free(cmd->groups[i].commands[j].input_files);
            free(cmd->groups[i].commands[j].output_files);
            free(cmd->groups[i].commands[j].append_outputs);
            free_string_array(cmd->groups[i].commands[j].args);
        }
        free(cmd->groups[i].commands);
    }
    free(cmd->groups);
    free(cmd->raw_input);
}