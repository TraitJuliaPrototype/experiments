# The review of FT-A3 (b), with S3 and S4: its probes (E-602, E-603)

The probes of [the Opus review of FT-A3 step (b)](../../../../writeup/reviews/2026-12-19-fta3b.md) (design repository,
branch `fta3b-review`). One Opus agent, no further agent. The stage's trees are read and run, never built or changed:
julia `wt/fta3b-julia` (`fta3b` 2f63aac852, built 03:30 to 03:44 on 2026-12-19), TraitWorld `wt/fta3b-tw` (`fta3b`
59fb616), the stage's environments (`../fta3b/env-demo`) and, for step (a)'s library, `wt/fta3a-exp/.../fta3a/env-demo`
(TraitWorld a1892da, TraitDifferentialEquations 21797a5). Depots: `wt/fta3b-review-depot` and directories under it, other
depots read after it.

## How to run

From the workspace root, on a compute node (`tools-local/onnode.sh`, QoS standby):

```
tools-local/onnode.sh -c 8 -t 1:00:00 -- bash <this>/p292.sh <label> julia-next wt/fta3a-julia wt/fta3a-julia-s wt/fta3b-julia
tools-local/onnode.sh -c 8 -t 1:00:00 -- bash <this>/p292b.sh <label> <julia tree> <n>
tools-local/onnode.sh -c 8 -t 1:00:00 -- bash <this>/p292c.sh <label>
tools-local/onnode.sh -c 4 -t 0:30:00 -- bash -c 'source env.sh; wt/fta3b-julia/julia --startup-file=no <this>/p599.jl'
tools-local/onnode.sh -c 4 -t 0:20:00 -- bash -c 'source env.sh; wt/fta3b-julia/julia --startup-file=no --project=wt/fta3b-tw <this>/prt12b.jl'
tools-local/onnode.sh -c 8 -t 1:30:00 -- bash <this>/mbuilds.sh <label>
wt/fta3b-julia/julia --startup-file=no <this>/ppolicy.jl          # seconds
```

Each writes `logs/<probe>-<label>.log` (or `.out`).

## E-602: open issue 292, the check's limited frame, across builds (`p292*.sh`, `p292pad.jl`)

`p292pad.jl` is the stage's `../fta3b/debug/n74pad.jl` unchanged: the program check of gate n74's ODE program with
callbacks (`experiments/implementation/w158/port/apps/ode_cb.jl`), the verifier's "no method" faults counted, the record
on (`every`) or off (`REC=none`). The stage found 2 faults (`convert(::Type{Union{Nothing, Tsit5Steps{Float64}}}, …)`,
below `setproperty!(::Dynamic{StepView}, :u_modified, ::Bool)`'s limited frame) on its builds of 0b58fe1504 and
7a4553cdfb, 0 on `next` 61c6ba31b3.

| Run | Julia build | Library | Record on; off | Log |
|---|---|---|---|---|
| `p292 r1` | `julia-next` 61c6ba31b3 (built 2026-12-19 00:45) | step (a)'s | 0; 0 | `logs/p292-r1.log` |
| `p292 r1` | `wt/fta3a-julia` 61c6ba31b3 (another build of the same commit, 2026-12-18 21:18) | step (a)'s | 0; 0 | the same |
| `p292 r1` | `wt/fta3a-julia-s` 61c6ba31b3 (a third build) | step (a)'s | 0; 0 | the same |
| `p292 r1` | `wt/fta3b-julia` **2f63aac852** (the stage's head) | step (a)'s | **0; 0** | the same |
| `p292c r1` | `wt/fta3b-julia` 2f63aac852 | **the stage's** (59fb616, `wt/fta3b-tde`) | **0; 0** | `logs/p292c-r1.log` |
| `p292b next` | `julia-next`, 6 fresh depots (each precompiles the library anew: new module build ids) | step (a)'s | 0; 0 in 6 of 6 | `logs/p292b-next.log` |
| `p292b stage` | `wt/fta3b-julia` 2f63aac852, 6 fresh depots | step (a)'s | 0; 0 in 6 of 6 | `logs/p292b-stage.log` |

- The stage's own head, built again after the runs that found the limit, does not limit the frame: with the record on
  or off, with either library, with 7 sets of package images.
- The commits between the build that limited (7a4553cdfb: `../fta3b/logs/debug-n74rec-b2.log`, 2 faults with the record
  off) and this one (85af4bf40d, 2f63aac852) change `is_edge_only` and `record_origin` alone, which run only where a
  record is written or read (`Compiler/src/callrecord.jl`; `recordshadow.jl` with the shadow on). With the record off the
  two builds run the same code, and infer differently.
- **So the limit is a property of a build, not of the stage's source.** What in a build decides it is not located: a
  candidate is an order that depends on hashes the build fixes (the type hashes of a module's types come from the module's
  build id, which is new at each build of Base). The package images' build ids (6 of 6, 6 of 6) do not change it.

## E-603: the review's other probes

**`prt12b.jl`: what the session's code does at T-202's call** (`logs/prt12b-r1.log`). Gate n110's program `RT12b` calls
`g(x)` at `x::Any`; `g` has methods at `Int` and `Float64`. The session's code of `main` (both policies; the session keeps
no tree, so the code is made again by `code_typed` at the code's own policy): `isa Float64`, `isa Int64`, and
`Core.throw_methoderror(g, x)` in the rest. **No call is left to dispatch:** Julia's inliner, where every match is a case
and the matches do not cover the call (`Compiler/src/ssair/inlining.jl`, `!fully_covered`), puts Julia's `MethodError` in
the rest. The same for a plain module. The code instance's `nodyncall` is cleared nonetheless, and `fully_typed` reports
`g(::Any)` as "a call a build resolves [that] is dispatched when it runs in a session". The stage's own
`../fta3b/logs/debug-copyto-next.log` shows the same pattern at Base's `memoryref` in `_copyto_impl!` (R1's 12 lines).

**`p599.jl`: the marking and what was inferred first** (`logs/p599-r1.log`). E-599 asks "settled below" after the check;
the marking is written during it, where a target with no code is "not known". `Dict`'s check has one target with no code
(`print(::IOContext{IOBuffer}, ::Int64)`). Checked with that instance as an entry before `dict`: 0 of 1,177 records'
marking differ. No order dependence found in the marking; the case is one.

**`ppolicy.jl`: the policy a session reaches a plain callee at** (`logs/ppolicy-r1.log`). Base's `first`, `+`, `sum` and
a user's plain function: method policy 0 (plain), compiled plain where code by facts reaches them. `fully_typed`'s query
makes its on-demand records by facts (`_SessionRecords`, `call_record_on_demand(mi, world, true)`).

**`mbuilds.sh`: the four trimmed builds on the stage's head** (`logs/m-builds-r1.log`, `logs/build/`). The stage's
`../fta3b/m-builds.sh` with a depot of the review's own and its logs here, on julia 2f63aac852 and TraitWorld 59fb616
(the merge candidate's run was on 85af4bf40d): table, report, plot, ode **0 errors each**, every binary's output equal
to the session's, PNGs equal.

## Results (dated)

| Date | Probe | Result |
|---|---|---|
| 2026-12-19 | E-602 | the frame not limited on 4 builds (3 of `next`, the stage's head) and 12 fresh package images; the stage's two earlier builds limited it with the record off: the build's, not the source's |
| 2026-12-19 | E-603 | RT12b's `g(::Any)` compiled as a split with `MethodError` in the rest, counted as a call left to dispatch; the marking unchanged by an entry inferred first (0 of 1,177); plain callees plain in a session; the four trimmed builds 0 errors on 2f63aac852 |
