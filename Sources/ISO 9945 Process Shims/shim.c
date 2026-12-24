#if defined(__linux__)
#define _GNU_SOURCE
#endif

#include "shim.h"

#if defined(__APPLE__) || defined(__linux__)

#include <errno.h>
#include <fcntl.h>
#include <grp.h>
#include <pthread.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>
#if defined(__linux__)
#include <sys/syscall.h>
#endif

#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE

int swift_spawn_record(void *handle, int kind, int source, int target, int flags, mode_t mode, const char *path) {
    (void)handle;
    (void)kind;
    (void)source;
    (void)target;
    (void)flags;
    (void)mode;
    (void)path;
    return ENOSYS;
}

void swift_spawn_forget(void *handle) {
    (void)handle;
}

int swift_spawn_forked(
    pid_t *pid,
    const char *path,
    const void *handle,
    int isolated,
    int session,
    int grouped,
    pid_t leader,
    const uid_t *user,
    const gid_t *group,
    int supplementary_count,
    const gid_t *supplementary,
    const char *const *argv,
    const char *const *envp,
    int *step
) {
    (void)pid;
    (void)path;
    (void)handle;
    (void)isolated;
    (void)session;
    (void)grouped;
    (void)leader;
    (void)user;
    (void)group;
    (void)supplementary_count;
    (void)supplementary;
    (void)argv;
    (void)envp;
    *step = SWIFT_SPAWN_STEP_FORK;
    return ENOSYS;
}

#else

int swift_spawn_record(void *handle, int kind, int source, int target, int flags, mode_t mode, const char *path) {
    struct swift_spawn_actions *actions = handle;
    char *copy = NULL;
    if (path != NULL) {
        copy = strdup(path);
        if (copy == NULL) {
            return ENOMEM;
        }
    }
    struct swift_spawn_operation *grown =
        realloc(actions->operations, (actions->count + 1) * sizeof(struct swift_spawn_operation));
    if (grown == NULL) {
        free(copy);
        return ENOMEM;
    }
    grown[actions->count] = (struct swift_spawn_operation){kind, source, target, flags, mode, copy};
    actions->operations = grown;
    actions->count += 1;
    return 0;
}

void swift_spawn_forget(void *handle) {
    struct swift_spawn_actions *actions = handle;
    for (size_t index = 0; index < actions->count; index++) {
        free(actions->operations[index].path);
    }
    free(actions->operations);
}

// Everything below up to the parent's half runs in the child of a fork of a process that may have
// many threads: only async-signal-safe calls, and nothing that allocates or locks.

struct swift_spawn_request {
    int isolated;
    int session;
    int grouped;
    pid_t leader;
    const uid_t *user;
    const gid_t *group;
    int supplementary_count;
    const gid_t *supplementary;
};

struct swift_spawn_report {
    int step;
    int error;
};

static void swift_spawn_fail(int channel, int step) {
    struct swift_spawn_report report = {step, errno};
    ssize_t written;
    do {
        written = write(channel, &report, sizeof(report));
    } while (written < 0 && errno == EINTR);
    _exit(127);
}

// Marks every descriptor from 3 on to close at the exec; the report channel stays open until then.
static void swift_spawn_isolate(int limit) {
#if defined(__linux__) && defined(SYS_close_range)
    if (syscall(SYS_close_range, 3U, ~0U, 4U /* CLOSE_RANGE_CLOEXEC */) == 0) {
        return;
    }
#endif
    for (int descriptor = 3; descriptor < limit; descriptor++) {
        int flags = fcntl(descriptor, F_GETFD);
        if (flags != -1) {
            fcntl(descriptor, F_SETFD, flags | FD_CLOEXEC);
        }
    }
}

