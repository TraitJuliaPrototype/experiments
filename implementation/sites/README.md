# sites (E-1004): what REPL's load ends, the call site's cache, a function that is only passed on

Finding 1044 repaired; 1048 decided, by a rule in place of the memo; 1045 measured and not built; 1047 and 1040 explained.

**Builds.** `base`: julia c45688476e (`wt/cycle-julia`, read only). The stage: branch `sites` of julia, **52cd2771f3**. TraitWorld a73e8a0 is not changed. v1.13.2: `julia-vanilla`. A log's first line names its build. `all` is `--compile-by-facts=all`; "product" is without it. The machine was shared with two other builders; the load is in each log.

# What decides

1. **1044.** First: do the ends cost a user anything? Then: REPL's load ends no more of the compiler than v1.13.2's (423), plain Julia's inference is not slower (1 %), and a package with its own interpreter still works.
2. **1048.** The programs where facts mode loses, and plain code in the product setting. Correct: every hit against the lookup, over the gates and the random programs.
3. **1045.** A proxy. Built only if more than one program gains and upstream's session compiles at most 3 % longer.
4. **At hand-in:** the oracles without a new failure; plain code, images and precompilation within 1 %.

# What each part gained

| What | v1.13.2 | `base` | Here | Log |
|---|---|---|---|---|
| **1.** Pieces of the compiler that REPL's load ends | 423 | 1,166 | **27** | `ends.log`, `ends-final2.log` |
| 1. The first completion of an expression in REPL | 1.6 s | 1.70 s | **0.34 s** | `repl-reflect.log`, `repl-reflect-final.log` |
| 1. The first `@code_warntype`; under `all` | 1.9 s | 1.77; 3.37 s | **0.65; 2.23 s** | the same |
| 1. The first use of a package's own interpreter | 12.2–12.4 s | 15.1–16.1 s | **12.9–13.1 s** | the same |
| 1. `using REPL`, instructions; under `all` | 1,179 M | 1,512; 1,559 M | **1,389; 1,429 M** | `start-final2.log` |
| 1. Inference of Base's functions, one round; a new function | 986; 92.7 M | 1,084; 84.7 M | **1,016; 84.4 M** | `infcost-final.log` |
| **2.** `all`: a tree of `Dict`s; `map` over a `Vector{Any}`, 13 programs | 0.62; 5.0 ms | 11.8; 136 ms | **6.7; 69 ms** | `final-sum.log` |
| 2. `all`: `enumerate` over a `Vector{Any}`; a small call on a global vector | 0.35 ms; 0.26 µs | 8.5; 0.55 | **7.0; 0.28** | the same |
| 2. `all`: `ODEProblem`; `init`; `init` alone | 12.6; 1.12; 14.8 µs | 20.5; 2.76; 24.5 | **16.9; 2.00; 20.1** | the same |
| 2. `all`: a short solve in place; scalar; not saving | 42.8; 68; 31.2 µs | 60.4; 110; 49.0 | **56.0; 105; 44.6** | the same |
| 2. Product: short solves; small calls on boxed values | | 1.04–1.09; about 1.15 of v1.13.2 | **1.01–1.04; about 1.12** | the same |
| **3.** Not built. With the proxy, on top of part 2: `ODEProblem`; `init` alone | 12.6; 14.8 µs | | 13.5; 15.7 µs | `both-sum.log` |

Logs without a directory are in `logs/`.

# What holds at hand-in

| What | Wanted | Here | Log |
|---|---|---|---|
| The nine oracles | nothing new against `cmem` | nothing new. Corpus 366 of 484, gates 319 of 321 (n75, n130), lib 28 of 29, suites 2, scan 2, base 2, mbuilds 4 programs with 0 errors, sagc 0; record read 294,622 calls, 624 rows, all known (682 before) | `../oracle-runs/sites/` |
| Gates n346, n347 | fail on `base`, pass | pass (n346 fails on `base` and on v1.13.2) | `gates-sites.log` |
| Plain code, product, 13 programs, instructions | within 1 % | −6.3 to +0.5 % | `plaincount-long.log` (10 programs, 400 calls), `plaincount.log` (`abstract_field`, `dict_any`, `show`) |
| Images sys, sysfacts, sysbase, basecompiler | within 1 % | −1.24, −0.93, −1.29, −2.71 % | `cost.log`, `ls -l` of `usr/lib/julia` |
| Making packages' images, instructions | within 1 % | −4.9 % (the library and ports), −0.5 % (CSV, DataFrames), −4.7 % (the same under `all`) | `cost.log` |
| Their sizes | within 1 % | −0.01, −0.21, −2.29 % | `cost.log` |
| Loads; 300 callers of a split | within 1 % | −0.2, −0.3; −0.2 % | `cost.log` |
| Upstream's session compiles, product | | 858 instances as before; 190.1 → 188.6 G instructions | `sessions-upstream-final.log` |
| The same under `all` | | 971 as before; 110.4 → 109.2 G | the same |
| Recursive random programs, 200 seeds, 4 ways | 0 stale | 0 of 65,104 | `cyc-sites.log` |
| `edge`'s and `drops`' random programs | 0 stale | 0 of 22,152 and 0 of 48,024 (`edge`); 0, ended early 7,543 of 12,000 and 3,304 of 43,200, as on `base` (`drops`) | `random/` |
| Every hit of an entry that is not a leaf's, against the lookup | 0 wrong | 0 of 4.1 thousand million | `verify.log`, `verify-gates.log` |
| A bare start, instructions | | **+1.5 %** (441 → 448 M), the time the same (189, 187 ms) | `start-final2.log` |

