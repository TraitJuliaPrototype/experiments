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

RESULTS2-PLACEHOLDER