static void swift_spawn_child(
    int channel,
    int limit,
    const char *path,
    const struct swift_spawn_actions *actions,
    const struct swift_spawn_request *launch,
    const sigset_t *inherited,
    const char *const *argv,
    const char *const *envp
) {
    for (int number = 1; number < NSIG; number++) {
        struct sigaction current;
        if (number == SIGKILL || number == SIGSTOP || sigaction(number, NULL, &current) != 0) {
            continue;
        }
        int caught = current.sa_handler != SIG_DFL && current.sa_handler != SIG_IGN;
        if (launch->isolated || caught) {
            struct sigaction fallback;
            memset(&fallback, 0, sizeof(fallback));
            fallback.sa_handler = SIG_DFL;
            sigemptyset(&fallback.sa_mask);
            // The C library keeps a few signals for itself and refuses them.
            sigaction(number, &fallback, NULL);
        }
    }

    if (launch->session && setsid() == -1) {
        swift_spawn_fail(channel, SWIFT_SPAWN_STEP_SESSION);
    }
    if (launch->grouped && setpgid(0, launch->leader) == -1) {
        swift_spawn_fail(channel, SWIFT_SPAWN_STEP_LEADER);
    }

    if (launch->isolated) {
        swift_spawn_isolate(limit);
    }

    for (size_t index = 0; index < actions->count; index++) {
        const struct swift_spawn_operation *operation = &actions->operations[index];
        switch (operation->kind) {
        case SWIFT_SPAWN_DUP2:
            if (operation->source == operation->target) {
                if (fcntl(operation->target, F_SETFD, 0) == -1) {
                    swift_spawn_fail(channel, SWIFT_SPAWN_STEP_REDIRECT);
                }
            } else if (dup2(operation->source, operation->target) == -1) {
                swift_spawn_fail(channel, SWIFT_SPAWN_STEP_REDIRECT);
            }
            break;
        case SWIFT_SPAWN_CLOSE:
            close(operation->target);
            break;
        case SWIFT_SPAWN_OPEN: {
            int opened = open(operation->path, operation->flags, operation->mode);
            if (opened == -1) {
                swift_spawn_fail(channel, SWIFT_SPAWN_STEP_REDIRECT);
            }
            if (opened != operation->target) {
                if (dup2(opened, operation->target) == -1) {
                    swift_spawn_fail(channel, SWIFT_SPAWN_STEP_REDIRECT);
                }
                close(opened);
            }
            break;
        }
        default:
            break;
        }
    }

    // Supplementary groups first and the user last: each needs the privilege the user gives up.
    if (launch->supplementary_count >= 0) {
        if (setgroups((size_t)launch->supplementary_count, launch->supplementary) == -1) {
            swift_spawn_fail(channel, SWIFT_SPAWN_STEP_SUPPLEMENTARY);
        }
    } else if (launch->user != NULL && geteuid() == 0) {
        // A privileged caller's groups do not follow the child to another user.
        if (setgroups(0, NULL) == -1) {
            swift_spawn_fail(channel, SWIFT_SPAWN_STEP_SUPPLEMENTARY);
        }
    }
    if (launch->group != NULL && setgid(*launch->group) == -1) {
        swift_spawn_fail(channel, SWIFT_SPAWN_STEP_GROUP);
    }
    if (launch->user != NULL && setuid(*launch->user) == -1) {
        swift_spawn_fail(channel, SWIFT_SPAWN_STEP_USER);
    }

    // Entered as the new user, so a directory that user may not enter is refused.
    for (size_t index = 0; index < actions->count; index++) {
        const struct swift_spawn_operation *operation = &actions->operations[index];
        if (operation->kind == SWIFT_SPAWN_CHDIR && chdir(operation->path) == -1) {
            swift_spawn_fail(channel, SWIFT_SPAWN_STEP_DIRECTORY);
        }
    }

    sigset_t mask = *inherited;
    if (launch->isolated) {
        sigemptyset(&mask);
    }
    if (sigprocmask(SIG_SETMASK, &mask, NULL) == -1) {
        swift_spawn_fail(channel, SWIFT_SPAWN_STEP_SIGNALS);
    }

    execve(path, (char *const *)argv, envp != NULL ? (char *const *)envp : environ);
    swift_spawn_fail(channel, SWIFT_SPAWN_STEP_EXECUTE);
}

