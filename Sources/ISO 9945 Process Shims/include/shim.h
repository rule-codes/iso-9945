#ifndef CPOSIX_PROCESS_SHIM_H
#define CPOSIX_PROCESS_SHIM_H

#if defined(__APPLE__) || defined(__linux__)

#include <signal.h>
#include <string.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>
#include <errno.h>

#if defined(__APPLE__)
#include <TargetConditionals.h>
#if TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_VISION
#define CPOSIX_PROCESS_SPAWN_UNAVAILABLE 0
#else
#define CPOSIX_PROCESS_SPAWN_UNAVAILABLE 1
#endif
#else
#define CPOSIX_PROCESS_SPAWN_UNAVAILABLE 0
#endif

#if defined(__APPLE__)
static inline pid_t swift_fork(void) {
#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE
    errno = ENOSYS;
    return -1;
#else
    return fork();
#endif
}
#endif

static inline int swift_waitid_exited(pid_t pid, int options, int * _Nonnull exited) {
    siginfo_t information;
    memset(&information, 0, sizeof(information));
    int rc = waitid(P_PID, (id_t)pid, &information, WEXITED | WNOWAIT | options);
    *exited = rc == 0 && information.si_pid != 0;
    return rc;
}

static inline int swift_WIFEXITED(int status) {
    return WIFEXITED(status);
}

static inline int swift_WEXITSTATUS(int status) {
    return WEXITSTATUS(status);
}

static inline int swift_WIFSIGNALED(int status) {
    return WIFSIGNALED(status);
}

static inline int swift_WTERMSIG(int status) {
    return WTERMSIG(status);
}

static inline int swift_WIFSTOPPED(int status) {
    return WIFSTOPPED(status);
}

static inline int swift_WSTOPSIG(int status) {
    return WSTOPSIG(status);
}

static inline int swift_WIFCONTINUED(int status) {
    return WIFCONTINUED(status);
}

#ifdef WCOREDUMP
static inline int swift_WCOREDUMP(int status) {
    return WCOREDUMP(status);
}
#endif

static inline int swift_execve(
    const char * _Nonnull path,
    const char * _Nullable const * _Nonnull argv,
    const char * _Nullable const * _Nonnull envp
) {
#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE
    (void)path;
    (void)argv;
    (void)envp;
    errno = ENOSYS;
    return -1;
#else

    return execve(path, (char *const *)argv, (char *const *)envp);
#endif
}

#include <signal.h>
#include <spawn.h>
#if defined(__APPLE__)
#include <pthread/spawn.h>
#include <sys/qos.h>
#endif
#if defined(__linux__) && !defined(POSIX_SPAWN_SETSID)
#define POSIX_SPAWN_SETSID 0x80
#endif
#include <fcntl.h>
#include <stdlib.h>
#include <errno.h>

extern char * _Nullable * _Nullable environ;

static inline int swift_posix_spawn(
    pid_t * _Nonnull pid,
    const char * _Nonnull path,
    const void * _Nullable file_actions,
    const void * _Nullable attrp,
    const char * _Nullable const * _Nonnull argv,
    const char * _Nullable const * _Nullable envp
) {
#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE
    (void)pid;
    (void)path;
    (void)file_actions;
    (void)attrp;
    (void)argv;
    (void)envp;
    return ENOSYS;
#else
    return posix_spawn(
        pid,
        path,
        (const posix_spawn_file_actions_t *)file_actions,
        (const posix_spawnattr_t *)attrp,
        (char *const *)argv,
        envp != NULL ? (char *const *)envp : environ
    );
#endif
}

enum swift_spawn_operation_kind {
    SWIFT_SPAWN_DUP2,
    SWIFT_SPAWN_CLOSE,
    SWIFT_SPAWN_OPEN,
    SWIFT_SPAWN_CHDIR
};

struct swift_spawn_operation {
    int kind;
    int source;
    int target;
    int flags;
    mode_t mode;
    char * _Nullable path;
};

#if !CPOSIX_PROCESS_SPAWN_UNAVAILABLE
// The posix_spawn actions come first: the handle is also a `posix_spawn_file_actions_t *`.
struct swift_spawn_actions {
#if defined(__APPLE__)
    posix_spawn_file_actions_t _Nullable actions;
#else
    posix_spawn_file_actions_t actions;
#endif
    struct swift_spawn_operation * _Nullable operations;
    size_t count;
};
#endif

