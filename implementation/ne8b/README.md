# ne8b: what a kept verdict rests on (the review of ne8: findings 410 to 414, 416, 419; E-770 to E-774)

The verdict of the bounds check is kept in a package's image (stage ne8). The review of ne8 found 29 cases where a kept
pass was taken although a check in the same state refuses. This stage makes what is kept complete by its source: Julia's
own edges, and a note at each question the engine asks of its own.

- **julia** `wt/w352-julia` 21ea90d40f, read only. No change to Julia.
- **TraitWorld** `ne8b` (`wt/ne8b-tw`, off `ne8` 13ec341): `src/bounds.jl`; commits 3f7d038, a27b455 and 1b654e2. Every log
  cited here is at 1b654e2, but `../oracle-runs/ne8b-q1` (a27b455).
- **experiments** `ne8b` (`wt/ne8b-exp`, off `ne8-review` 19887fbb): this directory and `../oracle-runs/ne8b-q1`,
  `ne8b-full`.
- **The setting:** the engine on (`prefs-on/`). The oracles run with it off, as users get the library.

## How to run

From the workspace's root, through `tools-local/onnode.sh`:

```
-c 24 -t 1:30:00 -m 90G -- env JOBS=22 bash wt/ne8b-exp/implementation/ne8b/table.sh <label>      # E-770: the standing test
-c 12 -t 2:00:00 -m 50G -- bash wt/ne8b-exp/implementation/ne8b/stage.sh rows.sh <label>          # E-771: the corpus; cores.sh: the cores
-c 4 -t 1:30:00 -m 24G  -- bash wt/ne8b-exp/implementation/ne8b/gtab.sh <label>                    # E-772: precompile times
-c 2 -t 20:00 -m 12G    -- bash wt/ne8b-exp/implementation/ne8b/keepcost.sh <label>                # E-773: the cost, warm; stage.sh keepsize.sh: the image
```

**The standing test is `table.sh`.** Its last line is `VERDICT: PASS` or `VERDICT: FAIL <cases>`, and its exit code says
the same. It runs every case from the packages' images against a fresh check in the same final state. `expect.txt` names
the only cases that may be stricter or have no answer, each with its reason. It also fails where the engine raised an
error of its own (see "Errors on the way"). `FROM=source` runs the checking session instead (415).

## What is kept, and why it is complete

**The rule: a kept verdict holds in a world where everything the check read answers as it did.**

A check is a function of the entries' code, which the image holds, and of what it reads. It reads in two ways only.

