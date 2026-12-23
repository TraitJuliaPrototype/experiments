# ftb: could fully typed code change a build's time? Where the time goes first (E-949)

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
- The cause: "The control" below.
- **What the programs add** (hooks off): the table 5.5 s, the ODE 13.8 s over hello with the library.
- **Limits:** one run each.

## The control (E-950)

`control.sh`, julia 09a15b530a, three runs of each arm side by side on csp14c25, load 16 to 31 (`logs/control.log`). One arm asks for the two
methods in the build's script, before the output's compile starts.
- **The image does not lack them.** Asked for in the script, `closed_choose` takes 0.0007 s and `verify_typeinf_trim` 0.30 s; in the build 29.4 to 29.7 s
  and 5.8 to 6.0 s.
- **The cost is not the method's.** With `closed_choose` compiled before, the next method of the compiler the process asks for (`handle1`) takes the
  29.1 to 30.3 s in its place. The build goes from 48.1 to 48.6 s to 42.0 to 43.4 s.
- **The reading:** the first method the process needs once the output's compile has started is inferred by the build's rules. `default_mode`
  (`types.jl`) gives every interpreter the build's mode, and the cache's lookup (`cicache.jl`, bcf9d2939c) refuses and ends a session's code, so
  the method is inferred with everything it calls: the compiler. The control does not show that the mode is the cause; the fix does, or refutes it.

## The design of the fix (written before it was built)

1. **The rule:** a build's rules are its output's. Code the build's process runs is a session's (compiler §7.6 says so for code run while the program loads).
2. **Who asks decides:** the runtime asks for code to run through `typeinf_ext_toplevel(mi, world, SOURCE_MODE_ABI, ...)`; the output's queue asks
   through `typeinf_ext_toplevel(methods, worlds, ...)`. For the first, no check or build is in progress (`CLOSED_ACTIVE` is `nothing` until it returns).
3. **The mark:** one bit in the code's flags, "for a build's output", a second bit of the policy (plain or by facts) every lookup already names.
4. **Neither is taken for the other:** each lookup of code to run asks for a policy without the bit, so it passes over the output's code (one compiled
   to a constant too); the output's cache asks with the bit, so it passes over a session's. Reservations in the engine are per policy, so also per kind.
5. **A session's code is no longer ended by the output's lookups.** Both kinds lie side by side in a method instance's cache.
6. **The image:** where an instance has code of the output, the trimmed image's writer leaves out the session's; it clears the bit, as it clears all but three.
7. **What would show it wrong:** the 29 s stay; a program that needs one method in both roles prints a wrong value or runs the other kind's code
   (gate n246, both orders); a trimmed program's output differs or has errors; n123 or n124 fail; the oracles find a new failure.

## Could fully typed code change a build? The criterion (committed before a build of these programs was run)

- **Yes** if the reusable code (packages' and Base's, which could be compiled beforehand) is more than half of a build beyond plain Julia's
  fixed cost, **and** a rebuild after a one-line edit of the program could be at least three times faster. **No** otherwise: most is fixed
  overhead or repeated checks. Judged on the fully typed program at sizes 4 and 16; size 1, the table and the ODE stand beside it.
  - *Plain Julia's fixed cost:* vanilla's build of a program that prints one line (`hello0`), measured in the same job.
  - *The rebuild:* the whole build less the work on reusable code. The edit is in the program, not in a package.
- **The programs** (`p2/gen.py`): a package of 1, 4 or 16 blocks, each with its own types (text parsed into records, a trait with two members, a
  time step, a `Dict`, a sort, a report), and a program that adds a member of its own per block and calls the package's generic code at its own
  type. Fully typed: both in `@enforce_fully_typed`, every entry passes the bounds check with the engine on (`p2/check.jl`; at each size 15 % of
  the entries pass and rest on what only a program's build answers). `plain*.jl` is the same program with no library and a `Union` where the
  typed one has a trait.
- **The owner of a compiled instance:** the most downstream module among its method's and those its types name. Reusable: not the program's.
  Counted twice: by the types alone, and by what a build of the package's own entries, without the program, compiles too.
- **By phase:** the process sampled from outside (`perf`), each sample given to a phase by its stack; inference and optimization per instance from the
  times Julia keeps on its code; code generation and LLVM shared out by each instance's machine code size.
- **What the limits leave out:** the speed lost where a call to code compiled beforehand cannot be inlined, the time to find, check and link that
  code, and the cost of compiling it once.
