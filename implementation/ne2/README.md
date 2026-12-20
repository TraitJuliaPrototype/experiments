# ne2: the bounds check, the new engine's second stage (E-649 to E-653)

Move 2's engine ([the design](../../../writeup/plans/2026-12-19-fta2-bounds-check.md), branch `ne2-writeup`), continued
from [ne1](../ne1/README.md): open issue 318 (the hang, H1, U1) fixed at the engine's rules, open issue 320's caches,
the rows that must pass classified. In the library's Julia code, behind the switch; no julia change; the present check
untouched.

- **The engine:** TraitWorld `src/bounds.jl`, branch `ne2` (`wt/ne2-tw`), off `fta2` e1473b3. The measured head: 97924bc.
- **julia:** `next` d5d6167518 (`julia-next`, read-only).

## How to run

```
tools-local/onnode.sh -c 4 -t 0:50:00 -m 24G -- wt/ne2-exp/implementation/ne2/run.sh <label> corpus
tools-local/onnode.sh -c 4 -t 0:45:00 -m 24G -- wt/ne2-exp/implementation/ne2/run.sh <label> cores cost profile profile1 tablecore odecore
tools-local/onnode.sh -c 4 -t 0:30:00 -m 24G -- wt/ne2-exp/implementation/ne2/run.sh <label> cores odeprof
tools-local/onnode.sh -c 4 -t 0:45:00 -m 24G -- wt/ne2-exp/implementation/ne2/hang2.sh <label>
tools-local/onnode.sh -c 4 -t 0:20:00 -m 16G -- wt/ne2-exp/implementation/ne2/dbg.sh <label> <row file>...
wt/ne2-exp/implementation/ne2/audit_mt.sh julia-next wt/ne2-tw/src/bounds.jl      # login node, seconds
```
- `corpus.jl`, `cores.jl`, `env/`: as ne1's, with TraitWorld at `wt/ne2-tw`. `cores.jl` adds the pass alone (the entries
  found first, untimed, as plain inference is given its functions), `profile1` (forty one-entry modules) and `odeprof`
  (ODECore's warm pass, sampled). Plain inference of the cores is now warm: each entry inferred once, then each entry's
  own frame inferred again, inference only (ne1 timed the first inference, callees included).
- `hang.jl`, `hang.sh`, `hang2.sh`, `isempty_methods.jl`: one entry or every entry of `ODECore` under a time limit;
  `timeout -s QUIT` prints Julia's backtrace of the main thread. `FTA2_TRACE=1` prints the engine's frames, calls,
  lookups under the bound and each call's class.
- `dbg.jl`: a row defined as the corpus defines it (the switch on), its verdicts, the record of each call, and the
  methods Julia's lookup finds at each refused call.
- `audit_mt.sh`: the tool for open issue 318's H1 pattern (below).

## Results, 2026-12-19

Node csp14c01, load 21 to 27 of 128, 4 cores, QoS standby; one run each. The final runs, at TraitWorld 97924bc:
`logs/corpus-r4.log`, `logs/cores-r4.log`. The runs on the way: r1 (2014794), r2 (721cbdc), r3 (c2ac16f).

### E-649: the hang (open issue 318)

**Cause.** Julia's result of its undeclared function at the bound (rule 14's residual) was read by inferring every
method that may take the call, up to 60, each at its declared signature. `SolverOptions(abstol, reltol, dtmax, maxiters,
saveat)` calls `isempty(saveat)` at a stand-in under `Any`: 40 methods (`grep 'methods of isempty' logs/hang-h3.log`).
One of Julia's own inferences of them, in the check's process, did not end within 200 s: `grep -n 'julia_rt\|typeinf_type\|tmerge' logs/hang-h2.log`
(the `SIGQUIT` backtrace: the engine's `julia_rt`, Julia's `typeinf_type`, then subtyping in `tmerge`, 760 frames of
`subtype.c`). Alone, `isempty(::Number)` takes 6.5 s and every other method at most 0.14 s (`grep ' s$' logs/hang-h3.log`).
Neither a recursion nor a growing narrowing: work plain Julia never does, since its inference infers at most
`max_methods` (3) methods of a call and answers `Any` above.

