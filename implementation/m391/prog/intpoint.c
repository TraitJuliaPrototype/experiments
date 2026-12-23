// m391: every point at which Julia can throw a pending interrupt, counted; and the interrupt thrown at one of them.
// Julia throws an interrupt on thread 0 only where it loads from the safepoint page or from the page before it (a GC
// safepoint; a lock's release or the end of a region that holds signals) with `defer_signal` zero and a handler in place.
// While armed, an interrupt is pending (jl_safepoint_enable_sigint), so each such load faults. This library's handler
// stands before Julia's: it counts the faults at which Julia would throw and steps over each (Julia's own handler, told to
// defer, then one instruction with the trap flag, then the interrupt is made pending again), until the chosen one, which it
// leaves to Julia's handler. The build of Julia is not changed. x86-64 Linux.
//     gcc -O2 -shared -fPIC -fno-omit-frame-pointer -I <julia tree>/usr/include/julia -o intpoint.so intpoint.c
#define _GNU_SOURCE
#include <julia.h>
#include <signal.h>
#include <string.h>
#include <sys/mman.h>
#include <ucontext.h>
#include <unistd.h>
#define DEPTH 24
#define NTAB (1 << 20)
typedef struct { uint64_t hash; long first, hits; uintptr_t ip[DEPTH]; } point_t;
static struct sigaction old_segv, old_trap;
static char *pages; static size_t psz;
static void (*enable)(void); static int (*consume)(void); static volatile sig_atomic_t *pending;
static jl_ptls_t ptls0;
static volatile int armed, stepping;
static volatile long count, target, thrown;
static int hashdepth = 6;
static point_t *tab; static volatile long nuniq;
static point_t hitpoint;

static int walk(ucontext_t *uc, uintptr_t *ip)
{
    uintptr_t sp = uc->uc_mcontext.gregs[REG_RSP], bp = uc->uc_mcontext.gregs[REG_RBP];
    int n = 0;
    ip[n++] = uc->uc_mcontext.gregs[REG_RIP] + 1; // (+1: looked up as a return address is)
    while (n < DEPTH && bp >= sp && bp < sp + (1ul << 24) && (bp & 7) == 0) {
        uintptr_t *f = (uintptr_t*)bp;
        if (f[1] == 0) break;
        ip[n++] = f[1];
        if (f[0] <= bp) break;
        bp = f[0];
    }
    for (int i = n; i < DEPTH; i++) ip[i] = 0;
    return n;
}
static void on_segv(int sig, siginfo_t *info, void *ctx)
{
    char *a = (char*)info->si_addr;
    jl_task_t *ct;
    if (!armed || a < pages || a >= pages + 2 * psz || (ct = jl_get_current_task()) == NULL || ct->ptls != ptls0) {
        old_segv.sa_sigaction(sig, info, ctx);
        return;
    }
    if (ptls0->defer_signal == 0 && ct->eh != NULL && *pending != 0) {
        count++;
        if (target == 0) {
            uintptr_t ip[DEPTH]; walk((ucontext_t*)ctx, ip);
            uint64_t h = 1469598103934665603ull;
            for (int i = 0; i < hashdepth; i++) h = (h ^ ip[i]) * 1099511628211ull;
            h ^= h >> 29; if (h == 0) h = 1;
            for (size_t i = h & (NTAB - 1), k = 0; k < 64; i = (i + 1) & (NTAB - 1), k++) {
                if (tab[i].hash == 0) { tab[i].hash = h; tab[i].first = count; memcpy(tab[i].ip, ip, sizeof(ip)); nuniq++; }
                if (tab[i].hash == h) { tab[i].hits++; break; }
            }
        }
        else if (count == target) {
            armed = 0; thrown = 1;
            walk((ucontext_t*)ctx, hitpoint.ip);
            old_segv.sa_sigaction(sig, info, ctx); // (throws: the context is changed to the handler's)
            return;
        }
    }
    ptls0->defer_signal++;
    old_segv.sa_sigaction(sig, info, ctx);
    ptls0->defer_signal--;
    mprotect(pages, 2 * psz, PROT_READ);
    stepping = 1;
    ((ucontext_t*)ctx)->uc_mcontext.gregs[REG_EFL] |= 0x100;
}
static void on_trap(int sig, siginfo_t *info, void *ctx)
{
    if (!stepping) {
        if (old_trap.sa_flags & SA_SIGINFO) old_trap.sa_sigaction(sig, info, ctx);
        else { signal(SIGTRAP, SIG_DFL); }
        return;
    }
    stepping = 0;
    ((ucontext_t*)ctx)->uc_mcontext.gregs[REG_EFL] &= ~0x100l;
    if (armed) {
        mprotect(pages, psz, PROT_NONE);
        enable();
        mprotect(pages + psz, psz, PROT_NONE);
    }
}
// base: the load address of libjulia-internal; the offsets from nm
void ip_init(char *base, size_t o_pages, size_t o_enable, size_t o_consume, size_t o_pending, int depth)
{
    psz = getpagesize(); pages = *(char**)(base + o_pages);
    enable = (void(*)(void))(base + o_enable); consume = (int(*)(void))(base + o_consume);
    pending = (volatile sig_atomic_t*)(base + o_pending); hashdepth = depth;
    ptls0 = jl_get_current_task()->ptls;
    tab = (point_t*)calloc(NTAB, sizeof(point_t));
    struct sigaction s; memset(&s, 0, sizeof s); sigemptyset(&s.sa_mask);
    s.sa_flags = SA_ONSTACK | SA_SIGINFO; s.sa_sigaction = on_segv;
    sigaction(SIGSEGV, &s, &old_segv);
    s.sa_sigaction = on_trap; sigaction(SIGTRAP, &s, &old_trap);
}
void ip_arm(long t) { count = 0; target = t; thrown = 0; memset(&hitpoint, 0, sizeof hitpoint); armed = 1; enable(); }
// ends the window: the points passed. An interrupt not thrown is taken back
long ip_disarm(void) { int a = armed; armed = 0; if (a) consume(); return count; }
long ip_thrown(void) { return thrown; }
long ip_nuniq(void) { return nuniq; }
void ip_hit(uintptr_t *out) { memcpy(out, hitpoint.ip, sizeof(hitpoint.ip)); }
// the recorded points in the table's order: each `first, hits, ip[DEPTH]`
long ip_points(uintptr_t *out, long max)
{
    long n = 0;
    for (size_t i = 0; i < NTAB && n < max; i++) if (tab[i].hash) {
        out[0] = tab[i].first; out[1] = tab[i].hits; memcpy(out + 2, tab[i].ip, sizeof(tab[i].ip)); out += 2 + DEPTH; n++; }
    return n;
}
void ip_clear(void) { memset(tab, 0, NTAB * sizeof(point_t)); nuniq = 0; }
// the running task's and its thread's state that an interrupt can leave half done
void ip_state(int64_t *o)
{
    jl_task_t *ct = jl_get_current_task(); jl_ptls_t p = ct->ptls;
    o[0] = (ct->reentrant_timing & 0b1110) >> 1; o[1] = p->in_pure_callback; o[2] = (int64_t)p->engine_nqueued;
    o[3] = p->defer_signal; o[4] = p->locks.len; o[5] = p->finalizers_inhibited;
}
