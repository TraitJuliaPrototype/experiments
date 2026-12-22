# ne8b: what a kept verdict rests on (the review of ne8: findings 410 to 414, 416, 419; of ne8b: 423, 425, 428; E-770 to E-775)

The verdict of the bounds check is kept in a package's image (stage ne8). The review of ne8 found 29 cases where a kept
pass was taken although a check in the same state refuses. This stage makes what is kept complete by its source: Julia's
own edges, and a note at each question the engine asks of its own.

- **julia** `wt/w352-julia` 21ea90d40f, read only. No change to Julia.
- **TraitWorld** `ne8b` (`wt/ne8b-tw`, off `ne8` 13ec341): `src/bounds.jl`; commits 3f7d038, a27b455, 1b654e2 and, after
  the recheck, f09d0c3. A log named `*-r4*` is at f09d0c3, one named `*-r3*` at 1b654e2.
- **experiments** `ne8b` (`wt/ne8b-exp`, off `ne8-review` 19887fbb; `main` 776cd8f9 merged): this directory, the gate
  `../gates/n170_bounds_asks_noted.jl`, `../oracle-runs/ne8b-m384-q1` and `ne8b-m384-full` (f09d0c3); `ne8b-q1` (a27b455) and
  `ne8b-full` (1b654e2) before the recheck.
- **The recheck:** `writeup/reviews/2026-12-23-ne8b.md`; its probes are `../ne8b-review/` on `ne8-review`.
- **The setting:** the engine on (`prefs-on/`). The oracles run with it off, as users get the library.

## How to run

From the workspace's root, through `tools-local/onnode.sh`:

```
-c 24 -t 1:30:00 -m 90G -- env JOBS=22 bash wt/ne8b-exp/implementation/ne8b/table.sh <label>      # E-770: the standing test
-c 24 -t 3:00:00 -m 90G -- env JOBS=22 bash wt/ne8b-exp/implementation/ne8b/mutants.sh <label> [kind…]  # E-775: the test's own test
-c 12 -t 2:00:00 -m 50G -- bash wt/ne8b-exp/implementation/ne8b/stage.sh rows.sh <label>          # E-771: the corpus; cores.sh: the cores
-c 4 -t 1:30:00 -m 24G  -- bash wt/ne8b-exp/implementation/ne8b/gtab.sh <label>                    # E-772: precompile times
-c 2 -t 20:00 -m 12G    -- bash wt/ne8b-exp/implementation/ne8b/keepcost.sh <label>                # E-773: the cost, warm; stage.sh keepsize.sh: the image
```

**The standing test is `table.sh`.** Its last line is `VERDICT: PASS` or `VERDICT: FAIL <cases>`, and its exit code says
the same. It runs every case from the packages' images against a fresh check in the same final state. `FROM=source` runs the
checking session instead (415).
- **`expect.txt` names the only cases that may differ,** and how: `stricter`; `known <finding>`, a wrong acceptance that a finding
  records; `noanswer <package> | <text>`, a package refused at its own check, whose refusal has to say the text. A crash is not
  excused. A case that is right though it is expected to differ fails too, so its line goes.
- **It fails on the engine's own errors:** any "workload failed", any "the pass raised". So do `../ne8/rows.sh` and `cores.sh`.
  "workload failed" is seen only in a run that compiles the library.
- **It tests the keeping, not the engine.** Its oracle is a fresh check, so an error of the engine itself reads "same" (420, 427).

**Gate n170** (`../gates/n170_bounds_asks_noted.jl`, seconds): each place in `src/bounds.jl` that asks the world outside the noting
functions is named in `asks-allowed.txt`, with its count and the reason why it needs no note. Now 51 places of 43 kinds. A new place
fails. Its limit: it knows a question by its name, and sees none asked inside a compiler function (424, 426). The tool is the review's.

## What is kept, and why it is complete

**The rule: a kept verdict holds in a world where everything the check read answers as it did.**

A check is a function of the entries' code, which the image holds, and of what it reads. It reads in two ways only.