- **`record`'s 24 rows that `cmem` has not** are at one instruction of `abstract_call_gf_by_type`, which had 60 rows there and has 36 here. The callee's code is held now, so the row reads "a generic call of `widenconst`", which is known, and not "no code".
- **Julia's own tests** (`logs/stdlib-tests.log`): InteractiveUtils 439 pass. REPL 1 fails of 2,335, `Compiler/invalidation` 3 fail of 109, both the same lines on `base`. `Compiler/AbstractInterpreter` 68 pass.
- **The bare start's +1.5 %** goes with the build of the runtime, not with a rule. The tree with part 2 alone has +2.5 %. The same C with the verifier added, on the same images, has 0. By profile the difference is in `strcmp` and `symbol` of the parser's start; the number of calls of `symbol` is the same (31,882). Why one library runs them longer was not found.

# 1. 1044: the compiler at an interpreter of unknown type

**What the ends cost.** Little. Ordinary inputs at the prompt, upstream's session and the target session compile 2 to 3 small pieces again, about 40 ms, as in v1.13.2 (`repl-reflect.log`, `repl-sessions.log`). It shows in `@code_warntype`, which ran in the session's world, and in a package's own interpreter.

**The cause.** A frame and a queue hold their interpreter without a type. The compiler called on through them, and inference followed: it made the compiler a second time, for `::AbstractInterpreter`, 916 pieces in the image. REPL adds an interpreter with methods of its own, so that code ends, and the compiler's own code that had used it.

**The rule.** Inference does not follow a call at an interpreter of unknown type.
- `at_interp(f)(frame.interp, …)`: `compilerbarrier(:type, f)`. The call is dispatched in any case.
- `@at_interp known f(i, …)`: where the frame's interpreter has the caller's own type, which is nearly every frame, `f` is called as it is. Inference from `typeinf` at a package's interpreter then reaches the compiler that it runs.
- `@code_warntype`, `@code_llvm` and `@code_native` infer in the compiler's world, as `code_typed` does.

**A fault of the first version, found and repaired here.** It had no `@at_interp`. REPL fills its image by `code_typed(typeinf, (REPLInterpreter, InferenceState))`, and inference stopped at the first frame. The image held 5 pieces for REPL's interpreter instead of 506, and the first completion took 8.5 s (`repl-reflect-after.log`). With the macro the image holds 694, more than before, since inference now knows the type: 0.34 s. JET fills its image the same way. Gate n346 asks for it.

**What it costs.** REPL's image holds more of the compiler, yet is smaller than before (31.6 → 27.6 MB; v1.13.2: 26.2). 27 pieces still end; they were not looked at.

# 2. 1048: a call site holds each entry that is cheap to match

**What misses** (`misses.log`). A call site held entries for concrete arguments alone. Under `all` one instance serves many types: `getproperty(x, ::Symbol)`, `getindex(::Tuple, ::Int)`, `fieldindex(::Type, ::Symbol)`, a constructor, `mapreduce(::Function, …)`, a builtin called as a value. Each of these calls went to the cache of all methods.

**The memo** (`memo-sum.log`) kept the answer by the arguments' types. It gains: tree 0.58, `map` 0.54, `enumerate` 0.62, `ODEProblem` 0.87 of the time. In the product setting nothing.

**The rule instead** (af44bc0055).
- An entry without guard signatures is right for each call that its signature matches. That is what the cache of all methods rests on too.
- So the site may hold it, if the match is cheap: each argument is declared as a concrete type, `Any`, `Tuple`, `Type`, `Function` or `Type{X}`; the last may be `Vararg{Any}`.
- The world bounds of the entry end it, as they end a leaf's.
- It gains as much as the memo or more, needs no table of its own and nothing for the collector to mark. The memo, `JULIA_SITE_MEMO` and their marking are gone: 56 lines added, 155 removed.
- It is on in both settings. It gains in the product setting too: a mixed dynamic call takes 289.5 → 282.5 instructions (`dyncall-final2-*.log`; v1.13.2: 245).