**Fix, at the rule.** The result at the bound is typed as Julia types the call: where more methods may take it than
Julia's limit for the call (`max_methods`: the function's or the module's override, else the interpreter's), the answer
is `Any` and no method is inferred; else each method at the call's types, read from Julia's code cache.
- `SolverOptions` alone ends: `grep 'ended in' logs/hang-h3.log`: 21.0 s (cold), then **`ODECore`'s every entry: 35.1 s**,
  128 methods (43 pass, 10 refused, 75 not yet at that build).
- **What it costs:** more entries are "not yet": a Julia function with more than 3 methods at an open value now gives
  `Any`, which states nothing in the variable's terms (open issue 319's class). In the corpus, 28 must-refuse rows are
  refused with a "not yet" beside their own reason (ne1: 3). The samples read (A1, A2, L1, X1, Z5) list their reason too.

### H1 and U1 (open issue 318)

- **H1** (`applicable` at an open value): Julia types `applicable` in `abstract_applicable`, before the table of
  builtins, by its own lookup at the stand-in, which finds no method there and folds the branch: no call was noted. Now a
  test by methods is a fault there. **The pattern:** a transfer function of Julia's that reaches the method table other
  than through the generic function's call, where the engine's rule was never asked. `audit_mt.sh` lists every site of
  Julia's inference that reads the method table with the function it is in: the four that take a call at an open value
  (`abstract_call_gf_by_type`, `abstract_applicable`, `_hasmethod_tfunc`, `abstract_invoke`) are overridden and each sets
  the frame its lookup is for; the others are reached only through them or outside inference.
- **U1** (`ConvertsTo{T}` in an intersection with an erasing trait): Julia types a call no method takes as `Union{}`, and
  no later rule saw it. Now a call no method takes is a fault: at the module's own function at concrete types, and at a
  box in a method defined at a trait's kept forms, where an argument is a box at run time (T-198: the box of
  `ConvertsTo{T}` forwards nothing). Elsewhere a box is the check's own stand-in for a member (row T7).
- On the way, a defect of the engine's own: a one-part message was converted to a tuple and the pass raised (every
  `invoke` and `hasmethod` fault of ne1 was this crash, counted as "not yet").

### E-650: the corpus

`grep '^rows\|^not yet' logs/corpus-r4.log`: **93 of 103** rows as their ground truth asks; H1 and G1: **2 of 2**.

| ground truth | as asked | not yet (a refusal) | refused, must pass | expected failure |
|---|---|---|---|---|
| must refuse (74; 3 of them "report") | 45 | 28 | | 1 (Y6, C-184) |
| must pass (29) | 20 | 4 (F6A, F6B, P2, YK) | 3 (U10, U11, U12) | 2 (N13, N14, T-200) |