int swift_spawn_record(
    void * _Nonnull handle,
    int kind,
    int source,
    int target,
    int flags,
    mode_t mode,
    const char * _Nullable path
);
void swift_spawn_forget(void * _Nonnull handle);

static inline void * _Nullable swift_posix_spawn_file_actions_init(int * _Nonnull result) {
#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE
    *result = ENOSYS;
    return NULL;
#else
    struct swift_spawn_actions *actions =
        (struct swift_spawn_actions *)calloc(1, sizeof(struct swift_spawn_actions));
    if (actions == NULL) {
        *result = ENOMEM;
        return NULL;
    }
    int rc = posix_spawn_file_actions_init(&actions->actions);
    if (rc != 0) {
        free(actions);
        *result = rc;
        return NULL;
    }
    *result = 0;
    return actions;
#endif
}

static inline int swift_posix_spawn_file_actions_destroy(void * _Nonnull handle) {
#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE
    (void)handle;
    return ENOSYS;
#else
    posix_spawn_file_actions_t *actions = (posix_spawn_file_actions_t *)handle;
    int rc = posix_spawn_file_actions_destroy(actions);
    swift_spawn_forget(handle);
    free(handle);
    return rc;
#endif
}

static inline int swift_posix_spawn_file_actions_addopen(
    void * _Nonnull handle,
    int fildes,
    const char * _Nonnull path,
    int oflag,
    mode_t mode
) {
#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE
    (void)handle;
    (void)fildes;
    (void)path;
    (void)oflag;
    (void)mode;
    return ENOSYS;
#else
    posix_spawn_file_actions_t *actions = (posix_spawn_file_actions_t *)handle;
    int rc = posix_spawn_file_actions_addopen(actions, fildes, path, oflag, mode);
    return rc != 0 ? rc : swift_spawn_record(handle, SWIFT_SPAWN_OPEN, -1, fildes, oflag, mode, path);
#endif
}

static inline int swift_posix_spawn_file_actions_adddup2(
    void * _Nonnull handle,
    int fildes,
    int newfildes
) {
#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE
    (void)handle;
    (void)fildes;
    (void)newfildes;
    return ENOSYS;
#else
    posix_spawn_file_actions_t *actions = (posix_spawn_file_actions_t *)handle;
    int rc = posix_spawn_file_actions_adddup2(actions, fildes, newfildes);
    return rc != 0 ? rc : swift_spawn_record(handle, SWIFT_SPAWN_DUP2, fildes, newfildes, 0, 0, NULL);
#endif
}

static inline int swift_posix_spawn_file_actions_addclose(
    void * _Nonnull handle,
    int fildes
) {
#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE
    (void)handle;
    (void)fildes;
    return ENOSYS;
#else
    posix_spawn_file_actions_t *actions = (posix_spawn_file_actions_t *)handle;
    int rc = posix_spawn_file_actions_addclose(actions, fildes);
    return rc != 0 ? rc : swift_spawn_record(handle, SWIFT_SPAWN_CLOSE, -1, fildes, 0, 0, NULL);
#endif
}

#if defined(__linux__)
extern int posix_spawn_file_actions_addchdir_np(
    posix_spawn_file_actions_t * _Nonnull file_actions,
    const char * _Nonnull path
);
#endif

static inline int swift_posix_spawn_file_actions_addchdir(
    void * _Nonnull handle,
    const char * _Nonnull path
) {
#if defined(__APPLE__) && !TARGET_OS_OSX

    (void)handle;
    (void)path;
    return ENOSYS;
#else
    posix_spawn_file_actions_t *actions = (posix_spawn_file_actions_t *)handle;
#if defined(__APPLE__) && defined(__MAC_OS_X_VERSION_MIN_REQUIRED) && (__MAC_OS_X_VERSION_MIN_REQUIRED >= 260000)
    int rc = posix_spawn_file_actions_addchdir(actions, path);
#else
    int rc = posix_spawn_file_actions_addchdir_np(actions, path);
#endif
    return rc != 0 ? rc : swift_spawn_record(handle, SWIFT_SPAWN_CHDIR, -1, -1, 0, 0, path);
#endif
}


