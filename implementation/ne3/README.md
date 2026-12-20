# ne3: the bounds check in a precompile process (E-655 to E-657)

Move 2's third stage ([the design](../../../writeup/plans/2026-12-19-fta2-bounds-check.md) §5, branch `ne3-writeup`):
the bounds engine runs at a module's end while a package precompiles, and its own code is compiled into the library's
image. E-654 (`../gt39b/`) found that it could not run there: `install!()` redefined `Compiler.conditional_change` with
`Core.eval`, which a precompile process refuses.

- **julia** `ne3` f5889f50ce (`wt/ne3-julia`, off `next` d5d6167518): `conditional_change(interp, 𝕃ᵢ, currstate, condt,
  then_or_else)` at both branches of `typeinf_local`, its default method the lattice's rule unchanged. The same commit on
  v1.13.2: `up/28-conditional-change-interp` d51f2a991d.
- **TraitWorld** `ne3` (`wt/ne3-tw`, off `ne2` 97924bc): c212763 (the engine overloads the transfer function; no
  `install!`, no `Core.eval` into `Compiler`; the check leaves nothing in the world at a module's end while an image is
  written; the workload, `src/bounds_workload.jl`), 3acafae (the measurement's knob: the check's line under
  `JULIA_TW_PACKAGE_CHECK`, `JULIA_TW_TRACE_COMPILE=1`). The measured head: 3acafae.

## How to run

```
tools-local/onnode.sh -c 4 -m 24G -t 1:30:00 -- bash wt/ne3-exp/implementation/ne3/final.sh <tag>    # gt39.sh heads ne3, then cold.sh
tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash wt/ne3-exp/implementation/ne3/image.sh <tag>    # the library's image with and without the workload
tools-local/onnode.sh -c 4 -m 24G -t 0:30:00 -- bash wt/ne3-exp/implementation/ne3/pctrace.sh <tag>  # what a precompile compiles during the check
tools-local/onnode.sh -c 4 -m 24G -t 0:30:00 -- bash wt/ne3-exp/implementation/ne3/compiled.sh <tag> # the same, in a fresh session
tools-local/onnode.sh -c 4 -t 2:00:00 -m 24G -- bash wt/ne3-exp/implementation/ne3/run.sh <tag> corpus|cores [tablecore odecore]
JT=wt/ne3-julia bash wt/ne3-exp/implementation/ne3/mbuilds.sh <tag>      # inside a job; env_demo with the library at wt/ne3-tw
LIB=wt/ne3-tw DEPOT=wt/ne3-depot-oracles wt/ne3-exp/tools/oracles/oracles.sh wt/ne3-julia <label> base|corpus gates lib
```

- `gt39.sh`: as `../fts3/gt39.sh` (it runs `../fts3/gt39.jl`), two settings, each with a depot of its own
  (`wt/ne3-depot-<setting>`): `heads` = julia-next + TraitWorld `unified` 47e4f2b, plain and the present check; `ne3` =
  the ne3 builds with `JULIA_TW_ENGINE=bounds`, plain and the bounds engine. Warn mode (`JULIA_TW_PACKAGE_CHECK=<module>`).
  Each arm three runs, interleaved, each `Base.compilecache` in a process of its own.
- `cold.sh`: E-654's proxy (`../gt39b/cold.jl`) on the ne3 builds, then `left.jl` (what the check leaves on the package's
  own methods before and after `drop_code!`).
- `image.sh`, `probe.jl`: the library's image with and without the workload (`JULIA_TW_NO_WORKLOAD=1`), each in a
  depot of its own; in a fresh process on each, the invalidations at the library's load, the workload module's verdicts
  and its first call's compile time.
- `pctrace.jl`: one precompile with the bounds engine and `JULIA_TW_TRACE_COMPILE=1` (Julia's `@trace_compile`, switched
  on for the check's duration in the precompile process), summed by function. `compiled.jl`: the same in a session.
- `invload.jl`: what the library's load and then a core's load invalidate, by cause, the compiler's instances among them,
  and which cause ended the instances the check compiles again. `callers.jl`: the backedges of the instances compiled per
  type value.
- `run.sh`: E-650's corpus (`../ne2/corpus.jl`, the must-refuse rows and `../fta2/rows`) and E-651's cores
  (`../ne2/cores.jl`, `env/` with TraitWorld at `wt/ne3-tw`) on the ne3 builds.
- `mbuilds.sh`, `env_demo/`: W-197's trimmed builds (`../w197/mbuilds.sh`) with the library at `wt/ne3-tw`.

## Results, 2026-12-20

One compute node (csp14c01), 4 cores, QoS standby; the node's load 8 to 51 of 128 (each log's header).

### E-655: the precompile, four arms

`grep -h '^E-582\|^precompile\|package check' logs/gt39-*-r1.txt` (r1: one job, heads then ne3). Wall time of
`Base.compilecache`, three runs; image = the package's `.so`.