1. **What its frames read.** This is what Julia records as a frame's edges when it finishes the frame, and the globals its
   source names, which Julia finds by reading the source. Each inference of a frame leaves its edges in the frame's notes
   (`note_edges!`, after Julia's own `finishinfer!`).
   - So the list of forms is Julia's (`verify_method`), and what is kept is complete where Julia's own invalidation is.
   - `applicable`, `invoke`, `M.x`, `getglobal`, a generated function's expansion and a renamed import need no rule each.
2. **What the engine asks of its own.** Julia knows nothing of it, so it is noted where it is asked. Every such question of
   the engine goes through one of a few functions (`ask_lookup`, `ask_below`, `ask_meet`, `ask_declared!`, `julia_rtx`, `raise_kind`, `asked!`):
   lookups under the bound, tests of types that name an open set, another package's pass, a trusted declaration, which
   declared signature holds a call or the entry itself (rule 10, finding 423), the types an operation's method is read at.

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
  instance for another policy's method; a method that asserts its effects, or a generated one, of a package (below).

### Point 3: what the review left

- **A constant with a mutable value.** The check types by the constant's type or reads what Julia's inference reads. A
  replaced constant ends the verdict (`mutconstnew`, `mutconstin`). A field changed in place changes no answer of a check
  (`mutconst`: the fresh check accepts too).
- **Effects and exception types.** They come with Julia's result, so the edges behind the result cover them (`exct`,
  `raise`, `raisew`, `fold` in the R*Q* and R*P* packages; `exctown`, `fold`, `foldlost`).
- **`@assume_effects` in another owner's method: a wrong acceptance, fixed for the kept verdict.** Julia may evaluate such a
  call while it infers, and keeps no edge to what the evaluation read.
  - No question can name that, so an entry whose code reaches such a method outside Julia is **never sure**.
  - **A package's generated method is never sure either** (425). What its code asserts is not in the method, and what its
    generator read left no edge (426). The cost is below, E-770.
  - Found on the way: the engine folded such a call at precompile and refused it in a session (finding 421).

## Results, 2026-12-22

Compute nodes, QoS standby. Each log's header names its node, load, julia and TraitWorld.

### E-770: the table (`logs/table-r4.log`): VERDICT PASS

From the image, against a fresh check in the same final state.

| Cases | wrong acceptance | pass held wrongly | known (424) | stricter | same | no answer |
|---|---|---|---|---|---|---|
| the review of ne8's 125 | **0** (ne8: 29) | **0** (1) | 0 | 2 (3) | 120 | 3 |
| ne8's own, their calls on a branch: 31 | 0 | 0 | 0 | 0 | 31 | 0 |
| this stage's: 76 | 0 | 0 | 0 | 0 | 75 | 1 |
| the recheck's 105 with an answer, and 4 for `meet` and `passed` | **0** (1b654e2: 7 beside 424) | **0** (4) | 9 | 0 | 100 | 0 |

- **The recheck's cases** are `cases-review.jl` and `mkpkgs-review.py`. The 56 of its 161 with no answer are left out: their packages are
  refused at their own check. The numbers at 1b654e2 are its `table-v3`'s: 423 gave 2 and 4, 425 gave 2, 426 gave 3.
- **Known, 424:** VAp, VAppkg, VAq, VAr, VNc, VNcpkg, VNt, VNtpkg, VRp. Julia folds `Foo{HT}` with a trait bound and keeps no edge to the
  membership. It is Julia's, and a stage of its own.
- **Stricter:** `reviseentry`, `revisedelete` (417's second half, below).
- **No answer:** `bakedisa`, `bakedapplicable`, `hasmethodT`, `assumednest`: each one's package is refused at its precompile, with
  the text that `expect.txt` asks for.
- The same lines, case by case, on `wt/ne5r-julia` (`logs/table-r4-ne5r.log`).

**The cost of the rule for generated methods: checked again with no change.** The verdicts are the same; the entry is checked again in
each process.

| Cases with no change | 1b654e2 (`table-r3`) | f09d0c3 (`table-r4`) |
|---|---|---|
| the first 232 cases' 58 | 4, all of an asserted effect | **18** |
| with the recheck's: 85 | not measured | 29 |
| the cores' 76 passing entries (`keepcost`) | 0 | 0 |

- The 14 more: 12 load `RDep`, or a package on it, which exports a generated function `gent` that none of the 12 calls. Only that entry is checked again (by the
  counts: `RGeo`, with one such entry, gives the same 2). `RGen` and `RGeo` have a generated method of their own.
- So the cost is one entry's check for each entry that reaches a generated method, in each process. The rest of the package is held.
- **A narrower form, later:** read the generated code's own flags. That is for 425 alone; 426 would stay.

### E-771: the corpus and the cores: as before

- **Corpus** (`logs/rows-r4.log`): 198 of 206, FAIL F6A F6B P1 P2 YK. Line by line equal to the review's
  `../ne8-review/logs/rows-stage-w352.log`. Tripwire: 0 hits. The engine's own errors: none.
- **Cores** (`logs/cores-r4.log`): TableCore 10 pass, 4 refused, 7 not yet; ODECore 66, 2, 60. Entry by entry and fault by
  fault equal to `../ne8-review/logs/cores-stage-w352.log`, but for the order in which type variables are printed.
  Tripwire: 0 hits. The engine's own errors: 0.

### E-775: the table on an engine broken on purpose (`mutants.sh`; `logs/mutants-r4{a,b,c}.log`): as expected

Each mutant is a copy of the library with one kind of question dropped, or one rule. The table has to fail on it.

| Dropped | Wrong acceptances and passes held wrongly |
|---|---|
| lookup, julia, global, code | 78, 56, 41, 16 |
| asserted effects and generated methods; invoke; what the entry reads outside a frame | 13, 11, 7 |
| subtype | 6 (the cases of 423) |
| discharged, meet, passed, signature | 2, 1, 1, 1 |
| **residuals, trusted** | **0** |

The 9 cases of 424 are not counted.
- **`meet`** (packages `WMt`): the intersection of the bound's family `AbP{HT}` with `Cc{<:Base.Equatable}` is empty until `HT` is a
  member. The subtype's answer stays false, so only the meet's answer changes.
- **`passed`** (packages `WPa`, `WPb`, `WPc`): the entry calls `WPa`'s function at `WPb`'s method. `WPa`'s pass ends, and `WPb`'s, which
  discharges the method, stands.

**Questions that never decide alone: `trusted` and `residuals`.** By reading; the cores' counts agree (`logs/keepcost-r4.log`: 51
`trusted`, 0 `residuals`).
- `trusted` asks whether a function's declarations are trusted. That is always so for Julia's own, and for a package only by the mark
  `__tw_check_passed__`. Only the present check sets the mark; with the engine on nothing does. So the answer never changes.