static inline int swift_posix_spawn_file_actions_isolate(void * _Nonnull handle) {
#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE
    (void)handle;
    return ENOSYS;
#elif defined(__APPLE__)
    posix_spawn_file_actions_t *actions = (posix_spawn_file_actions_t *)handle;
    for (int fildes = 0; fildes <= 2; fildes++) {
        if (fcntl(fildes, F_GETFD) == -1 && errno == EBADF) {
            continue;
        }
        int rc = posix_spawn_file_actions_addinherit_np(actions, fildes);
        if (rc != 0) {
            return rc;
        }
    }
    return 0;
#elif defined(__GLIBC__) && (__GLIBC__ > 2 || (__GLIBC__ == 2 && __GLIBC_MINOR__ >= 34))
    posix_spawn_file_actions_t *actions = (posix_spawn_file_actions_t *)handle;
    return posix_spawn_file_actions_addclosefrom_np(actions, 3);
#else
    (void)handle;
    return ENOTSUP;
#endif
}

static inline int swift_posix_spawn_attributed(
    pid_t * _Nonnull pid,
    const char * _Nonnull path,
    const void * _Nullable file_actions,
    int isolated,
    int grouped,
    pid_t group,
    int session,
    unsigned int quality,
    const char * _Nullable const * _Nonnull argv,
    const char * _Nullable const * _Nullable envp
) {
#if CPOSIX_PROCESS_SPAWN_UNAVAILABLE
    (void)pid;
    (void)path;
    (void)file_actions;
    (void)isolated;
    (void)grouped;
    (void)group;
    (void)session;
    (void)quality;
    (void)argv;
    (void)envp;
    return ENOSYS;
#else
    posix_spawnattr_t attributes;
    int rc = posix_spawnattr_init(&attributes);
    if (rc != 0) {
        return rc;
    }
    short flags = 0;
    if (isolated) {
        sigset_t defaults;
        sigfillset(&defaults);
        sigdelset(&defaults, SIGKILL);
        sigdelset(&defaults, SIGSTOP);
        sigset_t mask;
        sigemptyset(&mask);
        rc = posix_spawnattr_setsigdefault(&attributes, &defaults);
        if (rc == 0) {
            rc = posix_spawnattr_setsigmask(&attributes, &mask);
        }
        flags |= POSIX_SPAWN_SETSIGDEF | POSIX_SPAWN_SETSIGMASK;
#if defined(__APPLE__)
        flags |= POSIX_SPAWN_CLOEXEC_DEFAULT;
#endif
    }
    if (rc == 0 && grouped) {
        rc = posix_spawnattr_setpgroup(&attributes, group);
        flags |= POSIX_SPAWN_SETPGROUP;
    }
    if (session) {
        flags |= POSIX_SPAWN_SETSID;
    }
    if (rc == 0 && quality != 0) {
#if defined(__APPLE__)
        rc = posix_spawnattr_set_qos_class_np(&attributes, (qos_class_t)quality);
#else
        rc = ENOTSUP;
#endif
    }
    if (rc == 0) {
        rc = posix_spawnattr_setflags(&attributes, flags);
    }
    if (rc == 0) {
        rc = posix_spawn(
            pid,
            path,
            (const posix_spawn_file_actions_t *)file_actions,
            &attributes,
            (char *const *)argv,
            envp != NULL ? (char *const *)envp : environ
        );
    }
    int destroyed = posix_spawnattr_destroy(&attributes);
    return rc != 0 ? rc : destroyed;
#endif
}

enum swift_spawn_step {
    SWIFT_SPAWN_STEP_FORK,
    SWIFT_SPAWN_STEP_SIGNALS,
    SWIFT_SPAWN_STEP_SESSION,
    SWIFT_SPAWN_STEP_LEADER,
    SWIFT_SPAWN_STEP_REDIRECT,
    SWIFT_SPAWN_STEP_SUPPLEMENTARY,
    SWIFT_SPAWN_STEP_GROUP,
    SWIFT_SPAWN_STEP_USER,
    SWIFT_SPAWN_STEP_DIRECTORY,
    SWIFT_SPAWN_STEP_EXECUTE,
    SWIFT_SPAWN_STEP_QUALITY
};

// `user` and `group` are NULL where not stated, `supplementary_count` negative.
// Starts a child by fork and execve. Returns 0, or the errno of the step stored in `step`;
// after a failure no child is left.
int swift_spawn_forked(
    pid_t * _Nonnull pid,
    const char * _Nonnull path,
    const void * _Nonnull handle,
    int isolated,
    int session,
    int grouped,
    pid_t leader,
    const uid_t * _Nullable user,
    const gid_t * _Nullable group,
    int supplementary_count,
    const gid_t * _Nullable supplementary,
    const char * _Nullable const * _Nonnull argv,
    const char * _Nullable const * _Nullable envp,
    int * _Nonnull step
);

#endif

#endif