| core | arm | runs (s) | image | against plain |
|---|---|---|---|---|
| TableCore | plain, heads | 3.1, 3.0, 3.0 | 1.36 MB | 1 |
| TableCore | present check, heads | 10.5, 10.5, 10.4 | 1.63 MB | 3.5x |
| TableCore | plain, ne3 | 2.6, 2.7, 2.6 | 1.30 MB | 1 |
| TableCore | **bounds engine, ne3** | **4.1, 4.1, 4.1** | 1.34 MB | **1.6x (+1.5 s)** |
| ODECore | plain, heads | 6.1, 6.2, 6.2 | 3.77 MB | 1 |
| ODECore | present check, heads | 56.1, 55.8, 56.0 | 5.82 MB | 9.1x |
| ODECore | plain, ne3 | 6.2, 6.2, 6.3 | 3.78 MB | 1 |
| ODECore | **bounds engine, ne3** | **14.9, 14.9, 14.8** | 4.48 MB | **2.4x (+8.6 s)** |

- **The bounds engine runs in a precompile process** (both cores, warn mode: `grep 'refused' logs/gt39-*-ne3-r1.txt`).
- **The check itself, in the precompile process** (the knob's line, `grep '(bounds)' logs/gt39-*-ne3-r1.txt`):
  `TableCore` 1.37 to 1.38 s, of which Julia compiling 1.33 to 1.34 s; `ODECore` 6.87 to 6.90 s, of which compiling 5.24
  to 5.33 s (recompiling 1.14 to 1.18 s). Taking the check's code out at its end (`drop_code!`): 0.04 s and 0.05 s.
- **The expectation of E-654** (plain plus 0.1 to 1.5 s): holds for `TableCore` at its edge (+1.5 s), **not for
  `ODECore`** (+8.6 s). What the precompile still compiles is below (E-656, the trace).
- The bounds arm's image is 3.5 % and 18.6 % larger than plain's (the present check's 20 % and 54 %). After the drop, the
  check leaves the package's method instances at stand-ins (no code): `ODECore` 968 instances against 731 loaded, 223 at
  a stand-in, and no code instance under the check's owners (`logs/left-odecore-r1.txt`: `dropped 1720`).

### The cold split after the fix (E-654's proxy, a fresh session)

`grep -h '^call' logs/cold-*-r1-*.txt` (three processes per core; the runs agree within 0.05 s):

| core | call 1 | of which compiling | call 2 | call 3 | E-654: call 1, compiling, call 2 |
|---|---|---|---|---|---|
| TableCore | 2.78 to 2.79 s | 2.69 to 2.70 s | 0.03 s | 0.01 s | 26.2 to 26.5 s, 26.1 to 26.4 s, 3.6 s |
| ODECore | 15.54 to 15.57 s | 13.52 to 13.54 s (recompiling 3.53 to 3.54 s) | 1.23 to 1.27 s | 0.02 s | 31.2 to 31.4 s, 29.2 to 29.3 s, 9.8 s |

- The second call compiles nothing (`install!`'s invalidation is gone). `ODECore`'s call 2 (1.23 s, no compiling) checks
  again in a new world; call 3 reads the verdict cache.
- **The session is not the precompile process.** In a session the first check reads the build's replacements of Base
  (`_build_base`, nothing while an output is written): their 80 definitions end Julia's inference code, compiled again in
  the check (`logs/compiled-odecore-p1.txt`: `typeinf_local(::NativeInterpreter, …)` 4.2 s, rule 10's hook after a
  definition 1.3 s; `invalidation log`: the overlay's `show(io::IO, x)`). The precompile's own figures are E-655's line above.

### E-656: the library's image with the workload

`logs/image-r1.txt` (`grep 'precompile TraitWorld\|bytes\|first call\|invalidations'`):

| | precompile TraitWorld | `.so` | `.ji` | the workload module's first check, fresh process |
|---|---|---|---|---|
| without the workload | 27.7 s | 19.67 MB | 0.86 MB | 9.76 s, of which compiling 9.69 s |
| with the workload | 41.8 s | 25.44 MB | 0.86 MB | 1.53 s, of which compiling 1.47 s |

- **The library's image grows 5.8 MB (29 %)**; its precompile 14 s; its load 0.27 s against 0.23 s.
- **The paths the workload reaches** (`grep '^  wl_' logs/image-r1.txt`): pass, refused and "not yet" verdicts; the
  module's own function (`own`, `own_split`: the lookup under the bound), a test's branch kept at a stand-in (`wl_test`
  passes only with the fourth transfer function), obligations, rule 14's residuals, declared functions and an
  operation's contract, the library's machinery (`library`), the verdict cache (second call 3.7 ms).
- **At the library's load nothing of the check's code is invalidated** (`of the check's code 0`). But the library's load
  ends 2,130 instances, 2,083 of them `Base.Compiler`'s, with or without the workload (`logs/invload-odecore-p2.txt`:
  `== the library's load`): each method the engine defines for its interpreter (`InferenceParams(::BoundsInterp)` 1,318,
  `cache_owner` 216, `OptimizationParams` 171, `closed_build` 122, …) ends the compiler's instances compiled at
  `::AbstractInterpreter`, and native ones that read an interpreter of abstract type (`finish_cycle(::NativeInterpreter, …)`,
  `finishinfer!(…, ::NativeInterpreter, …)`: `grep 'ended:.*NativeInterpreter'`, 46). [Open issue 322.]
- **At `ODECore`'s load the workload's code is invalidated:** ForwardDiff's `promote_rule` ends 991 instances, 817 of them
  the compiler's, among them 97 of the check's interpreter's code compiled into the library's image
  (`abstract_call_known_impl(::BoundsInterp, …)`, `abstract_call_gf_by_type(::BoundsInterp, …)`, …) and native inference's
  (`awk '/^== ODECore/{f=1} f' logs/invload-odecore-p2.txt | grep -c 'ended:.*BoundsInterp'`). `TableCore`'s load ends
  nothing (`logs/invload-tables-p2.txt`). **This is a stop rule of the stage:** reported, not repaired. [Open issue 323.]

### What a precompile still compiles during the check

`logs/pctrace-*-p1.txt` (TraitWorld c212763 with the knob, one precompile each; the trace's statements summed by function):

- `ODECore`, 403 statements, 4.8 s: Julia's inference `typeinf_local(::NativeInterpreter, …)` 1.55 s, its `handle1`
  closure 0.50 s, `finish_cycle`/`finishinfer!`/`finish_nocycle` 0.1 s (ended at the library's load and at ForwardDiff's,
  above); the check's interpreter's code `typeinf_local(::BoundsInterp, …)` 0.50 s, `abstract_call_gf_by_type` 0.24 s,
  `finish_cycle` 0.06 s, `abstract_call_builtin` 0.06 s (ended at ForwardDiff's load); 136 instances of
  `setindex!(::Dict{Any,Nothing}, ::Nothing, ::Type{X})` 0.81 s and 67 of `get!` with the engine's closure 0.36 s, one per
  type value the check meets (the package's types at stand-ins), reached through a call whose callee has no backedge to a
  caller (`logs/callers-odecore-p2.txt`: no caller outside Base within eight levels).
- `TableCore`, 0.74 s traced: `typeinf_local(::NativeInterpreter, …)` 0.18 s, 15 of the `setindex!` instances 0.11 s.

### E-657: the checks

On julia `ne3` f5889f50ce and TraitWorld `ne3` 3acafae, but n36 and the image on a141563 (the workload through a run-time site).

| check | result | where |
|---|---|---|
| Base's `Compiler/inline`, `Compiler/inference` | 358 4 362 and 1846 10 1856, **as vanilla** 45b6d15e34; `subtype`, `core`, `worlds` as vanilla; `ambiguous` and `detect_ambiguities(Base)` as `next` (KNOWN, open issue 304) | `../oracle-runs/ne3-base/summary.md` |
| the must-refuse corpus, the present engine | **98 of 103**, the five expected failures (N13, N14 T-200; X14 T-193; Y6 C-184; Z9 T-195) | `../oracle-runs/ne3-checks/corpus.counts`, `corpus.fails` |
| the corpus through the bounds engine | 93 of 103 and 2 of 2, not yet 32 and 2: **every row's verdict as E-650** (`../ne2/logs/corpus-r4.log`; the rows' `PASS`/`NOTYET`/`FAIL`/`XFAIL` compared row by row, 104 rows, no difference) | `logs/corpus-r1.log` |
| `TableCore`, `ODECore` through the bounds engine | 11/3/7 and 45/4/79, obligations 286 and 2,442, residuals 11 and 282, faults by kind: **as E-651** | `logs/cores-r1.log` (`grep '^TableCore:\|^ODECore:'`) |
| the gates in force and the stage gates | 169 of 171 pass; **n75 fails** (open issue 289) and **n36 fails** (new: the workload's instances, open issue 323; on a141563 still, `logs/n36-r2.txt`: `site 58 | other 91`) | `../oracle-runs/ne3-checks/gates.txt` |
| the library's 26 test files | **25 of 26**, `declsigs.jl` fails (open issue 309) | `../oracle-runs/ne3-checks/lib.txt` |
| the four trimmed builds | **0 errors** each, **outputs equal**: plot and ode in r1; table in r2; report in r3 (its PNG equal in each run). r1's table and report, and r2's report, differ only by the session's own precompile of the library, printed before its output (`logs/build/m-r2-report.session.out`) | `logs/m-builds-r1.log`, `m-builds-r2.log`, `m-builds-r3.log` |

Julia's static check of GC roots: not run (no `src/*.c` touched).
