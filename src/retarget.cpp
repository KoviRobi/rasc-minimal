#define _LIBC
#include <sys/unistd.h>
#include <sys/signal.h>

extern "C"
{
    void _exit(int)
    {
        while (1) { }
    }

    int _kill(pid_t, int)
    {
        while (1) { }
    }

    pid_t _getpid()
    {
        while (1) { }
    }
};
