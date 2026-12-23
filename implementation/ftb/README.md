# ftb: could fully typed code change a build's time?

**In short.** A trimmed build spent most of its time compiling Julia's compiler and the library's checks for itself; fixed (E-951, E-952), hello with
the library goes from 92 s to 18 s. With that gone, **the answer to the question is no, by the criterion below**: at sizes 4 and 16 the reusable
code is 34 % and 21 % of a build beyond plain Julia's fixed cost, and reuse alone makes a rebuild 1.4 and 1.2 times faster. The largest part is the
check of the program's own modules, made again at each build. Without that repeat and with reuse and no inference, the limit is 2.4 and 4.2 times.

Heads: julia `ftb2` 989ee30f56 (next 5e7c0bb4a8 merged), TraitWorld `ftb` 5987069 (on fb7d288). Vanilla is v1.13.2. The measurements E-949 to E-953 are
on the heads they name, 88aecd1552 and 4788f98 for the fix; the repair after the review and its numbers: "The repair", below.

## Where the time went before (E-949)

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
   through `typeinf_ext_toplevel(methods, worlds, ...)`. For the first, no check or build is in progress until it returns.
3. **The mark:** one bit in the code's flags, "for a build's output", a second bit of the policy (plain or by facts) every lookup already names.
4. **Neither is taken for the other:** each lookup of code to run asks for a policy without the bit, so it passes over the output's code (one compiled
   to a constant too); the output's cache asks with the bit, so it passes over a session's. Reservations in the engine are per policy, so also per kind.
5. **A session's code is no longer ended by the output's lookups.** Both kinds lie side by side in a method instance's cache.
6. **The image:** where an instance has code of the output, the trimmed image's writer leaves out the session's; it clears the bit, as it clears all but three.
7. **What would show it wrong:** the 29 s stay; a program that needs one method in both roles prints a wrong value or runs the other kind's code
   (gate n246, both orders); a trimmed program's output differs or has errors; n123 or n124 fail; the oracles find a new failure.

## The fix, and what it changed (E-951, E-952)

- **Built as designed above.** In Julia 11 files, +131/-72. One simplification beyond the design: the compiler no longer ends a session's code, so the
  rule and the table for that are gone.
- **Gate n246** (`logs/n246-unfixed.log`, `logs/n246-fixed.log`): one method needed by the build's process and by the output, in three orders. Before,
  the process ran the output's code in each order, with a longest compilation of 28.4 to 29.1 s; after, each role has code of its own and the
  longest is 0.9 s. n123, n124 and the other gates that build trimmed programs pass.