- `residuals` is asked only behind a trusted declaration of a package. With the engine on there is none, so it is never asked.
- Both matter once the engine sets the mark. Then each needs a case, and `mutants.sh` says so: it fails when one of the two is caught.

### E-772: the precompile time (`logs/gtab-r3.log`)

With the check, four runs each, the three libraries alternating on one node.

| | ne7 fcf25c3 (keeps nothing) | ne8 13ec341 | ne8b 1b654e2 |
|---|---|---|---|
| TableCore | 4.3, 4.2, 4.2, 4.3 s | 4.3, 4.3, 4.3, 4.3 s | 4.3, 4.5, 4.3, 4.3 s |
| ODECore | 14.8, 15.4, 14.9, 14.9 s | 15.3, 15.1, 14.8, 14.9 s | 14.9, 14.9, 14.9, 14.8 s |

No difference. Not run again at f09d0c3, which adds one question for each entry of a declared function. Neither core passes as a whole, so these runs note every question but keep none. E-773 has the keeping.

### E-773: the cost of keeping, over the cores' passing entries

| | ODECore, 66 entries | TableCore, 10 entries |
|---|---|---|
| questions kept | 265 | 433 |
| the check, warm; keeping too (`logs/keepcost-r4.log`) | 39 to 40 ms; 47 to 48 ms | 7 ms; 11 ms |
| whether it holds: no lookup cached; again | 3.1 to 3.2 ms; 0.35 to 0.37 ms | 9.4 ms; 0.56 to 0.58 ms |
| the first question's time in a new process, with its compilation (`logs/keepsize-r4.log`) | 17.1 to 17.3 ms (ne8: 13.7 to 15.0) | not measured |
| the image (`keepsize-r4.log`) | 385,000 bytes; 523,432 with it: 138 kB more (ne8: 131 kB) | not measured |
| the load, alternating | 2.6 ms; 2.7 to 2.8 ms with it | not measured |
| entries not sure | 0 | 0 |

The library's image with the engine: 24.93 MB at 1b654e2 (ne8 on the same julia: 24.39 MB). ne8's numbers in the third and fourth rows
are its README's, on ne5r-julia; they were not run again side by side.

### The oracles (engine off, as users get the library): every failure known

On `wt/m384-julia` 91711cfeda, `next`, which the merge meets, and TraitWorld f09d0c3: `../oracle-runs/ne8b-m384-full` (the full matrix)
and `ne8b-m384-q1` (`--quick`).
- Gates 182 pass, 1 known (289); n160, n170 and n175 pass. Corpus 189 of 206, 17 expected failures. lib 1 known (309); suites,
  base, scan, record: known only; mbuilds and sagc pass.
- Every oracle's failing items are, line by line, those of `../oracle-runs/merge-m384-m1` (`main` before this stage); its gates
  are the same with n170 added.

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

## Before the engine's switch

