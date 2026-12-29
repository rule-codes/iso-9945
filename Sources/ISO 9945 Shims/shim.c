#if defined(__APPLE__) || defined(__linux__)

#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <ifaddrs.h>
#include <net/if.h>
#include <netinet/in.h>
#include <stddef.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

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

#if defined(__linux__)
#define ISO9945_TRAFFIC_V4_RECEIVED IP_TOS
#else
#define ISO9945_TRAFFIC_V4_RECEIVED IP_RECVTOS
#endif

enum { ISO9945_CONTROL_TRAFFIC = 1, ISO9945_CONTROL_PACKET = 2 };

size_t iso9945_control_encode(void *buffer, size_t capacity, size_t used, const iso9945_control *message) {
    int level;
    int type;
    size_t size;
    union {
        int octet;
        struct in_pktinfo ipv4;
        struct in6_pktinfo ipv6;
    } payload;
    memset(&payload, 0, sizeof payload);

    if (message->kind == ISO9945_CONTROL_TRAFFIC) {
        level = message->family == AF_INET6 ? IPPROTO_IPV6 : IPPROTO_IP;
        type = message->family == AF_INET6 ? IPV6_TCLASS : IP_TOS;
        payload.octet = message->octet;
        size = sizeof payload.octet;
    } else if (message->family == AF_INET6) {
        level = IPPROTO_IPV6;
        type = IPV6_PKTINFO;
        memcpy(&payload.ipv6.ipi6_addr, message->address, 16);
        payload.ipv6.ipi6_ifindex = message->iso9945_index;
        size = sizeof payload.ipv6;
    } else {
        level = IPPROTO_IP;
        type = IP_PKTINFO;
        memcpy(&payload.ipv4.ipi_spec_dst, message->address, 4);
        payload.ipv4.ipi_ifindex = message->iso9945_index;
        size = sizeof payload.ipv4;
    }

    if (capacity - used < CMSG_SPACE(size)) {
        return 0;
    }
    unsigned char *start = (unsigned char *)buffer + used;
    memset(start, 0, CMSG_SPACE(size));
    struct cmsghdr header;
    memset(&header, 0, sizeof header);
    header.cmsg_len = CMSG_LEN(size);
    header.cmsg_level = level;
    header.cmsg_type = type;
    memcpy(start, &header, sizeof header);
    memcpy(start + CMSG_LEN(0), &payload, size);
    return used + CMSG_SPACE(size);
}

int iso9945_control_decode(const void *buffer, size_t length, size_t *offset, iso9945_control *message) {
    while (*offset <= length && length - *offset >= sizeof(struct cmsghdr)) {
        const unsigned char *start = (const unsigned char *)buffer + *offset;
        struct cmsghdr header;
        memcpy(&header, start, sizeof header);
        if (header.cmsg_len < CMSG_LEN(0) || header.cmsg_len > length - *offset) {
            break;
        }
        size_t size = header.cmsg_len - CMSG_LEN(0);
        const unsigned char *data = start + CMSG_LEN(0);
        *offset += CMSG_SPACE(size);
        memset(message, 0, sizeof *message);

        if (header.cmsg_level == IPPROTO_IP && header.cmsg_type == ISO9945_TRAFFIC_V4_RECEIVED && size >= 1) {
            message->kind = ISO9945_CONTROL_TRAFFIC;
            message->family = AF_INET;
            message->octet = data[0];
            return 1;
        }
        if (header.cmsg_level == IPPROTO_IPV6 && header.cmsg_type == IPV6_TCLASS && size >= sizeof(int)) {
            int value;
            memcpy(&value, data, sizeof value);
            message->kind = ISO9945_CONTROL_TRAFFIC;
            message->family = AF_INET6;
            message->octet = (uint8_t)value;
            return 1;
        }
        if (header.cmsg_level == IPPROTO_IP && header.cmsg_type == IP_PKTINFO && size >= sizeof(struct in_pktinfo)) {
            struct in_pktinfo info;
            memcpy(&info, data, sizeof info);
            message->kind = ISO9945_CONTROL_PACKET;
            message->family = AF_INET;
            message->iso9945_index = (uint32_t)info.ipi_ifindex;
            memcpy(message->address, &info.ipi_addr, 4);
            return 1;
        }
        if (header.cmsg_level == IPPROTO_IPV6 && header.cmsg_type == IPV6_PKTINFO && size >= sizeof(struct in6_pktinfo)) {
            struct in6_pktinfo info;
            memcpy(&info, data, sizeof info);
            message->kind = ISO9945_CONTROL_PACKET;
            message->family = AF_INET6;
            message->iso9945_index = (uint32_t)info.ipi6_ifindex;
            memcpy(message->address, &info.ipi6_addr, 16);
            return 1;
        }
    }
    return 0;
}

int iso9945_membership(int fd, int family, const uint8_t *group, uint32_t interface_index, int join) {
    struct group_req request;
    memset(&request, 0, sizeof request);
    request.gr_interface = interface_index;

    if (family == AF_INET6) {
        struct sockaddr_in6 address;
        memset(&address, 0, sizeof address);
        address.sin6_family = AF_INET6;
#if defined(__APPLE__)
        address.sin6_len = sizeof address;
#endif
        memcpy(&address.sin6_addr, group, 16);
        memcpy(&request.gr_group, &address, sizeof address);
    } else {
        struct sockaddr_in address;
        memset(&address, 0, sizeof address);
        address.sin_family = AF_INET;
#if defined(__APPLE__)
        address.sin_len = sizeof address;
#endif
        memcpy(&address.sin_addr, group, 4);
        memcpy(&request.gr_group, &address, sizeof address);
    }

    int level = family == AF_INET6 ? IPPROTO_IPV6 : IPPROTO_IP;
    int option = join ? MCAST_JOIN_GROUP : MCAST_LEAVE_GROUP;
    return setsockopt(fd, level, option, &request, sizeof request);
}