`awk '/must (refuse|pass|report) /{m=$0; sub(/.* must /,"",m); split(m,a," "); print a[1], a[2]}' logs/corpus-r4.log | sort | uniq -c`.
- **Every must-refuse row is refused**, but Y6 (C-184, as for the present check). U1 and H1 are refused by their rules.
- Against ne1 (`logs/corpus-r3.log` there): U1, H1 and the moved "not yet" above; T7 and U13 refused on the way (r1, a
  no-method rule that asked a call's coverage, not "no method at all") and passing again since r2.

### E-653: the rows that must pass and are refused

| row | verdict | class |
|---|---|---|
| F6A, P2 | not yet | `iterate` or `v[1]` at a `Vector` of an open element type: Julia's undeclared container function at an open value (open issue 319) |
| F6B | not yet | the same (`v[1]`), then `tag` at the bound's `Any` (ne1's "another package's declared function at an unbounded variable" followed from it) |
| YK | not yet | `v[1]` (k1 to k3); `k6`: `isequal(x, y)` at an unbounded `y`, outside Base's declarations of `isequal`: now the undeclared rule (rule 14's residual), whose result at the bound is `Any` (open issue 319). ne1 refused it as "outside every declared signature" |
| U10, U11, U12 | refused | a defect of the engine, not small: a variable bounded by a trait is checked at its box (`check_signature`'s choice), not at a stand-in declared under the trait as the design §2 states. At `Dynamic{HasTLength{L}}` with `L` open, neither the contract nor Base's declarations of `length` cover the call (the trace: `isop` and the declaration both answer nothing), and the box's method is Base's. Open issue 321 |

### E-651: `TableCore` and `ODECore`

`grep '^TableCore:\|^ODECore:' logs/cores-r4.log` and the lines above each:
- **`TableCore`, 21 entries: pass 11, refused 3, not yet 7.** Not yet: `cell`, `addcolumn!`, `floats` (two), `summarize`,
  `describe`, `cellstring` (open issue 319's class; the two `floats` keep ne1's refusal, `Float64(x)` at an unbounded cell
  type, among their faults). Refused: `rows`, `head`, `sortby`, each at `take(c::Column, idx)`: `Vector{eltype(c)}` at
  Column's box is a `Vector`, and `setindex!` there is left to dispatch (`TableCore.jl:67`): true for no member, since each
  member's element type is concrete. The same defect as U10 (a trait-typed value checked at its box): open issue 321.
  (Before fb5fa43 these three raised in the pass: `moduleroot(nothing)` at a call of a function value of unknown type.)
- **`ODECore` ends: 128 methods, pass 45, refused 4, not yet 79.** The four refusals, each explained by its bound:
  `newton_stage!` and `nlstage!` call `core_rhs!(m, fx, …)` with `m::CoreProblem` unparameterized and `fx::Vector{Float64}`:
  no method for a problem of another element type (true for some type: porting cost, `m::CoreProblem{Float64}`);
  `getproperty(::ParamIntegrator, …)` and `at(::ODESolution, …)` call another package's undeclared function at an open
  value (`TraitIndexing.ParameterView`, `TraitArrayTools.linear_at`): the stop rule's fault until their owners declare
  them (porting cost).

### E-652: the cost, and K3

Warm: the engine compiled, the verdict cache emptied, each check a module of its own; "the pass alone": the entries
given, as plain inference is given its functions. `grep '^trivial\|^typical\|cost:' logs/cores-r4.log`:

| | plain, ms/entry | whole check, ms/entry (ratio) | the pass alone, ms/entry (ratio) | ne1 (E-648) |
|---|---|---|---|---|
| trivial K=10 | 0.066 | 0.87 to 1.56 (13 to 24) | 0.84 (13) | 142 |
| trivial K=40 | 0.035 | 0.51 to 0.52 (15) | 0.16 (4.6) | 67 |
| typical K=10 | 0.210 | 1.12 to 1.15 (5.3 to 5.5) | 0.39 (1.8) | 57 |
| typical K=40 | 0.087 | 0.50 to 0.53 (5.8 to 6.1) | 0.34 (3.9) | 32 |
| `TableCore`, 21 entries (plain: each entry at `Float64`) | 0.159 | 1.08 (6.8) | 0.65 (4.1) | 23 |
| `ODECore`, 128 entries (114 at `Float64`) | 0.098 | 3.75 (38) | 3.78 (39) | did not end |

**K3 (10 times plain inference per entry) holds for the pass on probe 3's harness and on `TableCore`; it does not hold
on `ODECore`.** The whole check of a module of tiny entries stays above it (trivial: 13 to 24), by what does not grow
with the entries: finding the entries scans the whole method table (`package_entries`, 28 to 32 % of the profiled
check, `grep -A3 'package_entries' logs/cores-r2.log`), and a one-entry module costs 2.6 ms
(`grep '=== profile1' logs/cores-r4.log`).

**What changed against ne1** (each a cache keyed as Julia keys its own, or a property kept with what it is a property of):
- lookups keyed by the signature's identity (egal), not by `isequal` (subtyping both ways: ne1's 68 own samples), and
  kept across worlds until the method table invalidates them: an instance of the check's own (a `CodeInstance` in no
  cache) carries the lookup's edges, the signature at the method table and each matched method's instance, and Julia's
  invalidation sets its `max_world`;