- **415**, above: a session that checked a package never asks its own passes again.
- **427. A package's declared function is typed by its declaration, though the package's pass has ended and is refused.** A new module's
  `d(x::T)::Int where {T<:Base.Equatable} = dec(x)` is accepted, and `d(HT(1))` raises (the recheck's `trusted-ne8r-tw.log`). A fresh
  check accepts it too, so the table says "same" (`dcopenpkg`).
  - *By reading:* the call is at an open value, where the engine takes the declared result and asks nothing of the owner's pass. At
    concrete types the call is an obligation and asks `passed`. The mark `__tw_check_passed__` is not what decides.
  - *Proposal, not tried:* ask `passed` at a package's declared function as at an undeclared one.
- **420**, below.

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
- **Settled after the recheck:** 423, 425, 428; 426 for the engine's kept verdict only.
  - **423.** `check_bounds` asked at the entry which declared signature holds it (rule 10) and did not note the question. Now it does.
    An error there, or where a trusted declaration's result is read, was dropped in silence, and rule 10 with it. Now it
    makes the entry "not yet".
  - **426** stands in Julia: a session keeps the old value of a generator that read a membership.
- **424** stands: Julia's, a stage of its own. Its 9 cases are in the table as known.
- **417, the second half, stands.** An entry redefined in the session is "not read", so a dependent is refused though the new
  method passes. Not simply settled: the new method is no entry until the package is checked again.
- **420. A negative type test about an open set, at an open value, is folded.** `e(x::Wr{T}) where {T<:Base.Equatable} =
  x isa Base.Equatable ? "s" : 1` passes, since `Wr{T}` is no member. After `@implement Base.Equatable Wr{Int}` a fresh check
  still passes, and `e(Wr(1))` raises. **A wrong acceptance of the engine**, in the checking session as from an image
  (E-774: `testtype.jl`, `logs/testtype-r3.log`). The rule: a set is open, so the generalization's non-membership says nothing
  of its instances. It reaches further than `isa` (the recheck's `reach420.log`): `<:`, `applicable`, a method's bound. So the fix belongs
  where a lookup or a meet at a generalization answers "none", not in `test_answer`. Not fixed.
- **421. An asserted effect was evaluated at precompile and refused in a session.** `_build_base()` overlays Base in a session,
  where Julia then refuses the evaluation of a call of unknown effects. Fixed here on the session's side.
- **422. An operation's method with an untyped argument is read at the operation's types only where the member is a pattern**
  (`Col{T}` for `T3{T}`). At a plain member (`sop(a::T2, n)` of a trait with no inputs) `n` is read as `Any`, and the entry
  is refused. A false refusal, in a session too: `_member_instance_at` returns nothing there. The recheck has a
  log (`none-VSh.log`), and calls it common code. Not fixed.

## Rule choices

Mine, each where users see it (with the engine on):

1. **A package passes only where every checked module of it does.** One refused submodule (in warn mode) ends the pass for all.
2. **An entry whose code reaches a package's method with an asserted effect, or a package's generated method, is checked again in
   each process.** A cost, never a wrong answer.
3. **An evaluation by an asserted effect over a call of no known effects is refused at precompile**, as in a session (421). A
   package that relied on it was accepted at its precompile before.
4. **A constant redefined to a value that inference reads alike ends nothing.**
5. **A package refused at one check passes again at the next, once a later method repairs it** (417's first half).
6. **An entry replaced or deleted since discharges nothing:** what only it read is not read.

## Errors on the way

- **The engine's own errors hide behind "not yet".** A helper named `sub` was shadowed by a local variable. The pass raised,
  each such entry was "not yet", as it had been, and the cores' counts stayed 66, 2 and 60. Only the faults' text showed it.
  So `table.sh`, `rows.sh` and `cores.sh` fail on such an error, and the cores were compared fault by fault.
- **A closure in a hot memo** cost ODECore 1.72 s of warm check in place of 1.17 s, seen first as 2 s of precompile and located
  by a profile. It is 1.19 s without it.

## Probed, reasoned, not run

- **Probed:** every case of the table, on two julias; each kind of question dropped; the corpus; the cores; the costs.
- **Reasoned only:**
  - that Julia's edges are complete: it is Julia's own invariant;
  - that every question of the engine's own goes through the noting functions. Gate n170
    finds the places by name; that an allowed place needs no note is by reading (the review's and mine);
  - that a trait's contract does not change after its declaration, so no question asks it;
  - which methods are entries is fixed at the package's end.
- **Weak cases:** `limited` ends in an entry that passes again, so it shows that the entry is checked again and not a refusal.
  `ROpV` and `ROpW` (a declared signature held by another argument's membership) are accepted in both checks for the same reason.
- **Not run:** a package of a real size that passes as a whole (none exists); a dependency in another version (the review's
  `ver-r1.log` stands: Julia's own staleness); gate n36 with the engine on (fails before and after ne8, by the review).