#if defined(__APPLE__)
// Darwin has no pipe2: the lock keeps one launch's channel out of another launch's fork.
static pthread_mutex_t swift_spawn_channels = PTHREAD_MUTEX_INITIALIZER;
#endif

// A pipe that closes at an exec, both ends at `floor` or above.
static int swift_spawn_channel(int ends[2], int floor) {
    int raw[2];
#if defined(__linux__)
    if (pipe2(raw, O_CLOEXEC) == -1) {
        return errno;
    }
#else
    if (pipe(raw) == -1) {
        return errno;
    }
#endif
    int result = 0;
    for (int end = 0; end < 2; end++) {
        ends[end] = fcntl(raw[end], F_DUPFD_CLOEXEC, floor);
        if (ends[end] == -1 && result == 0) {
            result = errno;
        }
        close(raw[end]);
    }
    if (result != 0) {
        for (int end = 0; end < 2; end++) {
            if (ends[end] != -1) {
                close(ends[end]);
            }
        }
    }
    return result;
}

int swift_spawn_forked(
    pid_t *pid,
    const char *path,
    const void *handle,
    int isolated,
    int session,
    int grouped,
    pid_t leader,
    const uid_t *user,
    const gid_t *group,
    int supplementary_count,
    const gid_t *supplementary,
    const char *const *argv,
    const char *const *envp,
    int *step
) {
    const struct swift_spawn_actions *actions = handle;
    *step = SWIFT_SPAWN_STEP_FORK;
    const struct swift_spawn_request launch = {
        isolated, session, grouped, leader, user, group, supplementary_count, supplementary
    };

    int floor = 3;
    for (size_t index = 0; index < actions->count; index++) {
        if (actions->operations[index].target >= floor) {
            floor = actions->operations[index].target + 1;
        }
    }
    long maximum = sysconf(_SC_OPEN_MAX);
    int limit = maximum > 0 && maximum < 65536 ? (int)maximum : 65536;

    sigset_t all;
    sigset_t inherited;
    sigfillset(&all);
    int result = pthread_sigmask(SIG_SETMASK, &all, &inherited);
    if (result != 0) {
        *step = SWIFT_SPAWN_STEP_SIGNALS;
        return result;
    }

#if defined(__APPLE__)
    pthread_mutex_lock(&swift_spawn_channels);
#endif
    int ends[2];
    pid_t child = -1;
    result = swift_spawn_channel(ends, floor);
    if (result == 0) {
        child = fork();
        if (child == 0) {
            close(ends[0]);
            swift_spawn_child(ends[1], limit, path, actions, &launch, &inherited, argv, envp);
        }
        if (child == -1) {
            result = errno;
            close(ends[0]);
        }
        close(ends[1]);
    }
#if defined(__APPLE__)
    pthread_mutex_unlock(&swift_spawn_channels);
#endif
    pthread_sigmask(SIG_SETMASK, &inherited, NULL);
    if (result != 0) {
        return result;
    }

    // The exec closes the channel: nothing to read means the program runs.
    struct swift_spawn_report report;
    ssize_t count;
    do {
        count = read(ends[0], &report, sizeof(report));
    } while (count < 0 && errno == EINTR);
    int failure = count < 0 ? errno : 0;
    close(ends[0]);
    if (count == 0) {
        *pid = child;
        return 0;
    }
    if (count < 0) {
        kill(child, SIGKILL);
    }
    int status;
    while (waitpid(child, &status, 0) == -1 && errno == EINTR) {
    }
    if (count == (ssize_t)sizeof(report)) {
        *step = report.step;
        return report.error;
    }
    return failure != 0 ? failure : EIO;
}

#endif

#endif