- **The hooks' part (GT-43), measured again before anything was built for it.** Its member checks (18 s) were the same cause and are gone. Its rule 10 part
  stayed (25.7 of 26 s in the build's script). It was compile time of the check itself, for methods it then did not need to judge:
  - The build's script replaces methods of Base. Each replacement asked rule 10's check, and ended its code, so it was compiled nine times.
  - *The rule:* a build judges a definition as a session does. A session does not judge a method evaluated into Base; the library took a
    trimmed build for a package's precompile, whose author sees every report. Now it asks as a session does (`_author_sees`).
  - The check after a definition is in the library's image. The first method of a declared function of Base's at the prompt goes from 1.72 s to 0.25 s.
    The library's image grows from 10.2 to 12.1 MB.
  - **Gate n247** (`logs/n247.log`): a program's `show` that returns an `Int` is reported once by the session and by the build, in the same words; a
    program with no such method compiles nothing of the check.

| The object, s (three runs each, one image thread) | before | the compiler's fix | and the library's |
|---|---|---|---|
| hello, no library | 54.1, 54.0, 54.4 | 11.3, 11.4, 11.3 | 10.9, 10.3, 10.9 |
| hello | 90.7, 93.2, 91.7 | 45.3, 43.2, 42.6 | 17.6, 17.6, 17.5 |
| table | 95.3, 92.7, 95.6 | 45.0, 45.8, 46.0 | 19.7, 20.9, 20.8 |
| report | 99.1, 98.3, 100.3 | 51.0, 50.4, 51.0 | 25.9, 25.9, 26.0 |
| plot | 98.0, 95.9, 100.4 | 49.4, 51.1, 48.3 | 24.1, 24.3, 24.1 |
| ODE | 102.4, 104.3, 106.8 | 51.6, 52.3, 53.2 | 27.3, 25.8, 29.2 |

`measure.sh`; the first two columns side by side (`logs/before-after.log`, load 85), the third with vanilla's hello, 5.1 s three times
(`logs/after-lib.log`, `logs/vanilla.log`, load 62), all on csp14c25. The first column's library is fb7d288.

- **What is still compiled again** in hello without the library: 47 methods, 1.4 s (`logs/after-hello0.trace`; 621 methods and 38.4 s before).
- **What is left of hello against vanilla** (5.7 and 11.7 s sampled, `logs/p2-main/`): LLVM 2.0 s, inference and optimization 3.1 s, writing the files 0.6 s. The
  output holds 800 instances where vanilla's holds 282, and 354 kB of machine code where vanilla's holds 186 kB.
- **Julia's own build:** 888 s (939 s before; one build each, at different loads); `sys.so` 229.1 MB (229.3 MB).

## The repair: a check's rules are its task's (findings 643, 644, 646)

The review (`../ftb-review/REVIEW.md`, branch `ftb-review`) kept the rule and the flag bit, and found the switch wrong. The check or build in progress was
one global of the process. Each compile set it to `nothing` and put it back, so a check on one thread answered by a session's rules while another thread compiled.

- **What it is now:** a field of the task, `closed_active`, a typed field of `Task`, so both collectors mark it by the type's layout. `nothing` in a new task.
  - `jl_type_infer_policy` sets it aside at `SOURCE_MODE_ABI`, and restores it with the membership world on every way out. The Julia side has no `try` for it.
  - `closed_check`, `check_bounds` and `compile_and_emit_native` set it, and restore it first on their way out. The global is gone.
  - Nothing in the code speaks against the field. It is not in the exception handlers' state, as the membership world is: each setter restores it itself.
- **How the rules travel:** they do not. A task that inference starts has none in progress, and its code is a session's. `race/who.jl` counts, at each instance
  inference takes, the task, what it has in progress and whose code is asked for (`logs/race/who-*.log`):
  - *A build:* the output's code is asked for by one task on one thread, 9007 times (hello), 12691 (table), and by no other; every other request is a session's.
    Julia waits until no task runs before it compiles an output, so other threads compile beside it only where a generator of the output starts them.
    `race/who_app.jl` does that: 4000 instances compiled on other threads, all a session's, and the build stays in progress.
  - *A check:* `fully_typed`, 31356 requests, all by the task of the check, none by a task without it. `check_bounds`, whose code has
    an owner of its own: 24913, all by its one task, with the check in progress.
- **Gate n254** (`race/{steps,accept,bounds}.jl`; three runs each, `logs/race/{before,after}.log`):

| | 88aecd1552 | 43a229c634 |
|---|---|---|
| the interleaving made certain: errors where alone there are none; in progress after both | 1; the finished check | 0; nothing |
| `fully_typed`, refused alone: accepted beside another thread's compiles | 199 of 1887 | 0 of 2079 |
| `check_bounds`, three entries, two right: right code refused beside them | 7714 of 8241 | 0 of 6139 |

- **646:** `record_code_of` compares the kind of code with what the task compiles; `record_code_at_policy` takes a session's code only.
- **645, recorded, not changed:** what the build's process asks of inference itself while the output is compiled (`Base.infer_return_type`, `return_type`, a check
  instance's interpreter) is still answered by the build's rules, as before this stage.
- **The layout:** the field has offset 144 in C and in `Task`; the image writer refuses tasks. The hidden fields after it moved by 8 bytes; code reads them by `offsetof`.
- **Old probes that read the global** (`fc1-review/p12_semiunion.jl`, `b5/onepass.jl`, `fta2/BoundsProbe.jl`, `fta3a-review/{nest,probes}.jl`) no longer run on this Julia.

The object, s, three runs each, one image thread, csp14c12 at load 15 to 26, julia 43a229c634 (`logs/repair.log`): hello without the library 10.7, 10.7, 10.7; hello 17.2, 17.1,
17.1; table 20.1, 20.4, 20.1; report 25.4, 25.4, 25.6; plot 23.8, 23.9, 23.8; ODE 26.0, 26.0, 26.1. Julia's own build: 879 s.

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

## The answer (E-953)

`p2/campaign.sh main`, csp14c25, load 59 to 64, three timed runs, one sampled and one listed per program; the medians. `logs/p2-main/`: `results.txt`,
`*.phases`, `*.owners`, `limits.txt` (from `p2/limits.py`). F, vanilla's hello, is 5.7 s.

| Program | the object, s | check of its own modules, s | output: inference and optimization, s | output: code generation and LLVM, s | reusable work, of the build beyond F |
|---|---|---|---|---|---|
| fully typed, 1 | 28.4 | 8.3 | 4.6 | 5.1 | 9.6 s, 42 % |
| fully typed, 4 | 35.7 | 13.9 | 5.1 | 5.6 | 10.3 s, 34 % |
| fully typed, 16 | 63.4 | 37.7 | 6.7 | 6.8 | 12.4 s, 21 % |
| its plain twin, 16, on this Julia | 21.4 | - | 7.1 | 8.1 | 11.0 s, 70 % |
| its plain twin, 16, on vanilla | 12.4 | - | 1.2 | 6.2 | 5.6 s, 83 % |
| table | 22.7 | - | 5.2 | 5.9 | 11.0 s, 65 % |
| ODE | 29.4 | - | 8.1 | 7.3 | 15.1 s, 64 % |

| Upper limit: a rebuild after a one-line edit | size 1 | size 4 | size 16 | table | ODE |
|---|---|---|---|---|---|
| (i) compiled code reused per package | 1.5x | 1.4x | 1.2x | 1.9x | 2.1x |
| (ii) no second check of a module that did not change | 1.0x | 1.4x | 2.3x | 1.0x | 1.0x |
| (iii) nothing inferred again | 1.2x | 1.2x | 1.1x | 1.3x | 1.4x |
| all three | 1.5x | 2.4x | 4.2x | 1.9x | 2.1x |

- **Both conditions fail at sizes 4 and 16.** The answer is no. The share falls with size, because the check of the program's modules grows faster (about
  2.4 s a module) than the code compiled for it.