**Correct?** `probes/verify.patch` compares each such hit with the lookup.
- 0 wrong over the random programs of `edge`, `drops` and `cycle`, the programs, and the gates.
- Seven gates failed under the verifier. n75 fails on `base` too, and n346 asks for part 1, which that tree has not.
- n302 and n303 failed through the verifier itself. It formed `Type{X}` for the call `svec(X)` in `@trait X`, between the type's birth and the opening of its set, and that type kept that X is no set (`probes/verify.patch` says so; it skips builtins now, and both pass). I found no path of Julia's own that forms the type there.
- n275 waits 120 s for a prompt; with 1,500 s it passes, 16.2 million hits, 0 wrong. n259 and n301 are slow under it (it forms a type at each hit) and did not end within 30 minutes; without it they take 3 and 7 and pass (`../oracle-runs/sites/gates.txt`). A killed process writes no count, so their hits are not in the sum.

**`enumerate`** took 4.9 ms on the tree with part 2 alone and 7.0 here, in each of 5 processes. In a program of its own both take the same time and nearly all calls are answered at the site. The slot of a call site follows from its address, so two sites can share one; this was not shown.

# 3. 1045: a function that is only passed on. Not built

The proxy compiles such a function for its own type, under `all` alone (`probes/part3-proxy.diff`).

| What | Part 2 | With the proxy | Log |
|---|---|---|---|
| `ODEProblem` | 17.1 µs | 13.5 | `both-sum.log` |
| `init` alone | 20.1 µs | 15.7 | the same |
| Short solves | | 0.90–0.95 | the same |
| Small calls on boxed values; on a vector | | 0.94–0.97; 0.90 | the same |
| The other cliffs | | nothing | the same |
| Upstream's session, instances | 978 | 997 | `sessions-upstream-both.log`, `-own*.log` |
| Its compile instructions, whole session | 109.1 G | 111.3 G (+2.0 %) | the same |
| Its compile seconds, least of ten; three quiet runs | 12.19; 12.23 | 12.55 (+3.0 %); 12.66 (+3.5 %) | the same |
| Packages' images | 1,585 MB | 1,590 MB | `du` |

- The price is at the limit or over it. The gain is 3.5 to 4.4 µs a call at the start of one package's solver, against about 0.36 s a session.
- Each function of a session gets its own instances of `show`, `map!`, `Ref{Any}`. That is what the design wants less of.
- A method's author gets the gain with one signature, `f::F where {F}`. It helps v1.13.2 too (12.6 → 11.8 µs, `cycle`'s item 5).

# 4. 1047 and 1040

- **1047** (`twice.log`). `all`'s image has 122,891 pieces and 2,545 pairs of the same instance and policy; 471 have machine code twice. In the product image it is 36 of 1,818, in v1.13.2 0 of 1,657. The pairs differ in their first world and their edges: the output of the image infers again and does not find the earlier code. It is 0.4 % of the pieces. Not repaired.
- **1040** (`why1040.log`). The answers that a trimmed build ends are the build's own. The closed check works in rounds; it ends an answer that read a count which grew since, and makes it again. No code of the session ends. It takes 0.3 to 0.6 s of that build.

# What I chose (mine)

- **Neither the memo nor its variable;** the site holds guard-free entries, in both settings.
- **1045 is not built.**
- **A barrier at the call, not a type parameter for the frame.** `InferenceState{I}` would type every call, but it changes the interface that JET and Cthulhu build on, and frames of two interpreters meet in one stack.
- **`@code_warntype` moved to the compiler's world.** It is a small change to a standard library, and it is what `code_typed` does.

# How to run

Each script's first line has its command. All but `probes/` go through `tools-local/onnode.sh`.

- `seed.sh`, `build.sh`, `warm.sh`: a tree and its packages' images.
- `ends.sh`, `repl.sh`, `start.sh`, `infcost.sh` (part 1); `progs.sh`, `misses.sh`, `dyncall.sh`, `verify.sh` (part 2); `sessions.sh` (parts 2 and 3); `twice.sh`, `why1040.sh` (part 4).
- `plaincount.sh`, `cost.sh`, `random.sh`, `cyc.sh`, `gates.sh`, `oracles.sh`: the conditions.
- Logs named `memo-*`, `site1-*`, `both-*` and `own-*` are of trees made for the comparison: the base with the memo, part 2 alone, the proxy with part 2, and the proxy alone.
