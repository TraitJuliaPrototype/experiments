# ftb: could fully typed code change a build's time? Where the time goes first (E-949)

**Status: the first measurement only. No fix is built.** What comes next is in the design repository's `session-notes/2026-12-23-handover.md`, §4.

julia `next` 09a15b530a (`wt/s475r-julia2`), vanilla v1.13.2 (`julia-vanilla`), TraitWorld 0624bcd. One build each, side by side on two shared
compute nodes at load 51 to 58, `--trim=safe`, one thread. `one.sh` (its header: the arguments), `trace.sh`; logs in `logs/`.

| Build (the object, s) | as it is | without the library's member and definition hooks |
|---|---|---|
| hello, vanilla | 4.2 | - |
| hello, `next`, no library | 45.6 | - |
| hello, `next`, the library loaded | 79.8 | 46.5 |
| table | 84.7 | 52.0 |
| ODE | not run | 60.3 |

- **The image's own LLVM work is small:** 1.2 s on vanilla, 2.4 s (hello), 3.0 s (table), 3.9 s (ODE), wall.
- **The build compiles Julia's compiler for itself** (`trace-next.trace`, hello): 621 methods, 38.4 s of 46.0 s; vanilla 18 methods, 1.6 s of 5.1 s.
  - Two methods are 34.9 s of it: the closure `closed_choose` of `closed_nospecializeinfer_call` (29.1 s) and `verify_typeinf_trim`
    (5.8 s; on vanilla 0.8 s). A time may hold the inference of what the method calls.
  - 2.8 s is code compiled again (570 methods marked `# recompile`).
- **The cause is open.** The image does hold `closed_choose`'s inferred code. The likely cause, not confirmed: once the output's compile starts,
  every interpreter gets the build's closed mode, and the cache refuses a session's code, so the compiler's own methods are inferred again.
  `control-driver.jl` (not run) is the control: it asks for the two methods before the output's compile, under a session's rules.
- **What the programs add** (hooks off): the table 5.5 s, the ODE 13.8 s over hello with the library.
- **Limits:** one run each.