int iso9945_ip_recvtos(void) { return IP_RECVTOS; }
int iso9945_ip_pktinfo(void) { return IP_PKTINFO; }
int iso9945_ipv6_recvtclass(void) { return IPV6_RECVTCLASS; }
int iso9945_ipv6_recvpktinfo(void) { return IPV6_RECVPKTINFO; }

static void iso9945_address_copy(const struct sockaddr *source, int family, void *destination) {
    size_t size = family == AF_INET6 ? sizeof(struct sockaddr_in6) : sizeof(struct sockaddr_in);
#if defined(__APPLE__)
    if (source->sa_len < size) {
        size = source->sa_len;
    }
#endif
    memcpy(destination, source, size);
    ((struct sockaddr *)destination)->sa_family = (sa_family_t)family;
}

int iso9945_interfaces_open(void **list) {
    struct ifaddrs *head = NULL;
    int result = getifaddrs(&head);
    *list = head;
    return result;
}

void iso9945_interfaces_close(void *list) {
    freeifaddrs(list);
}

int iso9945_interfaces_next(
    const void **position, iso9945_interface_entry *entry, void *address, void *netmask, void *peer) {
    const struct ifaddrs *node = *position;
    if (node == NULL) {
        return 0;
    }
    *position = node->ifa_next;
    memset(entry, 0, sizeof *entry);
    entry->name = node->ifa_name;
    entry->iso9945_multicast = (node->ifa_flags & IFF_MULTICAST) != 0;
    if (node->ifa_addr == NULL) {
        return 1;
    }
    int family = node->ifa_addr->sa_family;
    if (family != AF_INET && family != AF_INET6) {
        return 1;
    }
    entry->family = family;
    iso9945_address_copy(node->ifa_addr, family, address);
    if (node->ifa_netmask != NULL) {
        entry->iso9945_masked = 1;
        iso9945_address_copy(node->ifa_netmask, family, netmask);
    }
    if (node->ifa_dstaddr != NULL && node->ifa_dstaddr->sa_family == family) {
        if (node->ifa_flags & IFF_BROADCAST) {
            entry->iso9945_peer = 1;
        } else if (node->ifa_flags & IFF_POINTOPOINT) {
            entry->iso9945_peer = 2;
        }
        if (entry->iso9945_peer != 0) {
            iso9945_address_copy(node->ifa_dstaddr, family, peer);
        }
    }
    return 1;
}

#if defined(__linux__)

static int iso9945_socket_flags(int nonblocking, int close_on_exec) {
    return (nonblocking ? SOCK_NONBLOCK : 0) | (close_on_exec ? SOCK_CLOEXEC : 0);
}

int iso9945_socket(int domain, int type, int protocol, int nonblocking, int close_on_exec) {
    return socket(domain, type | iso9945_socket_flags(nonblocking, close_on_exec), protocol);
}

int iso9945_accept(int fd, int nonblocking, int close_on_exec) {
    return accept4(fd, NULL, NULL, iso9945_socket_flags(nonblocking, close_on_exec));
}

int iso9945_socketpair(
    int domain, int type, int protocol, int nonblocking, int close_on_exec, int *first, int *second) {
    int pair[2] = {-1, -1};
    int result = socketpair(domain, type | iso9945_socket_flags(nonblocking, close_on_exec), protocol, pair);
    *first = pair[0];
    *second = pair[1];
    return result;
}

#else

static int iso9945_socket_set(int fd, int nonblocking, int close_on_exec) {
    if (fd < 0) {
        return -1;
    }
    int flags = nonblocking ? fcntl(fd, F_GETFL) : 0;
    if (flags < 0 || (nonblocking && fcntl(fd, F_SETFL, flags | O_NONBLOCK) < 0)
        || (close_on_exec && fcntl(fd, F_SETFD, FD_CLOEXEC) < 0)) {
        int error = errno;
        close(fd);
        errno = error;
        return -1;
    }
    return fd;
}

int iso9945_socket(int domain, int type, int protocol, int nonblocking, int close_on_exec) {
    return iso9945_socket_set(socket(domain, type, protocol), nonblocking, close_on_exec);
}

int iso9945_accept(int fd, int nonblocking, int close_on_exec) {
    return iso9945_socket_set(accept(fd, NULL, NULL), nonblocking, close_on_exec);
}

int iso9945_socketpair(
    int domain, int type, int protocol, int nonblocking, int close_on_exec, int *first, int *second) {
    int pair[2] = {-1, -1};
    if (socketpair(domain, type, protocol, pair) != 0) {
        return -1;
    }
    if (iso9945_socket_set(pair[0], nonblocking, close_on_exec) < 0) {
        int error = errno;
        close(pair[1]);
        errno = error;
        return -1;
    }
    if (iso9945_socket_set(pair[1], nonblocking, close_on_exec) < 0) {
        int error = errno;
        close(pair[0]);
        errno = error;
        return -1;
    }
    *first = pair[0];
    *second = pair[1];
    return 0;
}

#endif

#endif
