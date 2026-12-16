#if defined(__APPLE__) || defined(__linux__)

#define _GNU_SOURCE
#include <dlfcn.h>
#include <stddef.h>

#include "shim.h"

const char *iso9945_dladdr_fname(const void *address) {
    Dl_info info;
    if (dladdr(address, &info) == 0) {
        return NULL;
    }
    return info.dli_fname;
}

#endif
