// m391-review: the state an interrupt can leave half done, of every thread and of the running task.
//   gcc -O1 -shared -fPIC -I <tree>/usr/include/julia -o state.so state.c
#include <julia.h>
#include <julia_threads.h>
// out: 6 numbers a thread: defer_signal, engine_nqueued, locks, finalizers_inhibited, in_pure_callback, in_finalizer
int rv_threads(_Atomic(jl_ptls_t*) *states, int64_t *o, int max)
{
    int n = jl_atomic_load_relaxed(&jl_n_threads); jl_ptls_t *all = jl_atomic_load_relaxed(states);
    for (int i = 0; i < n && i < max; i++) {
        jl_ptls_t p = all[i];
        *o++ = p->defer_signal; *o++ = (int64_t)p->engine_nqueued; *o++ = p->locks.len; *o++ = p->finalizers_inhibited;
        *o++ = p->in_pure_callback; *o++ = p->in_finalizer;
    }
    return n < max ? n : max;
}
int64_t rv_depth(void) { return jl_get_current_task()->reentrant_timing; }
