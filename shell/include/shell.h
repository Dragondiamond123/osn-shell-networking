#ifndef SHELL_H
#define SHELL_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/wait.h>
#include <sys/types.h>
#include <pwd.h>
#include <fcntl.h>
#include <signal.h>
#include <dirent.h>
#include <sys/stat.h>
#include <errno.h>
#include <ctype.h>

#define MAX_INPUT_SIZE 1024
#define MAX_PATH_SIZE 1024
#define MAX_ARGS 64
#define MAX_JOBS 100
#define MAX_HISTORY 15
#define HISTORY_FILE ".shell_history"

extern char home_dir[MAX_PATH_SIZE];
extern char prev_dir[MAX_PATH_SIZE];
extern char current_dir[MAX_PATH_SIZE];
extern int job_count;

typedef struct {
    char *name;
    char **args;
    char **input_files;
    char **output_files;
    int *append_outputs;
    int input_file_count;
    int output_file_count;
    int arg_count;
} Command;

typedef struct {
    Command *commands;
    int cmd_count;
} CmdGroup;

typedef struct {
    CmdGroup *groups;
    int group_count;
    int background;
    char *raw_input;
} ShellCmd;

typedef struct {
    int job_id;
    pid_t pid;
    char *command;
    int status;
} Job;

extern Job jobs[MAX_JOBS];

void display_prompt(void);
void init_shell(void);
int parse_command(const char *input, ShellCmd *cmd);
void free_shell_cmd(ShellCmd *cmd);
int is_valid_syntax(const char *input);
int execute_builtin(Command *cmd);
int is_builtin(const char *command);
int hop_command(char **args);
int reveal_command(char **args);
int log_command(char **args);
int activities_command(char **args);
int ping_command(char **args);
int fg_command(char **args);
int bg_command(char **args);
int execute_command(ShellCmd *cmd);
int execute_single_command(Command *cmd);
int execute_pipeline(CmdGroup *group);
void setup_redirection(Command *cmd);
void load_history(void);
void save_history(void);
void add_to_history(const char *command);
void print_history(void);
void clear_history(void);
int execute_from_history(int index);
void setup_signal_handlers(void);
void sigint_handler(int sig);
void sigtstp_handler(int sig);
void add_job(pid_t pid, const char *command);
void remove_job(pid_t pid);
void update_job_status(void);
void print_jobs(void);
Job* find_job_by_id(int job_id);
Job* find_job_by_pid(pid_t pid);
char* trim_whitespace(char *str);
int count_tokens(const char *str, const char *delim);
char** split_string(const char *str, const char *delim);
void free_string_array(char **array);
void sigchld_handler(int sig);
void handle_signal_error(const char *operation, pid_t pid, int sig_num);
pid_t get_foreground_pid(void);

#endif