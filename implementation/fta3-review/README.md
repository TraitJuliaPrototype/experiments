# The Opus review of FT-A3's design: E-596's probe again, and the review's probes

The review: [`writeup/reviews/2026-12-18-fta3-design.md`](../../../writeup/reviews/2026-12-18-fta3-design.md) (design
repository, branch `fta3-review`). The design: `writeup/plans/2026-12-18-fta3-record-of-calls.md` (branch
`fta3-writeup`). The probe it extends: [`../fta3/`](../fta3/README.md) (E-596). No registry row: these are the review's
checks of E-596's counts, on the same build.

## What it is

`probe.jl` is E-596's probe (experiments `fta3` fedcc7a6) with additions marked `(review)`:
- **Reader 4 with the reach pruned by `below`:** the design's §2.1 ("a query that follows a row down reads the callee's
  record only where the target's own bits (`nortsite`, `nodyncall`) say a fault lies there"), applied to the verifier's
  query; the faults both readers name that the pruned reach loses.
- **A verdict's edges flattened over the reach:** the edges of every reached frame's code instance (design §5: "every
  dispatch and method-table edge of the frames the check inferred"), beside E-596's count of the compiled code
  instances' edges.
- **Reader 1, how many bits are cleared,** and the same comparison with the design's `below` (each callee's bits are the
  instance's the call invokes, policy-aware; E-596 reads the call's effects, which are the constant's frame's where
  constants propagate). The window of session code starts where the row's package is defined (its module-end check
  infers its entries in the session); the library's and the compiler's own frames are left out.
- **Cases `cprows`:** CP1 (a user's `@inline` helper at a constant flag), CP2 (Base's `@inline ntuple(f, n)` at a
  constant `n`), CP3 (a user's `getproperty` at a constant name), CP4 (a field set at a constant name on a struct of five
  field types). Each passes in the build: the dead branch is gone after inlining.
- **Case `odecore`:** `ODECore`'s package check (env `env-odecore`: TraitWorld `wt/fta3-tw`, ODECore from the workspace's
  TraitDifferentialEquations).
- `run-all.sh`: the `rows` case over all 103 rows of the must-refuse corpus, with the design's rule
  (`FTA3_CONSTFRAME=1`).
- `scripts/weakref.jl`: `==(::Method, ::WeakRef)`'s code, as written and optimized, by a fresh plain inference.

## How to run

From the workspace root, on a compute node (QoS standby), one thread, the review's depot first:

```
tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this>/run.sh <tag> [cprows rows tablecore session session2 box]
tools-local/onnode.sh -c 4 -t 0:15:00 -- env FTA3_CONSTFRAME=1 bash <this>/run.sh <tag> cprows   # the design's rule
tools-local/onnode.sh -c 4 -t 0:45:00 -- bash <this>/run-all.sh <tag>                           # every corpus row
tools-local/onnode.sh -c 4 -m 48G -t 0:40:00 -- bash <this>/run-odecore.sh <tag>
```

## Results (2026-12-18)

julia `fta3` c110601b7d, TraitWorld `fta3` 458a20f, TraitTables e1ec1f4, TraitDifferentialEquations 21797a5; one
thread; nodes csp14c01, csp14c02; one run each (counts). Logs: `logs/probe-<case>-<tag>.log`.

| Tag | What | Result |
|---|---|---|
| `r1` | E-596's cases again (default rule) | E-596's counts reproduced: rows verifier 8, record 9, both 8; programs 10 of 10; `TableCore` 3, 10, 3; boundary 4 + 25 of 4 + 25; `RT12` 4 of 4; box 14 of 16; size 142,628 against 503,658 |
| `r1` | the reach pruned by `below` | rows: package 9 keys to 7, **1 fault lost (Z5)**; programs 10 keys to 2, **8 faults lost**, all "no method" below a settled call; `TableCore` none lost |
| `r1` | a verdict's edges flattened | `TableCore`'s first check: **917 instances, 29 method-table signatures, 216 holding a stand-in** (E-596: 289, 6, 61, from the 91 compiled code instances only) |
| `r1`, `r4` | reader 1, bits cleared | of E-596's 47 instances, **2** have a bit cleared (`RT12`'s and `RT12b`'s `main`, each by its own row) |
| `r2`, `r2cf` | `cprows`, default and the design's rule | CP1 and CP2: **a fault the record names and the verifier does not, in the package's and the program's check, under both rules**; CP3: the design's rule removes it |
| `r5`, `r5cf` | reader 1 with the design's `below`, the window widened | default rule: 90 of ~5,700 instances differ from the code's bits; the design's rule: 48 (CP1's `cp1`; Base's `isequal(::T, ::Any)`, `==(::T, ::WeakRef)`, `sprint`'s keyword body, `visit` and `collect_to_with_first!` at the library's closures); Base's `Dict` writes differ only without the rule |
| `a1` | every corpus row, the design's rule | **reader 4: package 37 of 37, programs 37 of 37, none either way; reader 5: 49 of 49**; reader 12: 6 of 6 where both name a site, the record 3 more (row F6A, the walk at its bound of 400); **the reach pruned by `below` loses 8 of 37 and 33 of 37**; reader 1 (E-596's own comparison, 6,431 instances): **123 cleared `nodyncall` bits no row explains** (117 `==(::T, ::WeakRef)`, 6 in rows U1 and U9: open issue 282's ambiguous lookups); row Z1's session part fails (a call of an unknown callee has no recorded call); size 48,864 against 165,994 (29 %) |
| `o1` | `ODECore`'s check (43 closed checks), the design's rule | reader 4: verifier 541, record 2,050, both 541, **none in I1's direction, 1,509 the record names alone** (202 in the first check); reader 5: 2,131 of 2,131 once messages are read without module prefixes (212 each way otherwise: the replay prints `ODECore.T`); pruned by `below`: 78 of 541 lost; size 3,752,860 against 11,532,612 (33 %); a verdict's edges flattened: 43,582 instances over the 43 checks |
| `o2`, `a2`, `r6all` | every call into which constants propagated read at its constant's frame (`FTA3_CONSTFRAME=2`) | `ODECore`: record only 1,339 (170 fewer), none in I1's direction; corpus 37 of 37 and 37 of 37; CP1 to CP4 agree; `TableCore` 3 of 3 |
| `o3paths`, `o4paths` | `ODECore`'s first check, each fault the record names alone traced to the hop into the first frame at a type that is no dispatch tuple (`FTA3_PATHS=1`; `o4` prints eight examples per kind) | of 682 statements: 654 through a row of kind *a fact* (`MethodMatchInfo`), 10 through a covering match with unknown static parameters, 9 through a constant's call, 8 with no such hop; the traced examples enter at `ODEFunction(::Any)` (`@nospecializeinfer`) calling `_mass_matrix(f)` at `Any`, two methods covering it (`frontend.jl:25`) |

The code a session or check compiles is read here only through the record and the verifier; no trimmed build was run.
