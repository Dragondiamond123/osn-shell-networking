#include "shell.h"

static int next_job_id = 1;

void add_job(pid_t pid, const char *command) {
    int slot = -1;
    for (int i = 0; i < MAX_JOBS; i++) {
        if (jobs[i].job_id == -1 || jobs[i].status == 2) {
            slot = i;
            break;
        }
    }
    
    if (slot == -1) {
        return;
    }
    
    if (jobs[slot].command) {
        free(jobs[slot].command);
    }
    
    jobs[slot].job_id = next_job_id++;
    jobs[slot].pid = pid;
    jobs[slot].command = strdup(command);
    jobs[slot].status = 0;
    
    if (slot >= job_count) {
        job_count = slot + 1;
    }
}

void remove_job(pid_t pid) {
    for (int i = 0; i < job_count; i++) {
        if (jobs[i].pid == pid) {
            jobs[i].job_id = -1;
            jobs[i].pid = -1;
            if (jobs[i].command) {
                free(jobs[i].command);
                jobs[i].command = NULL;
            }
            jobs[i].status = 2;
            break;
        }
    }
}
// LLM GENERATED CODE BELOW
void update_job_status(void) {
    for (int i = 0; i < job_count; i++) {
        if (jobs[i].job_id == -1 || jobs[i].status == 2) {
            continue;
        }
        
        int status;
        pid_t result = waitpid(jobs[i].pid, &status, WNOHANG | WUNTRACED);
        
        if (result == jobs[i].pid) {
            if (WIFEXITED(status)) {
                printf("%s with pid %d exited normally\n", jobs[i].command, jobs[i].pid);
                fflush(stdout);
                remove_job(jobs[i].pid);
            } else if (WIFSIGNALED(status)) {
                printf("%s with pid %d exited abnormally\n", jobs[i].command, jobs[i].pid);
                fflush(stdout);
                remove_job(jobs[i].pid);
            } else if (WIFSTOPPED(status)) {
                jobs[i].status = 1;
            }
        } else if (result == -1 && errno == ECHILD) {
            remove_job(jobs[i].pid);
        }
    }
}
// LLM GENERATED CODE ABOVE

static int compare_jobs(const void *a, const void *b) {
    const Job *job_a = (const Job *)a;
    const Job *job_b = (const Job *)b;
    
    if (job_a->job_id == -1 && job_b->job_id == -1) return 0;
    if (job_a->job_id == -1) return 1;
    if (job_b->job_id == -1) return -1;
    
    return strcmp(job_a->command, job_b->command);
}

void print_jobs(void) {
    Job temp_jobs[MAX_JOBS];
    int valid_count = 0;
    
    for (int i = 0; i < job_count; i++) {
        if (jobs[i].job_id != -1 && jobs[i].status != 2) {
            temp_jobs[valid_count] = jobs[i];
            valid_count++;
        }
    }
    
    qsort(temp_jobs, valid_count, sizeof(Job), compare_jobs);
    
    for (int i = 0; i < valid_count; i++) {
        const char *state = (temp_jobs[i].status == 0) ? "Running" : "Stopped";
        printf("[%d] : %s - %s\n", temp_jobs[i].pid, temp_jobs[i].command, state);
    }
}

Job* find_job_by_id(int job_id) {
    for (int i = 0; i < job_count; i++) {
        if (jobs[i].job_id == job_id) {
            return &jobs[i];
        }
    }
    return NULL;
}

Job* find_job_by_pid(pid_t pid) {
    for (int i = 0; i < job_count; i++) {
        if (jobs[i].pid == pid) {
            return &jobs[i];
        }
    }
    return NULL;
}