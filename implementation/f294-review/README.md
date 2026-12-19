# The Opus review of open issue 294's rule (f294): the probes (E-607)

The review: `writeup/reviews/2026-12-19-f294.md` (design repository, branch `f294-review`). The stage under review:
julia `f294` 5ea522da68 against `next` 2f63aac852; its write-up `implementation/f294/README.md` (experiments `f294`
07792e58). By one Opus agent, no further agent. The registry's E-607.

## How to run

On compute nodes (QoS standby), from the workspace root, each probe on both builds (`JT` = `wt/f294-julia` or
`julia-next`). The depot is the review's (`wt/f294-review-depot`); `EXTRA_DEPOT` names a second depot to read package
images from (the stage's `wt/f294-depot`, read only).

```
H=wt/f294-review-exp/implementation/f294-review
tools-local/onnode.sh -c 4 -t 0:20:00 -- bash $H/run.sh <label> <JT> p1.jl
PROJ=TraitWorld tools-local/onnode.sh -c 4 -t 0:20:00 -- bash $H/run.sh <label> <JT> p2.jl
VERIFY=0 EXTRA_DEPOT=wt/f294-depot PROJ=$H/env-demo tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- \
    bash $H/run.sh <label> <JT> p3.jl $PWD/experiments/implementation/w135/apps/report.jl
tools-local/onnode.sh -c 4 -t 0:20:00 -- bash $H/run.sh <label> <JT> p4.jl $PWD/wt/f294-exp/implementation/f294/logs/keys-f1.tsv 60
tools-local/onnode.sh -c 4 -t 0:15:00 -- bash $H/run.sh <label> <JT> p5.jl
tools-local/onnode.sh -c 4 -t 0:30:00 -- bash $H/gates.sh <label> <JT>
```

`env-demo` is W-134's demo environment (`experiments/implementation/w134/env_demo`) made by `w159/mkenv.py` with the
workspace's trees. Each run writes `logs/<probe>-<label>.log` (labels `f294`, `next`). p3 exits 1 after its output:
`report.jl`'s `@main` runs at exit with the probe's arguments; the probe's lines are complete before.

## Results (2026-12-19, julia `f294` 5ea522da68 and `next` 2f63aac852, TraitWorld `unified` 929d206; one run each, csp14c01 to csp14c03)

| Probe | What | `f294` | `next` |
|---|---|---|---|
| p1 S1 | two concrete cases at `Any` (n111's shape) | record fact, bits set, code: cases and `throw_methoderror` | record dynamic, `nodyncall` cleared, same code |
| **p1 S2, S2n** | **matches at abstract signatures (`Integer`, `AbstractFloat`), `@noinline`, clean bodies, at `Any`** | **record fact, nothing below; code: `(Main.P.a2)(%18)`, a dynamic call; `nodyncall` cleared by the optimizer's half** | record dynamic, bits cleared, same code |
| p1 S2c | a covering lookup at one abstract match, `@noinline` (rule 4) | record fact (covering); code a dynamic call; bits cleared | the same: the gap before the rule |
| p1 S2i | abstract matches, inlined | record fact, bits set, code cases and `throw_methoderror` | record dynamic, bits cleared |
| p1 S2k, S9 | concrete matches `@noinline`; an abstract `@nospecialize` match | record fact, bits set; code `isa`, `invoke`, `throw_methoderror` | record dynamic, bits cleared |
| p1 S3, S8 | a match with unknown static parameters (S8: the lone covering match of one split, the other split none) | record dynamic (`CRF_SPARAMS`), bits cleared; S3 code a dynamic call, S8 code `isa Vector` and `throw_methoderror` (an over-count, C-187) | the same |
| p1 S4 | a vararg method among the matches | settled, bits set, code cases | record dynamic, bits cleared |
| p1 S4s | a splat of unknown length (the lookup at a vararg signature) | record dynamic (rule 1); `lookup_cases_settle` true; code `_apply_iterate`; bits cleared by the optimizer's half | record dynamic, bits cleared |
| p1 S5, S5b, S5u | 4 methods (more than inference splits); 3; a union of five, two methods | S5 dynamic (rt site by facts); S5b, S5u settled with `throw_methoderror` | S5 the same; S5b, S5u dynamic |
| p1 S6 | ambiguous matches | record dynamic (ambiguous), code a dynamic call | the same |
| p1 S7 | a union part no method takes | settled, `throw_methoderror` | dynamic |
| p1 S10 | abstract `@noinline` matches whose bodies dispatch | record fact with below dyn and rt; code a dynamic call | record dynamic |
| **p2 RA** | **RT12b's program with `@noinline g(::Integer)`, `g(::AbstractFloat)`** | **`isfullytyped(r; session = true) = true`, no session site; main's code `Main.RA.g(%74)`, a dynamic call; main's own `nodyncall` false** | `false`, site `g(::Any)` |
| p2 RC | the same with `g(::Int)`, `g(::Float64)` `@noinline` | `true`; code `isa`, `invoke`, `throw_methoderror` | `false`, site `g(::Any)` |
| p2 RV | a covering lookup at `g(::Integer)` `@noinline` | `true`; code `Main.RV.g(%88)` dynamic; `nodyncall` false | the same (the gap before the rule) |
| **p3** | **TraitReport's report program: session sites; `readtable`'s and `drawaxis!`'s session code** | **15 sites; `fillcolumn(::Any, …)` at CSVCore.jl:126 not among them; `readtable`'s code at its policy (facts) keeps `TraitCSV.CSVCore.fillcolumn(%100, _2, %117)`, a dynamic call; its record row kind fact, target at the set `CSVColumn`**; `px`, `py`: `throw_methoderror` rests, record fact | 22 sites, `fillcolumn(::Any, …)` at 126 and `px`, `py` (6) among them; the same code |
| p4 | 60 of E-605's 547 code instances (`keys-f1.tsv`), the system image's instance in a fresh session | 60 `nodyncall` set; none leaves a call on a path that returns; 46 with a `MethodError` rest | 60 cleared; none leaves a call either |
| p5 | inference's half alone (`typeinf_frame` without the optimizer) | S1 set; **S2 set, S4s set**; both halves: S2, S4s cleared | all cleared |
| gates | n111, n110 (experiments `f294` 07792e58) | both pass | n111 fails at its first assertion (`nodyncall` cleared); n110 at `isfullytyped(r; session = true)` (`RT12b.g(::Any)`) |

What they show (the review, F1, F2, F5, F6):
- A match at a signature that is not compileable (an abstract type or a set, not `@nospecialize`) is no case in a
  session unless the session inlines the callee: `compileable_specialization` returns `nothing`
  (`get_compileable_sig`, `jl_isa_compileable_sig` refuses a non-concrete argument), so the call stays a dynamic call.
  A closed build keeps the call's own types there and makes the case. `lookup_cases_settle` does not test it, so the
  record reads such a call settled in a session, and `fully_typed` drops it from the session sites (S2, RA, the report
  program's `fillcolumn`).
- The same holds at rule 4 on both builds (S2c, RV).
- `lookup_cases_settle` accepts a lookup at a vararg signature, which the inliner never splits (S4s, p5).
