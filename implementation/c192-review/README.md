# The review of stage c192 (E-617, E-618)

The Opus review of the fix of compiler C-192 and C-193 (julia `c192` 6e824067fa against `next` 9f91f7c2b1; experiments
`c192` 65d9c3fe; design `c192-writeup` 7742674). The review itself: `writeup/reviews/2026-12-19-c192.md` (design
repository, branch `c192-review`). Two questions:
- **E-617:** does the fix close every path where an inlined body's value reaches a split's join unchecked, and what else
  does it change? Probes r1 to r7.
- **E-618:** open issue 302: which statement of `Compiler/inference` makes the memory grow, and why? The probes in
  `i302/`.

All runs on compute nodes (`tools-local/onnode.sh`, QoS `standby`), one thread, one run each unless stated; the
review's depot `wt/c192-review-depot` in front of the stage's depots (read only) and the workspace's; TraitWorld
`unified` 929d206, TraitDifferentialEquations 21797a5.

## How to run

From the workspace root:

    tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash experiments/implementation/c192-review/run.sh r1_session.jl next:julia-next fix:wt/c192-julia
    tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash experiments/implementation/c192-review/run.sh r2_check.jl next:julia-next fix:wt/c192-julia
    PROJ=none tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash experiments/implementation/c192-review/run.sh r3_build_nest.jl next:julia-next fix:wt/c192-julia
    APP=ode tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash experiments/implementation/c192-review/r4.sh next1:julia-next fix1:wt/c192-julia
    R5_PATTERN=… tools-local/onnode.sh -c 4 -m 24G -t 0:20:00 -- bash experiments/implementation/c192-review/r5.sh next:julia-next fix:wt/c192-julia
    tools-local/onnode.sh -c 4 -m 24G -t 0:20:00 -- bash experiments/implementation/c192-review/r6.sh fix:wt/c192-julia
    julia --startup-file=no experiments/implementation/c192-review/r7_plain_io.jl <out>          (per tree)
    tools-local/onnode.sh -c 2 -m 16G -t 0:40:00 -- bash experiments/implementation/c192-review/i302/stmtwise.sh next julia-next
    tools-local/onnode.sh -c 2 -m 12G -t 0:20:00 -- bash experiments/implementation/c192-review/i302/pkg.sh vanilla:julia-vanilla next:julia-next
    julia --startup-file=no experiments/implementation/c192-review/i302/tt2.jl 4 8 16 32 64     (per tree, on a node)

(The worktree's paths: `wt/c192-review-exp/implementation/c192-review/`. The scripts find the workspace root by
`env.sh`.)

## E-617: the fix

