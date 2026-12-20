# w336b: the cache invariant, the existential test below a Union, a Union of sets (open issues 342, 347, 348; C-197, C-198; E-698 to E-700)

The stage that finishes [stage w336](../w336/README.md) before its merge, from [its review](../../../writeup/reviews/2026-12-20-w336.md)
(design branch `w336-review` e146f2e; its probes in [`../w336-review/`](../w336-review/README.md)): F2 (C-197's
remainder), F3 (open issue 348, the main session's rule choice), F1 and F6 (open issues 342, 347 and C-198: the cache
invariant), F4 and F5 (restated here, §6). Written while the design documents are paused (`CLAUDE.md`): no reference,
open issue, registry row or evidence row; the findings and rule choices are in §7 and §8.

- **Where each case was** (§2): reflection's, inference's and a precompile hint's method matching made cache entries
  through `cache_method` with no question to the member's check, so a later dynamic call was served without a miss
  (342); Julia's compileable signature made those entries wider than the call (`Tuple{typeof(nsp), Grow}`), so a
  member's first use was served by another member's entry (C-198) or by an entry made before the failure that the queue's
  failure does not reach (347's entry); below a `Union`, the walk asked the whole match whether it holds with no
  membership at all (C-197's remainder) and asked every set of a `Union` of sets (348).
- **The fix** (julia `w336b` 269f81d4c9, f4e88f8980, off `w336` d43528698c; `src/gf.c` only), §3: the cache invariant
  in `cache_method`, the one function that makes method-cache entries; the match's static parameters in the walk, free
  ones read at their bounds; a `Union` of sets as alternatives.
- **Not closed** (§2, finding 352): `../w336-review/prog/nsp347.jl nspfirst` still returns `1.5`. No cache entry is made
  or serves FW any more; the value comes from code compiled in the compile whose queue fails the member, run in the
  statement that compiled it (`dbg/thunk.jl`). A fault of the queue's ending of stale code, not of the cache: compiler
  C-199.
- **Status:** built and checked; stopped before the merge, for the review. Gates n139 to n141 fail on `next` and on
  `w336` and pass on the fix (§4). TraitWorld unchanged (`unified` 47e4f2b, worktree `wt/w336b-tw`: the workspace's
  `TraitWorld` checkout moved to 6243555 during the stage).

## How to run

From the workspace root, `source env.sh`, on a compute node (`tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- …`):

    bash experiments/implementation/w336b/session.sh <label> <julia tree> <library tree> [way ...]   # E-698, logs/cases-<label>.log
    bash experiments/implementation/w336b/builds.sh <label> <julia tree> <library tree> [way ...]    # E-698, logs/builds-<label>.log
    bash experiments/implementation/w336b/gates.sh <label> <julia tree> <library tree>               # E-699, n139 to n141, logs/gates-<label>.log
    bash experiments/implementation/w336b/cost.sh <label> <library tree> <julia tree> ...            # E-700, logs/cost-<label>.log
    bash experiments/implementation/w336b/dbg/thunk.sh <julia tree> <library tree> <label>           # finding 352, logs/thunk-<label>.log
    experiments/tools/oracles/oracles.sh <julia tree> <label> [--quick]                             # E-699 (OUT=…/w336b/oracles-*, LIB=wt/w336b-tw)

- `prog/cases.jl <way>`: each way in a process of its own, its statements at top level as in the REPL, the calls that
  must reach dispatch made by `Base.invokelatest` (a closure handed to `run1` is inferred, and a call inside it would be
  noted by inference rather than served by the cache: `logs/cases-*-closure.log`, the first run, where the reflection
  ways raised on every build). `session.sh` also runs the review's `../w336-review/prog/nsp347.jl nspfirst`, twice.
- `prog/cases_build.jl`: ways as a trimmed program, the way read from `W336B_WAY`; `prog/dispatchcost.jl`: the review's
  dispatch case with a fourth shape, `atset` (§5).
- The builds named: `next` 0d77133d45 (`julia-next`; it was rebuilt at d6bdd51ceb during the stage, and the cost run
  measured that build), `w336` d43528698c (`wt/w336b-base-julia`, seeded from the fix's tree and built for the costs and
  the gates), the fix 269f81d4c9 (`wt/w336-julia`, branch `w336b`; its logs say `d43528698c*`, the build made before the
  commit, the same source) and f4e88f8980 (a promise for the static check of GC roots, no change to what runs; the full
  oracles). Each log's header names its build.

## 1. The probe table (E-698)

`FW{P}` is a member of `Grow` whose `gsz` returns `1.5` where `::Int` is declared (its check fails) and of `Named`
(passes); `GW{P}` of `Grow` (passes); `BW{P}` fails both; `VG{P} <: AbstractVector{Int}` fails `Grow`; `VP{P} <:
AbstractVector{Int}` fails `PGrow{Float64}`. `logs/cases-next.log`, `logs/cases-w336.log` (both with TraitWorld 47e4f2b,
before `next` moved), `logs/cases-fix.log` (grep `cases: <way>:`). "dynamic" is a call by `invokelatest`.

| Way | The rule | `next` 0d77133d45 | `w336` d43528698c | The fix |
|---|---|---|---|---|
| `ct342`, `which342`, `rt342`, `pc342`: `code_typed`, `which`, `Base.return_types`, `precompile` at `tv(::FW{Int})`, then `tv(FW(3))` dynamic | no entry serves a member whose check has not passed: FW's `ImplementError` | `1.5`, again `1.5`; FW never asked | the same | `ImplementError`, again |
| `ctnest342`: `code_typed(vecel, (Vector{FW{Int}},))`, then the call | the same | `1.5` | `1.5` | `ImplementError` |
| `ctnsp342`: `code_typed(nsp, (FW{Int},))` at `nsp(@nospecialize(x::Grow))`, then the call | the same | entry `Tuple{typeof(nsp), Grow}`; the assertion's `TypeError` | the same | no entry; `ImplementError` |
| `nspwide` (C-198): `nspg` (inferred at GW), then `nsp(FW(3))` dynamic | an entry is never wider than its call at a set's position | entry `Tuple{typeof(nsp), Grow}`; `TypeError`; FW never asked | the same | no entry; `ImplementError` |
| `nspalt`: `nspf`, then `nsp(GW(3))` dynamic, then `nsp(FW(3))` dynamic | the same | `TypeError`, `2`, `TypeError` | `ImplementError`, `2`, `TypeError` (entry `Tuple{typeof(nsp), Grow}`) | `ImplementError`, `2`, `ImplementError` (entry `Tuple{typeof(nsp), GW{Int64}}`) |
| `vawide`: `va(GW, GW)` inferred, then `va(GW, FW)` dynamic | the same | `ImplementError` | the same (entry `Tuple{typeof(va), GW{Int64}, Vararg{GW{Int64}}}`) | `ImplementError` (no entry) |
| `boxwide`: `Dynamic{Grow}(GW)` inferred, then `Dynamic{Grow}(FW)` dynamic | the same | `ImplementError` | the same | the same |
| `nsp347.jl nspfirst` (347), twice | FW's `ImplementError`; code inferred `Int64` never returns `1.5` | entry `Tuple{typeof(nsp), Grow}` live before and after; `1.5`, again `1.5` | the same | **no entry before or after; `1.5`, again `1.5`** (finding 352) |
| `c197`: `uv2(x::Union{AbstractVector{T}, Grow}, y::Grow) where T` at `(VG{Int}(), GW(3))` | the match goes through `AbstractVector{Int}`: no membership at `x`; `3` | `3`, `3`, dynamic `3` | VG's `ImplementError` (the review's F2) | `3`, `3`, `3`; VG never asked |
| `c197ctl`: the same with no type variable | `3` | `3` | `3` | `3` |
| `uvbound`: `uv3(x::Union{AbstractVector{T}, Grow}, y::Vector{T}) where T` at `(VG{Int}(), [1.0])` | `T = Float64` from `y`: the match goes through `Grow` at `x`: VG's `ImplementError` | `2`, VG never asked | `ImplementError` | `ImplementError` |
| `uvboundok`: the same at `(VG{Int}(), [1])` | `T = Int`: `2` | `2` | `2` | `2` |
| `uvlocal`, `uvlocaldyn`: `pv2(x::Union{AbstractVector{T}, PGrow{T}}) where T` at `VP{Int}`, `T` bound only by that place | `AbstractVector{Int}` for some `T`: `1` | `1` | `1` | `1` |
| `twosets`, `twosetsdyn`: `un(x::Union{Grow, Named})` at `FW` (fails `Grow`, passes `Named`), inferred and dynamic | 348: rests on `Named`: `1` | `1`; FW never asked | FW's `ImplementError` (the review's F3) | `1`; `Grow` failed, `Named` passed |
| `twosetsnest`: `unv(v::Vector{<:Union{Grow, Named}})` at `[FW(3)]` | `2` | `2` | `ImplementError` | `2` |
| `twosetsfail`: `un` at `BW` (fails both) | BW's `ImplementError` | `1`, BW never asked | BW's at `Grow` | BW's at `Named` (the last alternative's) |
| `good`: GW through every way (reflection first, `nsp`, `va`, the box, `un`, `unv`) | `2`, … | `tv 2; nspg 2; nsp 2; va 2; box; un 1; unv 2` | the same | the same; `nsp`'s entry `Tuple{typeof(nsp), GW{Int64}}` |

