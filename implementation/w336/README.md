# w336: a member at a composite position of a method's signature, and a failure's wider cache entries (open issues 336, 337; E-687 to E-689)

A priority stage for [open issues 336 and 337](../../../writeup/open-issues.md#5-implementation-and-measurements), found
by [the review of stage w316](../../../writeup/reviews/2026-12-20-w316.md) (F1, F2; E-680): two wrong results of one
family. A member whose check failed returned its own result (`1.5` from `gsz`, declared `::Int`) through a path where
the member hook was never asked.

- **Where it was** (§2):
  - **336:** `jl_member_note_use` (inference) and `member_hook_at_method` (dispatch's and `invoke`'s miss), in
    `src/gf.c`, read a method's signature position by position and skipped every position whose type is not a set's
    datatype. A member inside a `Union`, a `Tuple`, a type's parameter or an intersection was never noted or asked.
    Dispatch's miss also looked for a member at the top of the call's types only (`member_hook_at_dispatch`).
  - **337:** `member_hook_uncache` ended the cache entries whose signature equals the call's types. Inference's own
    method matching (`ml_matches` with `cache_result`) caches the call at Julia's compileable signature, wider than the
    call's types at a vararg's tail (`Tuple{typeof(va), FW{Int64}, Vararg{Grow}}`) and at a `@nospecialize` argument
    (`Tuple{typeof(nsp), Grow}`). That entry survived the failure, and dispatch was served by it without a miss.
- **The fix** (julia `w336` 8bd4cc0771, fe33fd4d31, af33057c89, d43528698c, §3), the rules of compiler §10.4, §7.6 and traits §5.10
  applied, no rule changed:
  - the members a call's match rests on are found at any depth of the method's signature, at inference and at
    dispatch's and `invoke`'s miss; dispatch's miss looks for a member at any depth of the call's types;
  - a failure ends every live cache entry whose signature the call's types are a subtype of, and the check's own
    entries that name the member at any depth.
- **Found, not fixed** (§7): a call made by dispatch after reflection inferred it is served by the entry reflection's
  method matching made, and its member is never checked: `code_typed(tv, (FW{Int},))`, then `tv(FW(3))` at top level,
  returns `1.5` on `next` and on the fix ([open issue 342](../../../writeup/open-issues.md#5-implementation-and-measurements)).
- **Status:** built and checked; stopped before the merge, for the review. Gates n136 to n138 fail on `next` and pass
  on the fix (§4). TraitWorld unchanged (`unified` 47e4f2b; no library tree made).

## How to run

From the workspace root, `source env.sh`, on a compute node (`tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- …`):

    bash experiments/implementation/w336/session.sh <label> <julia tree> <library tree> [way ...]  # E-687, logs/positions-<label>.log
    bash experiments/implementation/w336/extras.sh <label> <julia tree> <library tree>             # E-687, logs/extra-, reflect-, vacache-<label>.log
    bash experiments/implementation/w336/builds.sh <label> <julia tree> <library tree> [way ...]   # E-687, logs/builds-<label>.log
    bash experiments/implementation/w336/gates.sh <label> <julia tree> <library tree>              # n136 to n138 from this tree, logs/gates-<label>.log
    bash experiments/implementation/w336/cost.sh <label> <julia tree> <library tree> [dispatch|load]  # E-689, logs/cost-<label>.log
    bash experiments/implementation/w336/final.sh <julia tree> <library tree>                     # all of the above on the fix, the label `fix`
    experiments/tools/oracles/oracles.sh <julia tree> <label> [--quick]                            # E-688 (OUT=…/w336/oracles-*)

- `prog/positions.jl <way>`: each way in a process of its own; `W336_TYPED=1` prints the code's statement and dynamic
  call counts and the optimized code. `prog/positions_build.jl` is the same ways as a trimmed program, the way read from
  `W336_WAY` where the program loads, so each build compiles one way. `prog/extra.jl`: an intersection and a type value;
  `prog/reflect.jl`: a call at top level after `code_typed` (open issue 342); `dbg/vacache.jl`: the live method-cache
  entries of the vararg's and the `@nospecialize` method after each call; `prog/dispatchcost.jl`: E-689's dispatch case.
- The builds named: `next` 0d77133d45 (`julia-next`), with TraitWorld `unified` 47e4f2b; julia `w336`, with the same
  TraitWorld: 8bd4cc0771 (the runtime's fix, logs labelled `fix1`, `oracles-quick/`), fe33fd4d31 (with the verifier's
  note at any depth, `fix2`, `oracles-full-fix2/`), af33057c89 (with C-197's question to the match, `fix3`,
  `oracles-full-fix3/`) and d43528698c (a value promised rooted for the static check of GC roots, no change to what
  runs: `fix`, `oracles-full/`, `oracles-sagc/`; the head). Each log's header names its build.

## 1. The probe table (E-687)

`FW{P}` is a member of `Grow` by its pattern; its `gsz` returns `1.5` where `gsz(x::Grow)::Int` is declared, so its check
fails. `GW{P}`'s returns `2` and holds. The rule (traits §5.10; compiler §10.4): every call whose match rests on FW's
membership raises its `ImplementError`; GW's returns `2`. In a session each way runs in a fresh process
(`logs/positions-next.log`, `logs/positions-fix.log`, grep `positions: <way>:`; `logs/extra-*.log`, `logs/reflect-*.log`);
"again" is the second call in the same process.

| Way | `next` 0d77133d45 | The fix d43528698c |
|---|---|---|
| a `Union` argument, `ug(x::Union{Nothing, Grow})` (`uarg`) | `1.5`, code `return 1.5`; the answer at `FW{Int64}` none | `ImplementError`, at the first call and again; the call left to dispatch (`dynamic Main.ug(%1)`) |
| a `Union` field, its default constructor (`ufield`) | `1.5`, none | `ImplementError` |
| a `Tuple{Grow, Int}` field (`tfield`) | `1.5`, none | `ImplementError` |
| a type parameter, `vecel(v::Vector{<:Grow})` (`vecw`) | `1.5`, none | `ImplementError` |
| a nested parameter, `nestel(v::Vector{<:Tuple{Grow, Int}})` (`nested`) | `1.5`, none | `ImplementError` |
| an intersection, `allm(x::All{Grow, Named})` (`extra.jl allfw`) | `1.5`, none | `ImplementError`; `Named` checked and passed |
| a type value, `tyv(::Type{T}) where T <: Grow` (`extra.jl tyfw`) | `1.5`, none | `ImplementError` |
| a vararg, the failed member first, `va(FW, GW)` (`vafw`) | `1.5`: noted, failed, left to dispatch, served by `Tuple{typeof(va), FW{Int64}, Vararg{Grow}}` | `ImplementError`; no entry of `va` live after the call |
| a vararg, the failed member second (`vagw`) | `2`, served by `Tuple{typeof(va), GW{Int64}, Vararg{Grow}}` | `ImplementError`; no entry live |
| `nsp(@nospecialize(x::Grow))` (`nspw`) | the assertion's `TypeError`, served by `Tuple{typeof(nsp), Grow}` | `ImplementError`; no entry live |
| the failed call again after a passing call at the same wide entry (`vagwthen`, `vlthen`) | `2`; `TypeError` | `ImplementError`; `ImplementError` |
| a vararg reached by dynamic calls only (`vldyn`) | `ImplementError` | `ImplementError` |
| a call inferred by reflection, then made by dispatch (`tvdyn`, `vecdyn`; `reflect.jl`: `code_typed`, then the call at top level) | `1.5`; FW never noted, never checked | **`1.5`**, the same: [open issue 342](../../../writeup/open-issues.md#5-implementation-and-measurements) (§7) |
| the control: `GW` through every way (`good`; `extra.jl allgw`, `tygw`) | `(2, 2, 2, 2, 2, 2, 2)`; `2`; `2` | the same; the code 50 statements and 0 dynamic calls on both builds |
| the control: FW at a place the signature does not type by the set, `pp(x::Grow, y)` at `(GW(n), [FW(n)])` (`plainpos`) | `2`, FW not asked | `2`, FW not asked (the answer at `FW{Int64}` none) |

- The cache entries (`dbg/vacache.jl`; `logs/vacache-next.log`, `logs/vacache-fix.log`): on `next` the entry at the wider
  signature is live after each call (`Tuple{typeof(va), FW{Int64}, Vararg{Grow}} [41095:∞]`, `Tuple{typeof(nsp), Grow}
  [41097:∞]`) and dispatch never asks the hook (`at dispatch 0`); on the fix no entry of the method is live after the
  call, and dispatch asks twice (`at dispatch 2`), raising each time.
- `inferred` in the logs is `Base.return_types` before the first call, which drains no queue: the fix's `Float64` there is
  the code before the member's check failed; the code printed after the calls is the dynamic call.

## 2. Where it was

- **336** (`src/gf.c` on `next`): `jl_member_note_use` (inference, at each call resolved to a method whose signature
  names a set) and `member_hook_at_method` (dispatch's miss through `member_hook_at_dispatch`, and `invoke`'s miss) walk
  the method's signature position by position and `continue` past a position whose type, unwrapped, is not a set's
  datatype: `if (!jl_is_datatype(p) || !((jl_datatype_t*)p)->name->open_set) continue;`. A `Union`, a `Tuple`, a
  parameterized type (`Vector{T} where T <: Grow`), an intersection (`All{…}`) and `Type{T}` are skipped, though the
  match rests on the membership through them. `member_hook_at_dispatch` looked for a member at the call's types' top
  only (`chain_has_memberships` of each argument type), so a dynamic call at `Vector{FW{Int64}}` asked nothing either.
- **337** (`src/gf.c` on `next`): `member_hook_uncache(tt)` ended the entries whose signature `jl_types_equal` the call's
  types. Julia caches a call at its compileable signature (`cache_method`), wider at a vararg's tail and at a
  `@nospecialize` argument. Inference's own method matching inserts that entry (`ml_matches` with `cache_result`, a
  dispatch tuple with one match), so when the caller is inferred again after the failure, the wide entry is inserted,
  the note reads the failure and ends only the equal entry, and the dynamic call is served by the wide one. An entry
  made before the failure would have been ended with the check's own entries (they name the member at an argument), so
  the live entry is the re-inference's (by reading; the log shows it live after the call, `logs/vacache-next.log`).
- The same family as open issue 316: a path where the member hook is never asked.

## 3. The fix

julia `w336` (off `next` 0d77133d45): 8bd4cc0771, af33057c89 and d43528698c (the runtime, `src/gf.c`), fe33fd4d31 (the
verifier, `Compiler/src/verifytrim.jl`). The rules of compiler §10.4, §7.6 and traits §5.10, applied; no rule changed.

- **The members a call's match rests on, at any depth** (`member_pairs_at`, `member_pairs_tuple`): a walk of the
  method's signature against the call's types. At each place where a set types what the call's argument type holds:
  the argument, a member of a `Union`, a parameter of a `Tuple` (a vararg's element past its own place) or of another
  type (the call's type read at its supertype of that name), a type variable's upper bound, a component of an
  intersection. The member is the call's type there: concrete at inference, any type at dispatch (a type value), with
  membership entries on its chain. Below a `Union`, where the call's type falls under a member that holds no set, no
  membership is used; a set's member is noted only where the call's type is in the set. Where such a member holds a
  type variable of the signature (`Union{AbstractVector{T}, Grow} where T`), subtyping cannot answer it alone, so the
  match itself is asked, once, whether it holds with no membership at all (`jl_subtype_declared`); if it does, nothing
  is noted (af33057c89; on fe33fd4d31 `uv` raised, `logs/c197-fix2.log`). The rest is compiler C-197 (§7). The pairs are pushed once to a
  rooted vector, then noted (`member_note_pair`) or asked (`member_hook_at_pair`), as at a top-level position before.
  - **Why a walk, not the entries `jl_membership_entries_for` returns** (the proposal's wording): those are the entries
    on every TypeName the call's types reach whose set reaches a set the signature names, for the frame's record of
    what an answer may rest on. Read as uses, they would ask FW at `pp(x::Grow, y)` called at `(GW, [FW])`, where the
    match does not rest on FW's membership, and raise where the rule does not (the control `plainpos`).
  - **Dispatch's miss** looks for a member at any depth of the call's types (`type_may_hold_member`) before its method
    lookup, within a budget of 64 types read; past it, the lookup is made: a cost, never a wrong answer.
- **A failure's cache entries, at any shape** (`uncache_serves`): a failure ends every live entry whose signature the
  call's types are a subtype of, not only an equal one; an entry of another function is passed over by its first
  parameter. The check's own entries (`uncache_member_visitor`, C-71) are those that name the member at any depth of an
  argument (`type_names_member`).
- **A closed build names the member at any depth** (fe33fd4d31): the verifier's note at a call left to dispatch at a
  failed member reads each argument's type at any depth (`verify_type_holds`); on 8bd4cc0771 `tfield` and `vecw` were
  refused without the member named (`logs/gates-fix1.log`: `n138 … the member's failure named: false`).
- **What plain code sees:** with no hook installed (a session that loads no trait package) nothing of this runs:
  `jl_member_note_use` returns at its first test, dispatch's miss asks nothing (gate n36). With the library loaded, a
  method whose signature names no set is passed over as before (`jl_has_open_set_in`); a dispatch miss reads the call's
  types once more (§6).

## 4. The gates (E-688)

In `../gates/`, run by `gates.sh` from this tree (`logs/gates-next.log`, `logs/gates-fix.log`):

| Gate | What it pins | `next` 0d77133d45 | The fix d43528698c |
|---|---|---|---|
| `n136_member_composite_session` | `uarg`, `ufield`, `tfield`, `vecw`, `nested` raise the member's `ImplementError` at the first call and again; the controls `good` (GW through every way) and `plainpos` (FW at a plain position, not asked) | FAIL: the five return `1.5` | PASS (17 s) |
| `n137_member_wide_entry_session` | `vafw`, `vagw`, `nspw` raise the member's `ImplementError` at the first call and again | FAIL: `1.5`, `2`, the assertion's `TypeError` | PASS (2 s) |
| `n138_member_composite_build` | trimmed builds, the library from its image: `uarg`, `tfield`, `vecw` refused with the member named; the control `good` builds and prints `10` | FAIL: `uarg` builds with 0 errors and prints `1.5` | PASS (298 s) |

On 8bd4cc0771 n138 failed: `tfield` and `vecw` were refused but not named (`logs/gates-fix1.log`), which the verifier's
change of fe33fd4d31 fixes (§3). The gates are in force once merged (`gates/*.jl`); the oracle's gates ran them (§8).

## 5. The trimmed builds (E-687)

`prog/positions_build.jl`, one build per way, `--trim=safe` with the tree's `juliac-buildscript.jl`, the library from its
image (`builds.sh`; `logs/builds-next.log`, `logs/builds-fix.log`, each build's log in `logs/builds/`):

| Way | `next` 0d77133d45 | The fix d43528698c |
|---|---|---|
| `uarg`, `ufield`, `tfield`, `vecw`, `nested` | exit 0, 0 errors, 52 checks passed, `FW{Int64}` never noted; the binary prints `1.5`, equal to the session | exit 1, 4, 10, 10, 4 and 4 errors; 53 checks, 1 failed; the member named twice in each (`unresolved call: the member FW{Int64} of Grow failed its check (ImplementError: …)`); the session raises the `ImplementError` |
| `vafw`, `vagw`, `nspw` | exit 1, 4 errors, the member named (open issue 312's fix); the session `1.5`, `2`, `TypeError` | exit 1, 4 errors, the member named; the session raises the `ImplementError` |
| `good` (GW through the composite ways and the vararg) | exit 0, 0 errors, binary `10`, equal to the session | the same |

Each build 73 to 87 s, one at a time on 4 cores.

## 6. The costs (E-689)

- **Plain code with no trait package:** nothing of the fix runs. `jl_member_note_use` returns at its first test and
  dispatch's miss asks nothing where no hook is installed (gate n36 passes in the oracle's gates). The dispatch case
  with no trait package is the same on both builds within the runs' spread (`logs/cost-next-1.log`, `-2.log` against
  `logs/cost-fix2-1.log`, `-2.log`, fe33fd4d31, the two alternating by round: 10.4 to 28.4 ms on `next` and 10.0 to
  20.7 ms on the fix for 1000 first calls, both shapes, the slow runs on both).
- **Plain code beside the library, dynamic first calls** (`prog/dispatchcost.jl` with the library; `costab.sh`, the two
  builds alternating process by process; the minimum, median and maximum of N=4000 first calls, ms):

  | Run | Shape | `next` 0d77133d45 | The fix |
  |---|---|---|---|
  | `logs/costab-ab1.log` (fix fe33fd4d31, next first, 7 each) | flat `h(Val(i))` | 31.3, 32.3, 32.8 | 29.7, 30.9, 33.4 |
  | | nested `h(([i], (i, Val(i))))` | 34.0, 35.3, 37.0 | 34.0, 35.7, 36.5 |
  | `logs/costab-fix.log` (fix d43528698c, next first, 7 each) | flat | 30.2, 30.5, 30.9 | 31.5, 32.0, 34.1 |
  | | nested | 33.1, 33.7, 34.5 | 36.0, 36.5, 37.0 |
  | `logs/costab-ba.log` (fix d43528698c, fix first, 11 each) | flat | 30.2, 30.6, 31.0 | 31.3, 31.5, 31.8 |
  | | nested | 33.1, 33.4, 34.0 | 35.9, 36.3, 36.8 |

  - **Located by profile** (`perfcost.sh`; `logs/perf-next-nested.txt`, `logs/perf-fix-nested.txt`, N=20000):
    `_gf_invoke_lookup`, the member hook's method lookup at dispatch's miss, takes 1.33 % of the process's samples on
    `next` and 2.15 % on the fix (288.6 against 310.8 ms of first calls); `type_may_hold_member` 0.09 %,
    `member_hook_at_method` 0.09 %. The nested call's types are `Tuple{Vector{Int64}, Tuple{Int64, Val{i}}}`: no
    membership entry on their top level, so `next` makes no lookup; `Vector{Int64}` holds entries on its chain
    (`logs/members-on-chains.log`: `Vector{Int64} 6`, `Tuple{Int64, Int64} 0` with the library), so the fix looks the
    method up at each miss, to find that `h`'s signature names no set. The flat shape: 274.7 against 271.1 ms,
    `_gf_invoke_lookup` 1.07 % and 1.26 % (`logs/perf-*-flat.txt`).
  - **So the fix costs one method lookup per dispatch miss whose argument types hold a member below their top level**,
    about 0.7 µs, wherever the library is loaded: +9 % on a case that does nothing but such misses, none at a cache hit
    (the second loop of the same calls: the same on both). The stop rule's measurable cost (the stage's brief):
    recorded as [open issue 343](../../../writeup/open-issues.md#5-implementation-and-measurements), with its proposal
    (look for members only where some method of the called function names a set in its signature).
- **An invalidation-heavy load** (`cost.sh load`: TraitWorld, TraitCSV, TraitTables and TraitMakie from their images, with
  Julia's invalidation log; `logs/cost-next.log`, `logs/cost-fix.log`): 179 log entries, 12 method insertions and no
  member check in each of three runs on both builds; loaded in 0.39 to 0.40 s on `next` and 0.41 to 0.63 s on the fix
  (one session each, the node's load 54 to 63 on the fix's run: the counts are the measure).
- **A failure's walk of the method cache** (`uncache_serves`, `type_names_member`): an error path, not measured.

## 7. What is left

- **[Open issue 342](../../../writeup/open-issues.md#5-implementation-and-measurements)** (the triaged class, found here):
  a call made by dispatch after reflection inferred it (`Base.return_types`, `code_typed`) is served by the cache entry
  reflection's method matching made, and its member is never checked (`tvdyn`, `vecdyn`; `prog/reflect.jl`: at top
  level, as in the REPL, `1.5` after `code_typed`, the `ImplementError` without it). On `next` and on the fix alike;
  with `JULIA_MEMBER_CHECKS_REPORT=2` no member is noted and no check runs (`logs/notes342-fix1.log`). Its fix needs a
  third rule (no cache entry serves a member whose check has not passed), beyond the brief's two: not built.
- **[Open issue 343](../../../writeup/open-issues.md#5-implementation-and-measurements)**: the dispatch cost of §6.
- **Compiler C-197** (a deviation, no wrong value): below a `Union`, a member of it that holds no set but a type variable
  of the signature cannot be tested alone; the fix asks the match itself whether it holds with no membership at all.
  Where the match needs a membership at another place, the call's type there is asked for the set too, and a failing
  member raises where the call does not use its membership: `uv2(x::Union{AbstractVector{T}, Grow}, y::Grow) where T`
  at `(VG{Int}(), GW(1))` raises on the fix and returns `3` on `next` (`prog/c197.jl`, `logs/c197-next.log`,
  `logs/c197-fix.log`). A raise where `next` returned the right value: the fix's own regression, narrow, recorded with
  its proposal (the match's own type variables) rather than built: it needs the match's static parameters passed to
  the walk at inference, at dispatch and at `invoke`.
- Unchanged: open issues 331 (a member stored by `new`), 338 (a fixed method does not end a failure), compiler C-196 (a
  box at an abstract type that is no set).

## 8. The oracles (E-688)

`experiments/tools/oracles/oracles.sh` from this tree (its gates n136 to n138 among the gates in force):

- **The quick run on 8bd4cc0771** (`oracles-quick/summary.md`): corpus KNOWN (98 of 103), gates FAIL (n138 only: the
  member not named; fixed in fe33fd4d31), record KNOWN(299, 308) with 703 lines, sagc PASS.
- **The full matrix on the head d43528698c** (`oracles-full/summary.md`, 860 s, 16 cores): every verdict as E-674's on
  the stage before. Corpus KNOWN (98 of 103); gates KNOWN(289), 176 of 177 (`n75`; n136 to n138 pass); lib KNOWN(309);
  suites KNOWN(E-373), the ODE port's suite passes; the four trimmed builds PASS (0 errors, outputs and PNGs equal);
  base KNOWN(304), every count as before (`Compiler/inference` 1,846 passed, 10 broken); scan KNOWN(301, E-615); record
  KNOWN(299, 308) with 703 lines; sagc PASS (`gf.c`: 0 findings). No new `FAIL`.
- The same full matrix on fe33fd4d31 (`oracles-full-fix2/`) and af33057c89 (`oracles-full-fix3/`): the same verdicts,
  but af33057c89's sagc: 1 finding (the pairs vector read through the walk's state, `gf.c:9398`), fixed by a promise in
  d43528698c (`oracles-sagc/summary.md`: 0 findings).

## Dated results

| Date | Build | Result |
|---|---|---|
| 2026-12-20 | `next` 0d77133d45 | the composite ways, the intersection and the type value return `1.5`; the vararg `1.5` and `2`, `@nospecialize` a `TypeError`; gates n136 to n138 FAIL |
| 2026-12-20 | julia `w336` 8bd4cc0771 | every way of 336 and 337 raises in a session; n138 FAIL (not named) |
| 2026-12-20 | julia `w336` fe33fd4d31 | n136 to n138 PASS; the full matrix as E-674; `uv` (C-197) raises |
| 2026-12-20 | julia `w336` d43528698c | the probe table of §1, the builds of §5, n136 to n138 PASS, the full matrix as E-674 with sagc PASS; one lookup per miss whose types hold a member below the top (§6) |