- Julia's results of obligations read from its code cache, kept while those code instances and the lookup are valid;
- the module's own frames kept across entries: one owner per world, what each frame noted kept with it, an entry's
  verdict read from the frames its code's edges reach (ne1 inferred every frame again for each entry);
- Julia's lookups kept per world for every entry (one cached method table), a narrowed arm per generalized call and method;
- a check signature's places per argument type, a method's forwarder flag per method.

**ODECore, profiled** (`grep -A30 '=== odeprof: ODECore' logs/cores-p3.log`, at c2ac16f, the warm pass, 560 ms, 265
samples; the check's owner holds 336 frames): `abstract_call_gf_by_type` 235 of 250; of it Julia's lookup inside the
engine's `findall` at the module's own functions 183 (`_findall` 119 own samples), the narrowing of each arm 38
(`typeintersect`). The check reads 336 frames of the module's own code, every method under the bound at each split,
where the plain baseline re-infers 114 entry frames whose callees are in Julia's cache: per frame, 1.4 ms against 0.1.
Keeping Julia's lookups per world and the narrowed arms (97924bc) did not lower it (r4: 480 ms; r3: 365 ms, one run
each, the r4 pass completes entries that raised before fb5fa43).

**Whether a further principled change brings ODECore under:** none is named by the profile. What is left is the lookup
under the bound itself, done for each call at an open value in each frame of the module (the design §2's first transfer
function), and Julia's own method lookups there. The changes that remain principled move the cost, not the factor:
kept across worlds as check instances with edges (the design §5, what moves into the compiler), a module's later checks
read only what an edit invalidated; a first check, and K3's warm check with the verdict cache emptied, still read every
method under the bound. The design's assumed memberships (open issue 321) change which frames are read, not how many.
**On `ODECore`, K3 does not hold: the go/no-go is the user's** (the design §6: the move's gain on GT-39 is not shown
there; the harness and `TableCore` are within it).

Notes on the numbers: one run each; the warm `ODECore` check varies between runs (365 ms at r3, 480 ms at r4, and a
first warm run after the cold one of 9.7 s in `logs/cores-p3.log`, with the profile's run at 560 ms: what Julia's own
cache holds when the check asks it is part of the cost); plain inference here is inference only, without the optimizer.

### What is "not yet", counted

`grep -o 'not yet: [a-z A-Z'"'"']*' logs/corpus-r4.log logs/cores-r4.log | sed 's/^[^:]*://' | sort | uniq -c | sort -rn`
(faults, not entries; the corpus, `TableCore` and `ODECore` together; no "the pass raised" left):
- 101: Julia's undeclared function (or constructor) at an open value whose result at the bound states nothing in the
  variable's terms: the container functions, and every function with more methods than Julia's limit (open issue 319);
- 10: narrowing to a type that is no concrete or abstract data type (`Any`, `Tuple`, a union, a parametric type);
- 8: a check signature the stand-ins do not make (`ODECore`'s `jacobian!`, `rhs_function`);
- 6: another owner's undeclared function given the module's code; 3: a declared function given the module's code (a
  `Callable` bound);
- 3: an obligation on another package's code that no check discharged;
- the rest: a generated function at an open value (G1), `invoke` at an open value.