The trimmed builds (`builds.sh`; `logs/builds-w336.log`; on the fix, gate n141's log `logs/gates-fix-n141.log`):

| Way | `next` (gate n141, `logs/gates-next.log`) | `w336` | The fix |
|---|---|---|---|
| `nspw` `nsp(FW(n))` | refused, FW named | refused, FW named (4 errors) | refused, FW named (4 errors) |
| `uvbound` | builds, prints `2` | refused, VG named | refused, VG named |
| `twosetsfail` | builds, prints `1` | refused, BW named | refused, BW named |
| `twosets` `un(FW(n))` | builds, `1` | **refused**, FW named | builds, `1` |
| `c197` | builds, `3` | **refused**, VG named | builds, `3` |
| `good` | builds, `5` | builds, `5` | builds, `5` |

## 2. Where it was

On `w336` d43528698c, `src/gf.c`:

- **342 (reflection):** `ml_matches` with `cache_result` (`jl_matching_methods`, which `code_typed`, `which`,
  `Base.return_types` reach) and `jl_method_match_to_mi` with `mt_cache` (`precompile`) insert an entry for a dispatch
  tuple with one match through `cache_method`. Nothing there asks whether the member the match rests on has passed its
  check, and reflection notes no use, so no check runs; the later dynamic call hits the entry and dispatch never misses,
  so it never asks the hook.
- **The wide entry (C-198, 347):** `cache_method` caches at Julia's compileable signature where no guard is needed
  (`jl_compilation_sig`: a `@nospecialize` argument at its declared type, a vararg's tail), so an entry made for GW's
  call, or for FW's call before its check, is `Tuple{typeof(nsp), Grow}` and serves every member of `Grow`.
  - In `nspwide` and `nspalt` (C-198) GW's call makes it after GW passes; FW's first dynamic call is served by it.
  - In `nsp347.jl` (347) it is made **by the inference of the file's top-level block**: the block holds a loop, so it is
    compiled as a thunk (`jl_toplevel_eval_flex`, `has_loops`) and inferred before it runs, and `run1(nspf, 3)` in it
    infers `nspf`, whose call `nsp(FW{Int64})` is matched by `ml_matches` with `cache_result`. That is the entry with min
    world 41191 the review found before the first use (on the fix: no entry, `logs/cases-fix.log`). FW's check fails in
    the queue, whose failure ends only the entries naming FW (`member_hook_uncache_member`; the call's types are not known
    there), and the wide entry names `Grow`.
- **C-197's remainder (F2):** below a `Union`, where a member of it holds no set but a type variable of the signature,
  `member_pairs_at` asked the whole match whether it holds with no membership at all (`jl_subtype_declared`); `uv2`'s
  match needs GW's membership at `y`, so the answer was no, and VG was asked at `x`.
- **348 (F3):** `member_pairs_at` walked every member of the `Union` that holds a set and noted each pair where the type
  is in the set: FW was asked at `Grow` and at `Named`.
- **347's `1.5`, once the entry is gone** (finding 352; `dbg/thunk.jl`, `logs/thunk-fix1*.log`): `func() = (for i in
  1:1; end; run1(nspf, 3))`, called at top level, returns `1.5`, and again in the same statement; `FW at Grow` reads
  `failed` right after the first call, every CodeInstance of `func`, `run1` and `nspf` is ended (`[41094:41093]`), and no
  new one is made; dispatch is never asked (`at dispatch 0`). The same call in the next top-level statement compiles
  again and raises (`functhen`: `[41094:inf]` new, `at dispatch 1`). The same with an argument (`funca`), without
  `run1`'s `try` (`func2`), and as a top-level block with a loop (`loop`). Interpreted, the call raises (`plain`). So the
  code compiled in the compile whose queue fails the member is run, and the failure's ending (`member_failed_user`,
  `jl_type_infer_policy`'s inference again) does not reach the compile that is in progress. Not located further within
  the stage's budget.

## 3. The fix

julia `w336b` 269f81d4c9 and f4e88f8980, off `w336` d43528698c; `src/gf.c` only. The rules of compiler §10.4, §7.6 and
traits §5.10, with the review's F2 proposal and open issue 348's rule choice (§8).

- **The cache invariant** (compiler §10.4; open issues 342, 347, C-198): no method-cache entry serves a member whose
  check has not passed, since dispatch asks the hook only at a miss. `cache_method` makes every entry, whoever asks for it
  (dispatch's miss after the hook, inference's and reflection's matching, a precompile hint, `invoke`'s cache), so the
  rule is there: where the member hook is installed and the method's signature names a set (or the call is the box's
  constructor),
  - `member_cache_allowed`: the pairs the match rests on (`member_pairs_at`, with the box's), each passed by the answers
    kept, or no entry is made (the instance is returned all the same; the next dynamic call misses and asks the hook);
  - the entry is the call's own types (`cache_with_orig`), never Julia's wider compileable signature, so no member's
    first use is served by another member's entry. The instance stays the compileable signature's.
  - Plain code: with no trait package loaded the hook is not installed and none of this runs; beside the library, a
    method whose signature names no set reads one bit more at a miss (`jl_has_open_set_in`), and `box_constructor_set`.
- **The existential test below a `Union`** (C-197, F2): the match's static parameters are passed into the walk
  (dispatch's `matc->sparams`, `cache_method`'s `sparams`, else computed once by `jl_type_intersection_env`).
  `member_union_holds` reads a member of the `Union` that holds a type variable of the signature at those parameters: a
  variable the match fixes and that occurs elsewhere in the signature is substituted; one the match leaves free, or one
  that only this place binds, is read at its bounds (the member wrapped in it: is there a value). `jl_subtype_declared`
  on the whole match is gone but for an inferred call's type with free variables.
- **A `Union` of sets** (348): where two or more members of the `Union` hold a set the call's type falls under, the walk
  pushes them as alternatives (`member_pairs_alternatives`: the pair `(nothing, alternatives)`, each alternative its own
  pairs; none where one alternative needs no membership). By the answers kept (`member_list_holds`,
  `member_list_failed`): dispatch (`member_hook_at_list`) asks nothing where an alternative holds, else asks each
  alternative with no kept failure in the `Union`'s order until one holds, the last one's failure raised; inference
  (`member_note_list`) notes nothing where one holds, else the pairs of the alternatives with no kept failure (the call is
  left to dispatch where every alternative failed); the cache invariant reads the same.

## 4. The gates (E-699)

In `../gates/`, run by `gates.sh` from this tree (`logs/gates-next.log`, `logs/gates-w336.log`, `logs/gates-fix1-noimagecheck.log`,
`logs/gates-fix-n141.log`):

| Gate | What it pins | `next` 0d77133d45 | `w336` d43528698c | The fix |
|---|---|---|---|---|
| `n139_member_cache_invariant_session` | the reflection ways, `nspwide`, `nspalt`, `boxwide` raise FW's `ImplementError` (first call and again); `nsp347.jl nspfirst`: no entry live after the failure | FAIL: `1.5`, `TypeError`, the wide entry | FAIL: `1.5`, `TypeError`, the wide entry | PASS (22 s) |
| `n140_member_union_session` | `uv2`, `uw2`, `uv3` at `[1]`, `pv2`, `un` and `unv` at FW return as on `next`, inferred, again and dynamic; `good`; `uv3` at `[1.0]` and `un` at BW raise the member's `ImplementError` | FAIL: `uvbound`, `twosetsfail` return | FAIL: `c197`, `twosets`, `twosetsnest` raise | PASS (11 s) |
| `n141_member_union_build` | trimmed builds, the library from its image: `nspw`, `uvbound`, `twosetsfail` refused with the member named; `twosets`, `c197`, `good` build and print `1`, `3`, `5` | FAIL: `uvbound`, `twosetsfail` build | FAIL: `twosets`, `c197` refused | PASS (458 s) |

n139 does not pin what `nspfirst` returns (finding 352). On the fix n139 and n140 are from `logs/gates-fix1-noimagecheck.log`,
whose n141 ran before `prog/cases_build.jl` reported where the build's process loaded the library from (every way as in
`logs/gates-fix-n141.log`, the gate failing on that report alone); `logs/gates-next.log`'s n141 ran before that report too,
and fails on `uvbound` and `twosetsfail` besides. The `good` line of `logs/cases-next.log` and `logs/cases-w336.log` holds
a control removed afterwards (`uv2` at `(GW, GW)`: a `MethodError` of the program).

## 4a. The oracles (E-699)

`experiments/tools/oracles/oracles.sh` from this tree, `LIB=wt/w336b-tw` (TraitWorld 47e4f2b), its gates n139 to n141 among
the gates in force:

- **The quick run on 269f81d4c9** (`oracles-quick/summary.md`): corpus KNOWN (98 of 103); gates FAIL: n141 only (the
  build program did not report where the library was loaded from, fixed in the program; n75 known, 289); record KNOWN(299,
  308) with 703 lines; sagc FAIL: 1 finding (`gf.c`: the box's member pushed by the cache invariant, not rooted), fixed by
  a promise in f4e88f8980 (`oracles-sagc/summary.md`: 0 findings).
- **The full matrix on the head f4e88f8980** (`oracles-full/summary.md`, 851 s, 16 cores): corpus KNOWN (98 of 103); gates
  KNOWN(289), 179 passed and 1 failed (`n75`; n139 to n141 pass); lib KNOWN(309), 25 of 26; suites KNOWN(E-373), the ODE
  port's suite passes; the four trimmed builds PASS (0 errors, outputs and PNGs equal); base KNOWN(304), every count as on
  `w336` (`Compiler/inference` 1,846 passed, 10 broken; `subtype` 317,568; `core` 7,354,041); scan KNOWN(301, E-615);
  record KNOWN(299, 308) with 703 lines; sagc PASS (`gf.c`: 0 findings). No new `FAIL`.

## 5. The costs (E-700)

`cost.sh` (`logs/cost-ab.log`): the three builds alternating process by process, K = 5 rounds per shape, N = 4000 first
calls each (ms; minimum, median, maximum), TraitWorld 47e4f2b; compute node csp14c01, 4 cores, the node's load 36 to 60
(other jobs). `next` here is `julia-next` as rebuilt at d6bdd51ceb during the stage; `w336` is d43528698c built in
`wt/w336b-base-julia`; the fix is 269f81d4c9 (the logs' `d43528698c*`).

| Shape | `next` d6bdd51ceb | `w336` d43528698c | The fix |
|---|---|---|---|
| no trait package, `flat` `h(Val(i))` | 34.2, 34.5, 34.7 | 36.6, 37.2, 37.3 | 35.3, 35.9, 36.6 |
| no trait package, `nested` `h(([i], (i, Val(i))))` | 36.2, 36.3, 37.0 | 38.6, 39.4, 39.7 | 37.3, 37.7, 38.0 |
| library, `atset` `hs(GW(1), Val(i))`: a miss of a method at a set (the stage's second walk at each insertion) | 55.4, 58.5, 59.9 | 56.8, 57.6, 58.1 | 56.6, 57.2, 61.5 |
| library, `nested` | 47.3, 51.9, 53.4 | 46.8, 53.4, 53.8 | 48.5, 51.9, 52.9 |
| library, `nofree` `h((Ref(i), (i, Val(i))))` | 42.4, 50.3, 53.4 | 47.8, 52.7, 55.1 | 41.4, 52.3, 52.4 |
| library, `flat` | 43.9, 49.9, 51.8 | 49.0, 49.5, 50.2 | 36.4, 48.4, 48.5 |

- **Plain code with no trait package:** none of the stage runs (no hook is installed). The fix is between `next` and
  `w336` on both shapes; the three builds differ by a few percent whatever runs (as E-695 found for `w336`).
- **Plain dispatch beside the library, and a method at a set:** the fix is within the runs' spread of `w336` at every
  shape, `atset` included, where each miss makes the pairs' walk a second time (`member_cache_allowed`) and reads the
  answers under the state lock. The second loop of the same calls (hits): 1.4 to 3.5 ms on every build.
- **The invalidation-heavy load** (TraitWorld, TraitCSV, TraitTables, TraitMakie from their images, with Julia's
  invalidation log; three runs per build, alternating): 179 log entries, 12 method insertions and no member check on
  every run of every build; loaded in 0.40 to 0.52 s on `next`, 0.40 to 0.50 on `w336`, 0.41 to 0.66 on the fix (one
  session each; the counts are the measure).
- **What is not measured here:** a method at a set called at many member types: each type misses once where one wide
  entry served all, and each member's check runs at its first use. That is the rule (a member's first use asks its
  check), not the invariant's overhead; no case of a port was timed.
- **The stop rule** (plain code pays): not met.

## 6. The review's F4 and F5, restated

- **Open issue 343's cost** (F4; E-695): the "+9 %" of `../w336/README.md` §6 is not the lookup's cost. The two builds
  differ by several percent on that case whatever the hook does: with no trait package, where none of w336's code runs,
  the fix was the faster (`../w336-review/logs/costcause-without.log`); with the library, `flat`, where w336 makes no
  lookup, differed as much as `nested` (`../w336-review/logs/costcause-ab.log`). The lookup's own share is the profile's:
  `_gf_invoke_lookup` 1.33 % of samples on `next` and 2.15 % on w336 (`../w336/logs/perf-*-nested.txt`). Its reach:
  `Int64` holds 16 membership entries on its chain once the library is loaded (`../w336/logs/members-on-chains.log`), so a
  miss whose argument types hold an `Int64` anywhere below their top makes the lookup.
- **337's claim** (F5): "every entry serving the call ends" held for the entries a failure's walk reaches; it named
  neither open issue 347 (a wide entry made before the first use, not reached by the queue's failure) nor C-198 (a wide
  entry made again by a passing member's call). This stage closes both for the cache (§1): no entry is made wider than its
  call or for an unchecked member. 347's value is not closed (finding 352).

## 7. Findings

- **351** (fixed on this branch): the cache invariant. Open issues 342 (every reflection way), C-198 (`nspwide`,
  `nspalt`) and 347's entry are closed: no entry is made for a member whose check has not passed, and an entry of a
  method at a set is the call's own types. 347's wide entry was made by the inference of the file's top-level block (a
  block with a loop is compiled as a thunk), through `ml_matches` with `cache_result`, at Julia's compileable signature (§2).
- **352** (open, the triaged class: a wrong value in a session; compiler C-199): code compiled in the compile whose
  queue fails a member runs in the statement that compiled it: `func() = (for i in 1:1; end; run1(nspf, 3))` and
  `nsp347.jl nspfirst` return `1.5` after FW's check failed, with no cache entry and every CodeInstance involved ended; the
  next statement's call raises. The instance `nsp(::Grow)` is inferred `Int64`, so a caller compiled to take it unboxed
  would read the wrong bits. Case: `dbg/thunk.jl` (`logs/thunk-fix1*.log`), `../w336-review/prog/nsp347.jl nspfirst`.
  The rule it breaks is compiler §10.4 (a use that failed its check is inferred again, left to dispatch, before the code
  runs); no new rule is needed. Proposal: locate where the compile in progress keeps the code the drain ended
  (`jl_compile_method_internal` after `jl_type_infer_policy`'s inference again), and compile from the new inference.
- **353** (recorded, no wrong value): the existential test's limits. A type variable that the match fixes and that
  occurs elsewhere in the signature is read at the match's binding; where that other place binds it loosely (a `Union`, a
  `<:`), another binding could let the call's type fall under the member, and the member is asked where the rule would
  not (a raise where `next` returns, as F2's). A `Union` that occurs at two places as one object counts as occurring
  elsewhere. No case of either was written.

## 8. Rule choices

- **Open issue 348** (the main session's choice, mine, `writeup/record/findings.md` §3): a call matched through a
  `Union` of sets rests on any one member of the `Union` that holds for the argument with no failed membership. Built as
  stated: `un(x::Union{Grow, Named})` at FW returns `1`, in a session and a binary.
- **Which failure a `Union` of sets raises** (mine, this stage): where every alternative fails, dispatch raises the last
  alternative's failure in the `Union`'s order (`twosetsfail`: BW's failure at `Named`; at `Grow` on `w336`); an
  alternative whose failure is kept is passed over.
- **The existential test's form** (mine, this stage; the review's F2 proposal made precise): a type variable of the
  signature in a member of the `Union` that holds no set is read at the match's static parameter where the match fixes it
  and it occurs elsewhere in the signature, and at its bounds where the match leaves it free or only that place binds it
  (`pv2`'s `T`), so the answer does not depend on which member subtyping tried first.
- **The cache invariant's form** (mine, this stage): the entry of any method whose signature names a set is the call's
  own types at every position, not only at the set's; no entry is made for an unchecked member by any path, inference's
  own matching included. What users see: no value changes; a method at a set called at many types keeps one entry per
  call type (§5).

## Dated results

| Date | Build | Result |
|---|---|---|
| 2026-12-20 | `next` 0d77133d45, `w336` d43528698c | the probe table of §1; reflection's entries serve a never-checked member (`1.5`); the wide entries (`TypeError`, `1.5`); `w336` raises at `uv2` and `un`; n139 to n141 FAIL |
| 2026-12-20 | julia `w336b` 269f81d4c9 (logs `d43528698c*`) | every reflection way, `nspwide`, `nspalt` raise; no wide entry; `uv2` `3`, `un` `1`; `nsp347.jl nspfirst` `1.5` (finding 352); n139 to n141 PASS; the costs within `w336`'s spread |
| 2026-12-20 | julia `w336b` f4e88f8980 | the full oracles: every verdict known, 179 gates passed (n75 known), sagc PASS |
