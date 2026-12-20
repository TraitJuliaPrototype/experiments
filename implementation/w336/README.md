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
- **The fix** (julia `w336` 8bd4cc0771, §3), the rules of compiler §10.4 and traits §5.10 applied, no rule changed:
  - the members a call's match rests on are found at any depth of the method's signature, at inference and at
    dispatch's and `invoke`'s miss; dispatch's miss looks for a member at any depth of the call's types;
  - a failure ends every live cache entry whose signature the call's types are a subtype of, and the check's own
    entries that name the member at any depth.
- **Found, not fixed** (§7): a call made by dispatch after reflection inferred it is served by the entry reflection's
  method matching made, and its member is never checked: `code_typed(tv, (FW{Int},))`, then `tv(FW(3))` at top level,
  returns `1.5` on `next` and on the fix ([open issue 342](../../../writeup/open-issues.md#5-implementation-and-measurements)).
- **Status:** built and checked; stopped before the merge, for the review. Gates n136 to n138 fail on `next` and pass
  on the fix (§4). TraitWorld unchanged (`unified` 47e4f2b; no library tree made).

RESULTS-PLACEHOLDER