- **Nearly all of the code is reusable.** At size 16, 93 % of the machine code is at types known without the program, and 89 % is compiled the same by a build
  of the package's entries alone; Base's code is 67 % of it. The saving is small because that code costs only 12 s of the 63 s.
- **The verifier is no second check worth removing:** at most 0.05 s in every program. (ii) is all the check at each `module ... end`.
- **This is where fully typed code changes a build today, for the worse:** the plain twin of size 16 builds in a third of the time on the same Julia.
- **What the three limits together say:** four times at size 16 needs the check's repeat gone first; reuse is worth having after that, not before.
- **How each share was obtained:** phases by sampling; the owners' shares by Julia's own inference time per instance and by bytes of machine code; the check
  as the time to the script's end, less that of the program without modules of its own.
- **Not in the limits:** see the criterion's last bullet. Also: garbage collection (4.1 s at size 16) is given to no owner; the link of the object is not
  timed; the sampled run is one per program; the table's and the ODE's percentages count work that vanilla's fixed cost holds too.
- **The programs are synthetic:** blocks of one kind, a program about a quarter of its package's size. A program with more code of its own reuses less.

## The checks

On julia 43a229c634 (next merged), TraitWorld 5987069, experiments 712fa264. 989ee30f56 differs from it by one annotation in a header, which the compiler sees as a space.
- **Oracles** (`../oracle-runs/ftb-repair/`): no unexpected failure. Gates 243 pass and n75 (289) fails; corpus 259 of 317 and 58 known; the four trimmed builds 0 errors, outputs and
  PNGs equal to a session's.
