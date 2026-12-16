#if defined(__APPLE__) || defined(__linux__)

#define _GNU_SOURCE
#include <dlfcn.h>
#include <stddef.h>
#if defined(__linux__)
#include <fcntl.h>
#include <unistd.h>
#endif

#include "shim.h"

const char *iso9945_dladdr_fname(const void *address) {
    Dl_info info;
    if (dladdr(address, &info) == 0) {
        return NULL;
    }
    return info.dli_fname;
}

#if defined(__linux__)
int iso9945_pipe_close_on_exec(int descriptors[2]) {
    return pipe2(descriptors, O_CLOEXEC);
}
#endif

#endif