1. **What its frames read.** This is what Julia records as a frame's edges when it finishes the frame, and the globals its
   source names, which Julia finds by reading the source. Each inference of a frame leaves its edges in the frame's notes
   (`note_edges!`, after Julia's own `finishinfer!`).
   - So the list of forms is Julia's (`verify_method`), and what is kept is complete where Julia's own invalidation is.
   - `applicable`, `invoke`, `M.x`, `getglobal`, a generated function's expansion and a renamed import need no rule each.
2. **What the engine asks of its own.** Julia knows nothing of it, so it is noted where it is asked. Every such question of
   the engine goes through one of a few functions (`ask_lookup`, `ask_below`, `ask_meet`, `julia_rtx`, `raise_kind`, `asked!`):
   lookups under the bound, tests of types that name an open set, another package's pass, a trusted declaration, which
   declared signature holds a call, the types an operation's method is read at.

Each is kept as a **question with its answer**, once per package. An entry holds the numbers of its questions. The verdict
holds where every answer is as it was; else the entry is checked again.

| Question | Asked as |
|---|---|
| an edge to methods; a lookup of the engine's | the methods found, their coverage, the ambiguity (limit 60) |
| an `invoke` | the method it runs (Julia's own criterion, `verify_invokesig`) |
| a global | all that inference reads of it through its imports, and whether it is public: Julia's own test of whether a changed binding ends code |
| Julia's code in an image | whether Julia has ended it |
| Julia's code inferred in this process | what its edges and its source name in turn |
| `<:`, an intersection | the test, repeated |
| another package's pass; its residuals; a method's discharge; a declaration's trust | the engine's own answer |

### The points of the brief

- **Which frames contribute.** All that the verdict was read from: the entry's frame, the frames its pass inferred, the
  frames reached through edges, and those read from the cache with the notes they left when they were inferred.
  - A frame of a cycle also names the cycle's other frames (`cyc`, `cyc2`).
  - A frame inferred several times (const-prop, a limited frame) leaves the edges of each inference (`constprop`, `limited`).
  - Frames reached **only** as candidates of an operation's split are left out: the call's result is the declared one, and
    the candidates' findings are not in the verdict.
  - A finalizer's edges are added by hand: Julia keeps them in the call's info, not in the frame (`finalizer`).
- **An edge at a stand-in** is asked as the lookup at its generalization, which is how the engine reads such a call. It does
  not rely on a call row being there. If the generalization still holds a stand-in, the entry is not sure.
- **Not sure** (`sure = false`: checked again at every check) is set where a question cannot be named: an edge of a form not
  known; an edge past the limit of 60 methods; a stand-in that stays in a type; a code instance that had ended; no code
  instance for another policy's method; a method that asserts its effects (below).

### Point 3: what the review left

- **A constant with a mutable value.** The check types by the constant's type or reads what Julia's inference reads. A
  replaced constant ends the verdict (`mutconstnew`, `mutconstin`). A field changed in place changes no answer of a check
  (`mutconst`: the fresh check accepts too).
- **Effects and exception types.** They come with Julia's result, so the edges behind the result cover them (`exct`,
  `raise`, `raisew`, `fold` in the R*Q* and R*P* packages; `exctown`, `fold`, `foldlost`).
- **`@assume_effects` in another owner's method: a wrong acceptance, fixed for the kept verdict.** Julia may evaluate such a
  call while it infers, and keeps no edge to what the evaluation read.
  - No question can name that, so an entry whose code reaches such a method outside Julia is **never sure**. In the table
    that is 8 cases (4 with no change: checked again, accepted).
  - Found on the way: the engine folded such a call at precompile and refused it in a session (finding 421).

## Results, 2026-12-22

Compute nodes, QoS standby. Each log's header names its node, load, julia and TraitWorld.

### E-770: the table (`logs/table-r3.log`): VERDICT PASS

From the image, against a fresh check in the same final state.

| Cases | wrong acceptance | pass held wrongly | stricter | same | no answer |
|---|---|---|---|---|---|
| the review's 125 | **0** (ne8: 29) | **0** (1) | 2 (3) | 120 | 3 |
| ne8's own, their calls on a branch: 31 | 0 | 0 | 0 | 31 | 0 |
| this stage's: 76 | 0 | 0 | 0 | 75 | 1 |

- **Stricter:** `reviseentry`, `revisedelete` (417's second half, below). The review's third, `mended`, is right now.
- **No answer:** `bakedisa` and `bakedapplicable`: RBkI and RBkA, the two packages of the review's `baked-run.log`, are
  **refused at their precompile**, as they must be. `hasmethodT`, `assumednest`: refused at the package's own check.
- **Checked again with no change:** 4 cases, all of an asserted effect (above). ne8 had 416's three besides; they are 0 again.
- The same verdict, case counts included, on `wt/ne5r-julia` (`logs/table-r3-ne5r.log`).

### E-771: the corpus and the cores: as before

- **Corpus** (`logs/rows-r3.log`): 198 of 206, FAIL F6A F6B P1 P2 YK. Row by row equal to the review's
  `../ne8-review/logs/rows-stage-w352.log`. Tripwire: 0 hits.
- **Cores** (`logs/cores-r3.log`): TableCore 10 pass, 4 refused, 7 not yet; ODECore 66, 2, 60. Entry by entry and fault by
  fault equal to `../ne8-review/logs/cores-stage-w352.log`, but for the order in which type variables are printed.
  Tripwire: 0 hits.

### E-772: the precompile time (`logs/gtab-r3.log`)

With the check, four runs each, the three libraries alternating on one node.

| | ne7 fcf25c3 (keeps nothing) | ne8 13ec341 | ne8b 1b654e2 |
|---|---|---|---|
| TableCore | 4.3, 4.2, 4.2, 4.3 s | 4.3, 4.3, 4.3, 4.3 s | 4.3, 4.5, 4.3, 4.3 s |
| ODECore | 14.8, 15.4, 14.9, 14.9 s | 15.3, 15.1, 14.8, 14.9 s | 14.9, 14.9, 14.9, 14.8 s |

No difference. Neither core passes as a whole, so these runs note every question but keep none. E-773 has the keeping.

### E-773: the cost of keeping, over the cores' passing entries

| | ODECore, 66 entries | TableCore, 10 entries |
|---|---|---|
| questions kept | 266 | 432 |
| the check, warm; keeping too (`logs/keepcost-r3.log`) | 40 to 41 ms; 48 ms | 7 ms; 11 to 12 ms |
| whether it holds: no lookup cached; again | 3.2 to 3.4 ms; 0.35 ms | 9.5 ms; 0.54 to 0.57 ms |
| the first question's time in a new process, with its compilation (`logs/keepsize-r3.log`) | 17.5 to 17.7 ms (ne8: 13.7 to 15.0) | not measured |
| the image (`keepsize-r3.log`) | 385,288 bytes; 523,160 with it: 138 kB more (ne8: 131 kB) | not measured |
| the load, alternating | 2.7 to 2.9 ms; 2.9 to 3.0 ms with it | not measured |
| entries not sure | 0 | 0 |

The library's image with the engine: 24.93 MB (ne8 on the same julia: 24.39 MB). ne8's numbers in the third and fourth rows
are its README's, on ne5r-julia; they were not run again side by side.

### The oracles (engine off, as users get the library): every failure known

`../oracle-runs/ne8b-full` (the full matrix at 1b654e2; `run.log` begins with a run stopped by hand) and
`../oracle-runs/ne8b-q1` (`--quick` at a27b455). Gates 179 pass, 1 known (289). Corpus 189 of 206, 17 expected failures.
lib 1 known (309); suites, base, scan, record: known only; mbuilds and sagc pass. The verdict of every oracle equals
`ne8r-full`'s, the review's run of ne8.

## 415: what keeping the record in a session would take

Not in this stage. The checking session never asks its own passes again. In this stage's table run from source
(`logs/table-r3-session.log`): 101 of 232 cases accepted or held wrongly, 71 of them wrong acceptances among the
review's 125. The form of the record needs no change:

- **Size: about 30 lines (an estimate, not built).** `keeping()` true in a session too; `mark_kept!` puts the record in the
  process's table (`KEPT`) and not in a constant; `take_kept!` no longer passes over a package checked in this process; an
  edit's verdict replaces its entries, as it does while an image is written.
- **Cost:** keeping, 4 to 7 ms per core at its end, warm (E-773). Asking, at each later check, 0.35 to 0.6 ms per package of a
  core's size where nothing changed, and 3 to 10 ms where the lookups are not cached: the engine's lookups are cached per
  world, so every definition in a session loses them.
- **Risks:**
  - code a session infers lies in no image, so more is walked through edges in place of one question to Julia;
  - the entries of a package under development end often; each dependent's check then checks them again and may refuse
    where a user meant to continue. It is the right answer, but a visible change of the session;
  - an entry redefined in a session is "not read" (417's second half), and would be met at every edit. It has to be
    settled first.

## What ne8's README claims and the review showed false

- **"No case is accepted from the image that the session refuses", and the column "Session".** The checking session is no
  oracle: it never asks its own passes again (415). Its refusals of `deep`, `delete` and `twobad` came from the
  dependent's own raise rule. The oracle is a fresh check in the same final state, with the call on a branch.
- **"An entry that rests on something the check cannot name (`sure = false`) never holds."** The code did not know that it
  had lost such things (410 to 413). Now it is so.
- **Finding 374, "a false refusal, never a pass".** It is also a wrong acceptance: with the first submodule refused and the
  second passing, the package was passed (414). Fixed: a package passes where each of its checked modules does.
- **Finding 370, "a replaced constant ends no pass" in a session.** It is wider: every change behind an entry (415).

## Findings

- **Settled here:** 410, 411, 412, 413, 414 (with 374), 416, 419, and the first half of 417.
- **417, the second half, stands.** An entry redefined in the session is "not read", so a dependent is refused though the new
  method passes. Not simply settled: the new method is no entry until the package is checked again.
- **420. A negative type test about an open set, at an open value, is folded.** `e(x::Wr{T}) where {T<:Base.Equatable} =
  x isa Base.Equatable ? "s" : 1` passes, since `Wr{T}` is no member. After `@implement Base.Equatable Wr{Int}` a fresh check
  still passes, and `e(Wr(1))` raises. **A wrong acceptance of the engine**, in the checking session as from an image
  (E-774: `testtype.jl`, `logs/testtype-r3.log`). The rule: a set is open, so the generalization's non-membership says nothing
  of its instances. Proposal: under an open set `test_answer` answers `Bool` in place of false. Not fixed.
- **421. An asserted effect was evaluated at precompile and refused in a session.** `_build_base()` overlays Base in a session,
  where Julia then refuses the evaluation of a call of unknown effects. Fixed here on the session's side.
- **422. An operation's method with an untyped argument is read at the operation's types only where the member is a pattern**
  (`Col{T}` for `T3{T}`). At a plain member (`sop(a::T2, n)` of a trait with no inputs) `n` is read as `Any`, and the entry
  is refused. A false refusal, in a session too: `_member_instance_at` returns nothing there. Probed once, by hand, with no
  committed log. Not fixed.

## Rule choices

Mine, each where users see it (with the engine on):

1. **A package passes only where every checked module of it does.** One refused submodule (in warn mode) ends the pass for all.
2. **An entry whose code reaches a package's method with an asserted effect is checked again in each process.** A cost, never
   a wrong answer.
3. **An evaluation by an asserted effect over a call of no known effects is refused at precompile**, as in a session (421). A
   package that relied on it was accepted at its precompile before.
4. **A constant redefined to a value that inference reads alike ends nothing.**
5. **A package refused at one check passes again at the next, once a later method repairs it** (417's first half).
6. **An entry replaced or deleted since discharges nothing:** what only it read is not read.

## Errors on the way

- **The engine's own errors hide behind "not yet".** A helper named `sub` was shadowed by a local variable. The pass raised,
  each such entry was "not yet", as it had been, and the cores' counts stayed 66, 2 and 60. Only the faults' text showed it.
  So the verdict line of `table.sh` now fails on such an error, and the cores were compared fault by fault.
- **A closure in a hot memo** cost ODECore 1.72 s of warm check in place of 1.17 s, seen first as 2 s of precompile and located
  by a profile. It is 1.19 s without it.

## Probed, reasoned, not run

- **Probed:** every case of the table, on two julias; the corpus; the cores; the costs.
- **Reasoned only:**
  - that Julia's edges are complete: it is Julia's own invariant;
  - that every question of the engine's own goes through the noting functions. It was checked by reading each lookup and
    each test of types in `bounds.jl`; no tool enforces it;
  - that a trait's contract does not change after its declaration, so no question asks it;
  - which methods are entries is fixed at the package's end.
- **Weak cases:** `limited` ends in an entry that passes again, so it shows that the entry is checked again and not a refusal.
  `ROpV` and `ROpW` (a declared signature held by another argument's membership) are accepted in both checks for the same reason.
- **Not run:** a package of a real size that passes as a whole (none exists); a dependency in another version (the review's
  `ver-r1.log` stands: Julia's own staleness); gate n36 with the engine on (fails before and after ne8, by the review).
