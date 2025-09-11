#include "shell.h"

extern pid_t get_foreground_pid(void);

void sigint_handler(int sig) {
    (void)sig;
    pid_t fg_pid = get_foreground_pid();
    if (fg_pid > 0) {
        if (killpg(fg_pid, SIGINT) == -1) {
            kill(fg_pid, SIGINT);
        }
    }
    printf("\n");
    fflush(stdout);
}

void sigtstp_handler(int sig) {
    (void)sig;
    pid_t fg_pid = get_foreground_pid();
    if (fg_pid > 0) {
        if (killpg(fg_pid, SIGTSTP) == -1) {
            kill(fg_pid, SIGTSTP);
        }
        Job *job = find_job_by_pid(fg_pid);
        if (!job) {
            add_job(fg_pid, "suspended process");
            job = find_job_by_pid(fg_pid);
        }
        if (job) {
            job->status = 1;
            printf("\n[%d] Stopped %s\n", job->job_id, job->command);
        } else {
            printf("\nProcess %d stopped\n", fg_pid);
        }
    }
    fflush(stdout);
}

void sigchld_handler(int sig) {
    (void)sig;
    int status;
    pid_t pid;
    int saved_errno = errno;
    
    while ((pid = waitpid(-1, &status, WNOHANG)) > 0) {
        Job *job = find_job_by_pid(pid);
        if (job) {
            if (job->status == 0) {
                if (WIFEXITED(status)) {
                    printf("\n%s with pid %d exited normally\n", job->command, job->pid);
                    fflush(stdout);
                } else if (WIFSIGNALED(status)) {
                    int sig_num = WTERMSIG(status);
                    printf("\n%s with pid %d terminated by signal %d\n", job->command, job->pid, sig_num);
                    fflush(stdout);
                } else if (WIFSTOPPED(status)) {
                    job->status = 1;
                    printf("Job [%d] stopped\n", job->job_id);
                    fflush(stdout);
                    errno = saved_errno;
                    continue;
                }
                remove_job(pid);
            }
        } else {
            if (WIFEXITED(status) || WIFSIGNALED(status)) {
            }
        }
    }
    errno = saved_errno;
}

void setup_signal_handlers(void) {
    struct sigaction sa_int, sa_tstp, sa_chld;
    
    sa_int.sa_handler = sigint_handler;
    sigemptyset(&sa_int.sa_mask);
    sa_int.sa_flags = SA_RESTART;
    if (sigaction(SIGINT, &sa_int, NULL) == -1) {
        perror("sigaction SIGINT");
    }
    
    sa_tstp.sa_handler = sigtstp_handler;
    sigemptyset(&sa_tstp.sa_mask);
    sa_tstp.sa_flags = SA_RESTART;
    if (sigaction(SIGTSTP, &sa_tstp, NULL) == -1) {
        perror("sigaction SIGTSTP");
    }
    
    sa_chld.sa_handler = sigchld_handler;
    sigemptyset(&sa_chld.sa_mask);
    sigaddset(&sa_chld.sa_mask, SIGINT);
    sigaddset(&sa_chld.sa_mask, SIGTSTP);
    sa_chld.sa_flags = SA_RESTART | SA_NOCLDSTOP;
    if (sigaction(SIGCHLD, &sa_chld, NULL) == -1) {
        perror("sigaction SIGCHLD");
    }
    
    signal(SIGPIPE, SIG_IGN);
}

void handle_signal_error(const char *operation, pid_t pid, int sig_num) {
    if (errno == ESRCH) {
        Job *job = find_job_by_pid(pid);
        if (job) {
            printf("Process %d no longer exists, removing from job list\n", pid);
            remove_job(pid);
        }
    } else {
        fprintf(stderr, "Error in %s for PID %d with signal %d: %s\n", 
                operation, pid, sig_num, strerror(errno));
    }
}