#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>
#include <stdio.h>

int
willow__read_fd(int socket) {
    char buffer[4096];

    struct msghdr msg = { 0 };
    msg.msg_control = &buffer;
    msg.msg_controllen = sizeof(buffer);

    ssize_t size = recvmsg(socket, &msg, MSG_CMSG_CLOEXEC);
    if (size < 0) return -1;

    int fd = -1;

    for (struct cmsghdr *cmsg = CMSG_FIRSTHDR(&msg); cmsg; cmsg = CMSG_NXTHDR(&msg, cmsg))
        if (cmsg->cmsg_type == SCM_RIGHTS) {
            size_t fd_count = (cmsg->cmsg_len - CMSG_LEN(0)) / sizeof(int);
            int *fds = (int*)CMSG_DATA(cmsg);

            if (fd_count == 0) continue;
            if (fd >= 0) close(fd);
            fd = fds[0];

            for (size_t c = 1; c < fd_count; c++)
                close(fds[c]);
        }

    return fd;
}

int
willow__write_fd(int socket, int fd) {
    return -1;
}

int
willow__open_socket(const char *path) {
    int fd = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0);

    if (fd < 0) return -1;

    struct sockaddr_un addr = { 0 };
    addr.sun_family = AF_UNIX;
    snprintf(addr.sun_path, sizeof(addr.sun_path), path);

    if (connect(fd, (struct sockaddr*)&addr, sizeof(addr)) < 0) {
        close(fd);
        return -1;
    }

    return fd;
}
