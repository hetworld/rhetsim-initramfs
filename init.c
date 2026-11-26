/*
 * Minimal freestanding /init for RhetSim's first initramfs.
 *
 * Deliberately uses only RISC-V Linux syscalls:
 *   - no libc (glibc static pulls in FP code; the simulated CPU has no F/D)
 *   - no floating point, no stack protector
 *
 * It prints a marker, mounts /proc, dumps /proc/interrupts, then blocks
 * reading the console (so Linux stays alive and UART RX can be tested later).
 */

#define SYS_mount      40
#define SYS_openat     56
#define SYS_close      57
#define SYS_read       63
#define SYS_write      64
#define SYS_nanosleep  101

#define AT_FDCWD (-100)
#define O_RDONLY 0
#define O_RDWR   2

struct timespec {
    long tv_sec;
    long tv_nsec;
};

static inline long syscall1(long n, long a)
{
    register long a0 asm("a0") = a;
    register long a7 asm("a7") = n;
    asm volatile("ecall" : "+r"(a0) : "r"(a7) : "memory");
    return a0;
}

static inline long syscall2(long n, long a, long b)
{
    register long a0 asm("a0") = a;
    register long a1 asm("a1") = b;
    register long a7 asm("a7") = n;
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a7) : "memory");
    return a0;
}

static inline long syscall3(long n, long a, long b, long c)
{
    register long a0 asm("a0") = a;
    register long a1 asm("a1") = b;
    register long a2 asm("a2") = c;
    register long a7 asm("a7") = n;
    asm volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a7) : "memory");
    return a0;
}

static inline long syscall4(long n, long a, long b, long c, long d)
{
    register long a0 asm("a0") = a;
    register long a1 asm("a1") = b;
    register long a2 asm("a2") = c;
    register long a3 asm("a3") = d;
    register long a7 asm("a7") = n;
    asm volatile("ecall" : "+r"(a0)
                 : "r"(a1), "r"(a2), "r"(a3), "r"(a7)
                 : "memory");
    return a0;
}

static inline long syscall5(long n, long a, long b, long c, long d, long e)
{
    register long a0 asm("a0") = a;
    register long a1 asm("a1") = b;
    register long a2 asm("a2") = c;
    register long a3 asm("a3") = d;
    register long a4 asm("a4") = e;
    register long a7 asm("a7") = n;
    asm volatile("ecall" : "+r"(a0)
                 : "r"(a1), "r"(a2), "r"(a3), "r"(a4), "r"(a7)
                 : "memory");
    return a0;
}

static unsigned long slen(const char *s)
{
    unsigned long n = 0;
    while (s[n])
        n++;
    return n;
}

static void wr(long fd, const char *s)
{
    syscall3(SYS_write, fd, (long)s, (long)slen(s));
}

static void dump_interrupts(long out)
{
    long f;
    char buf[2048];

    f = syscall4(SYS_openat, AT_FDCWD, (long)"/proc/interrupts", O_RDONLY, 0);
    if (f < 0) {
        wr(out, "RHETSIM_INIT_NO_PROC_INTERRUPTS\n");
        return;
    }

    for (;;) {
        long n = syscall3(SYS_read, f, (long)buf, (long)sizeof(buf));
        if (n <= 0)
            break;
        syscall3(SYS_write, out, (long)buf, n);
    }
    syscall1(SYS_close, f);
}

void _start(void)
{
    long con, out, in;
    struct timespec ts = { 1, 0 };

    con = syscall4(SYS_openat, AT_FDCWD, (long)"/dev/console", O_RDWR, 0);
    out = con >= 0 ? con : 1;
    in  = con >= 0 ? con : 0;

    wr(out, "\nRHETSIM_INIT_BEGIN\n");
    if (syscall5(SYS_mount, (long)"proc", (long)"/proc", (long)"proc", 0, 0) != 0)
        wr(out, "RHETSIM_INIT_NO_PROC_MOUNT\n");

    dump_interrupts(out);
    wr(out, "RHETSIM_INIT_SLEEP\n");
    syscall2(SYS_nanosleep, (long)&ts, 0);
    wr(out, "RHETSIM_INIT_SLEPT\n");
    dump_interrupts(out);

    wr(out, "RHETSIM_INIT_OK\n");
    wr(out, "RHETSIM_INIT_IDLE\n");

    for (;;) {
        char c;
        long n = syscall3(SYS_read, in, (long)&c, 1);
        if (n > 0)
            syscall3(SYS_write, out, (long)&c, 1);
        else
            syscall2(SYS_nanosleep, (long)&ts, 0);
    }
}
