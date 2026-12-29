#ifndef CISO9945_SHIM_H
#define CISO9945_SHIM_H

#if defined(__APPLE__) || defined(__linux__) || defined(__OpenBSD__)

#include <sys/ioctl.h>

static inline int iso9945_ioctl_tiocgwinsz(int fd, struct winsize *ws) {
    return ioctl(fd, TIOCGWINSZ, ws);
}

extern char **environ;

/// The calling process's environment list. Read through this accessor, Swift
/// imports no mutable C global, which Musl's module declares without a
/// concurrency annotation.
static inline char **iso9945_environ(void) {
    return environ;
}

#include <stdint.h>
#include <sys/types.h>
#if defined(__linux__)
#include <sys/sysmacros.h>
#endif

static inline unsigned int iso9945_device_major(uint64_t dev) {
    return (unsigned int)major((dev_t)dev);
}

static inline unsigned int iso9945_device_minor(uint64_t dev) {
    return (unsigned int)minor((dev_t)dev);
}

static inline uint64_t iso9945_device_make(unsigned int major_number, unsigned int minor_number) {
    return (uint64_t)makedev(major_number, minor_number);
}

#include <fnmatch.h>

static inline int iso9945_fnm_pathname(void) { return FNM_PATHNAME; }
static inline int iso9945_fnm_noescape(void) { return FNM_NOESCAPE; }
static inline int iso9945_fnm_period(void)   { return FNM_PERIOD; }

#ifdef FNM_CASEFOLD
static inline int iso9945_fnm_casefold(void) { return FNM_CASEFOLD; }
#elif defined(__GLIBC__)

static inline int iso9945_fnm_casefold(void) { return 1 << 4; }
#else
static inline int iso9945_fnm_casefold(void) { return 0; }
#endif

static inline int iso9945_fnm_nomatch(void) { return FNM_NOMATCH; }

static inline int iso9945_fnmatch(const char *pattern, const char *string, int flags) {
    return fnmatch(pattern, string, flags);
}

#endif

#if defined(__APPLE__)

#include <sys/mman.h>

static inline int iso9945_shm_open(const char *name, int oflag, mode_t mode) {
    return shm_open(name, oflag, mode);
}

#endif

#if defined(__APPLE__) || defined(__linux__)

/// POSIX.1-2024 dladdr: the pathname of the mapped object file that holds
/// `address`, or NULL when no mapped object holds it. The text belongs to the
/// loader and stays valid while that object is loaded. Defined in shim.c,
/// which asks for dladdr's declaration where the C library hides it.
const char *iso9945_dladdr_fname(const void *address);

#endif

#if defined(__linux__)

/// POSIX.1-2024 pipe2 with O_CLOEXEC: a pipe whose two ends close on exec from
/// the start. Defined in shim.c, which asks for pipe2's declaration where the C
/// library hides it.
int iso9945_pipe_close_on_exec(int descriptors[2]);

#endif

#if defined(__APPLE__) || defined(__linux__)

#include <stddef.h>
#include <stdint.h>

typedef struct {
    int32_t kind;
    int32_t family;
    uint8_t octet;
    uint32_t iso9945_index;
    uint8_t address[16];
} iso9945_control;

size_t iso9945_control_encode(void *buffer, size_t capacity, size_t used, const iso9945_control *message);

int iso9945_control_decode(const void *buffer, size_t length, size_t *offset, iso9945_control *message);

int iso9945_membership(int fd, int family, const uint8_t *group, uint32_t interface_index, int join);

int iso9945_ip_recvtos(void);
int iso9945_ip_pktinfo(void);
int iso9945_ipv6_recvtclass(void);
int iso9945_ipv6_recvpktinfo(void);

typedef struct {
    const char *name;
    int32_t family;
    int32_t iso9945_masked;
    int32_t iso9945_multicast;
    int32_t iso9945_peer;
} iso9945_interface_entry;

int iso9945_interfaces_open(void **list);

void iso9945_interfaces_close(void *list);

int iso9945_interfaces_next(
    const void **position, iso9945_interface_entry *entry, void *address, void *netmask, void *peer);

int iso9945_socket(int domain, int type, int protocol, int nonblocking, int close_on_exec);

int iso9945_accept(int fd, int nonblocking, int close_on_exec);

int iso9945_socketpair(
    int domain, int type, int protocol, int nonblocking, int close_on_exec, int *first, int *second);

#endif

#endif