- **The GC-root check:** 0 findings in the six C files that this stage or t561 changed, and in `engine.cpp`. `codegen.cpp`, which Julia's Makefile leaves out, has 108, the same on `next`
  (`logs/race/roots-cpp.log`). The oracle's own runs were empty before (finding 648);
  repaired, on 989ee30f56: 6 files, 0 findings, 207 s (`../oracle-runs/ftb-repair-sagc/`).
- **The bounds engine on:** the corpus 299 of 317, the standing test `VERDICT: PASS`, 419 of 432 cases the same (`../ne10/logs/{rows,table}-ftb-repair.log`).
- **Random programs** (`logs/random/repair-*.log`): types and tasks 0 wrong; memberships 13 of 14 seeds right (616); dispatch 0 errors in 17 of 18 processes, one ends in a segmentation
  fault, at seeds 171 to 180 (617).
- **Not checked:** the MMTk collector (not built); 32-bit; a build with more than one task that infers its output, which Julia has not.

## Findings

- **611, resolved:** every trimmed build compiled Julia's compiler for itself, since the build's mode was given to code the process runs. Finding 610's open part (18 to 24 s
  on 2026-12-06, 45 s before this stage) probably has the same cause; no old build was run.
- **612, fixed here:** a trimmed build judged by rule 10 the methods of Base its own script replaces: 25 s of compilation in every build with the library.
- **613, fixed here:** the first method of a declared function of Base's at the prompt compiled rule 10's check (1.4 s): it was not in the library's image.
- **614, open:** the bounds check does not pass the plan's own example of generic code, `mapcells(f::Callable{Tuple{T},S}, ::Type{S}, v::Vector{T})::Vector{S} where {T,S}`: "not
  yet" at `Vector{S}(undef, n)`, `v[i]`, the call of `f` and the result. The programs here use a variable bounded by a trait instead.
- **615, open:** a build checks each of the program's modules again, about 2.4 s a module. In size 16, `_package_check_at_end` is compiled 16 times, once per module, 11.4 s
  (`logs/prog16.trace`): each module ends the check's own code. The rule that ends it was not looked for.
- **616, open, on the base too:** m510's random memberships, seed 3 with 60 steps: a caller compiled before a membership still raises `MethodError` where a new one
  returns `(1, Vector{H2})`. 21 wrong answers, on 09a15b530a with the base library and here alike (`logs/random/base-with-base-library.log`).
- **617, open, on the base too:** m368's random dispatch, seeds 171 to 180 in one process: a segmentation fault in 5 of 6 runs on 09a15b530a (with either library) and 3 of 6 here; each seed alone does
  not crash, and seed 175 raises an error. The cause was not looked for.
- **618, open:** the object of a program with checked modules of its own is large: 53.2 MB at size 16, against 15.4 MB for the program that only calls the package. The machine code is
  0.6 MB in both. Probably the check's data in the image; not looked for.

- **643, 644, 646, resolved; 645, recorded:** "The repair".
- **648, resolved here:** the oracle for GC roots checked nothing where the workspace's root is a directory of symlinks: `w163/sagc.sh` compared logical paths with `make`'s physical ones, ran no
  analyzer, and reported "0 findings" in 1 s. So for `s550`, `merge-t561-r` and `ftb`. It takes physical paths now, and fails where it has no command. Run on `next` 5e7c0bb4a8, it
  finds one place (649).
- **649, resolved here:** `jl_absence_held_since` (`gf.c`, t561) keeps the type of `Core.implements` across a lock, which the check cannot see is rooted. It is, by a global: no fault.
  The function's declaration says so now.

## Rule choices (mine)

- In a trimmed build a plain module's method is reported by rule 10 where a session would report it: the program's own (`Main`), no other. Before, every method defined in the build's
  process was judged, Base's replaced ones too; a replacement that broke Base's declaration would now be seen only by the build's own rules.