| Probe | What | `next` 9f91f7c2b1 | The fix 6e824067fa |
|---|---|---|---|
| r1 (e) | a session; a constant's frame inlined with two returns (`k == 1 ? (s > 0 ? 1 : 2.0) : "x"`, `k` constant) under `::Float64` | φ `(1, 2.0) :: Float64`, no check; returns `2.0` where Julia returns `1` | φ `:: Union{Float64, Int64}`, `typeassert`: `TypeError` |
| r1 (f) | two returns and a `throw` on a third path | φ `:: Float64`; returns `0.0` where Julia returns `1` | `TypeError` |
| r1 (g) | two returns within the declared result (`1`, `2.0` under `::Real`) | φ `:: Real`, values right | φ `:: Union{Float64, Int64}`, no check added |
| r1 (h) | an argument returned on one path (`s::Int` or `2.0`) | returns `2.0` where Julia returns `3` | `TypeError` |
| r1 (i) | a nested operation (not a leaf: the branch through its pointer) | `TypeError` | `TypeError` |
| r1 (j) | plain code at `IO` (`flush` of a stream past the candidates) | Julia's value | the same code and value |
| r2 `Nest2` | the build's check: `write(::Outer)` calls `write(::IO)` at a field on one path, `"three"` on the other; `write(::Inner)` returns `"one"` or `1` | names `Outer` only; 8 φ lines join a `String` under `Int64` | names both asserted; no φ site outside Base |
| r2 `Thr2` | the build's check: two returns and a throw | names nothing; φ joins `"one"` under `Int64` | names it asserted |
| r2 `Trt2` | the build's check: a trait's nested operations (`outop2` returns `inop2`'s result or `3.0` under `::Float64`) | names nothing; φ `:: Float64` joins a `Real` | names `outop2` asserted; `_declared_wider` |
| r2 `NoSig2` | a function known only as `Callable` (no signature) | nothing to assert | the same |
| r3 | `prog/nest.jl` (r2's `Nest2`) as a trimmed binary (gate n118's driver) | the verifier names `Outer` only; with one argument the binary prints `write returned 5378624 (Int64)` (a `String` read as an `Int64`) where the session returns `"one"` | the verifier names both; the binary raises the announced `TypeError` with one and with two arguments; with none, the session's output |
| r7 | 30 calls of Base's functions at a value typed `IO`, a session's optimized code | — | identical to `next`, line for line |

**Why the values are wrong on `next`:** codegen emits `undef` for a φ's incoming value whose type is not the φ's
(`src/codegen.cpp`, the φ's incoming values: `emit_isa_and_defined`, then `undef_value_for_type`). The `2.0`, `0.0` and
`5378624` are whatever the register held, not a conversion.

**What else the fix changes (r4, r5):** the build's check of each demonstrator program, its codes listed with their
statement counts and φ types (`r4_codes.jl`), on both trees:
- table, report, plot: the lists are identical on `next` and the fix;
- the ODE program: 9,614 codes on `next`, 9,588 on the fix, the same in two runs on each tree (`logs/r4-ode-*.codes.gz`).
  13 instances differ, all callers of the box forwarder `setproperty!(::Dynamic{StepView{…}}, ::Symbol, ::Bool)`: on
  the fix they inline it (`_sync_out!` 5 statements to 31: a split over `Tsit5Integrator` and `Rodas5Integrator`, each
  `setfield!`, else `MethodError`; `logs/r5-*.codes`). 30 instances go (the forwarder's instance, `string(::Symbol,
  ::String, ::Any)` and its kin, `_declared_const(::Dynamic, ::Symbol)`), 3 come. No φ's type differs in the codes both
  trees have (`logs/r4-ode-diff.txt`).
- So no φ that the fix retypes exists in the four checks: no C-192 site there, without the scan's classes.

**Open issue 301 (r6):** `hasintersect(Nothing, CSVColumn)` is `false`, `may_intersect(Nothing, CSVColumn)` is `true`;
the φ's one use is the store into `t.cols` (`memoryrefset!`), on the path past the throw. That is `adce_pass!`'s
narrowing of a φ whose uses are π nodes, which drops an incoming value that cannot meet the narrowed type: on `next` the
drop asks `may_intersect` (julia f708a0171a), so `nothing` stays while the φ is narrowed to `CSVColumn`.

## E-618: open issue 302

| Probe | `next` 9f91f7c2b1 | the fix 6e824067fa | vanilla 45b6d15e34 |
|---|---|---|---|
| `Compiler/test/inference.jl`, one top-level statement at a time (`stmtwise.jl`), a 10 GB watchdog | every statement through line 6613 in 90 s, at 773 MB; at line 6620 (`typeinf_ext_toplevel` of JuliaLang/julia#57873's `tt57873`) the resident set grows to 10.2 GB and is killed at 308 s | (not run statement-wise: the stage's whole-file runs are killed alike) | the whole file in 66 s, 588 MB; line 6620 4.7 s; 1,846 pass, 10 broken |
| `tt2.jl`: the same recursion stopped at a tuple of length K, `typeinf_ext_toplevel`, K = 4, 8, 16, 32, 64 | 6, 14, 30, 62, 126 instances; longest tuple K; signature depths `[2]` | the same | 4 instances, longest tuple 3, whatever K |
| `pkg.sh`: a package whose `precompile` reaches `tt57873`, its image written | killed at 150 s, no image written | killed at 150 s, no image written | 0.6 s, the image written (`compiled/v1.13/PkgTT.ji`, `.so`) |

**The cause:** `collectinvokes!` (`Compiler/src/typeinfer.jl`) follows an invoke that names a method instance, and
bounds it by `MAX_NAMED_INSTANCES` distinct signature depths per method (julia 7313196285, Julia's changes row 265).
A recursion that grows a tuple's length names a new instance at each step at the same depth (2), so the bound never
applies. `compile!` follows named instances for every native output (`instances = true`): the package image, the system
image, the trimmed build. julia 42681be784 had bounded the instances by count, for this test's hang.

## Logs

`logs/`: `r1_session-*.log`, `r2_check-*.log`, `r3_build_nest-*.log`, `r4-<app>-<label>.log` and `.codes.gz`,
`r4-ode-diff.txt` (the lines of the ODE lists that differ, next1 `<` and fix1 `>`; the ODE runs' logs name the lists
by their first names, `r4-<label>.codes`), `r5-*.codes`, `r6-fix.log`, `r7-*.code`, `r7.log`; `i302-next.log` (and `.rss`, the watchdog),
`i302-vanilla.log`, `i302-tt2.log` (vanilla and `next`), `i302-tt2-fix.log` (the fix, with its `pkg.sh` run),
`i302-pkg-*.log`. The `*.job` files are the jobs' own output. (A first probe watched the unbounded recursion from a
second thread; it never printed, since the event loop runs on the main thread, busy in inference: `tt2.jl` replaced
it, and it is not kept.)

## The runs

| Date | Run | Build | Result |
|---|---|---|---|
| 2026-12-19 | r1 to r3, r7 | `next` 9f91f7c2b1, the fix 6e824067fa, vanilla (r7) | the table above |
| 2026-12-19 | r4 (ode twice per tree; table, report, plot), r5, r6 | both | the ODE check's code differs by the fix; the others identical; 301's pass |
| 2026-12-19 | i302 | `next`, the fix, vanilla | the statement, the cause, the package image |
