# FT-A1: move 1 — ownership over every pair, dispatch's state by "could join", the walk only for older pairs (W-192)

Stage FT-A1 of W-192: move 1 of [the architecture plan](../../../writeup/plans/2026-12-13-architecture-moves.md), as the
[Fable review of the architecture](../../../writeup/reviews/2026-12-13-architecture-fable.md) §4 specifies it (§4.1 the
supertrait channel, §4.2, §4.4 the rule "dispatch's state does not depend on the memberships in force", §4.5 the model,
its risk and its migration; probes 1 and 4 of §10). [Open issue 284](../../../writeup/open-issues.md). By one Opus agent,
no further agent. **Status:** built, not merged; an Opus review follows before the merge.

| Repository | Branch | Head | Base | Worktree |
|---|---|---|---|---|
| julia | `fta1` | HEAD_JULIA | `next` 311b2950c3 | `wt/fta1-julia` |
| TraitWorld | `fta1` | HEAD_TW | `unified` 1dc4205 | `wt/fta1-tw` |
| TraitDifferentialEquations | — (no change: §3) | | `unified` 21797a5 | `wt/fta1-tde` (its `Project.toml` names `../fta1-tw`, not committed) |
| experiments | `fta1` | | `main` e5b3a80 | `wt/fta1-root/experiments` (a root of its own) |
| writeup | `fta1-writeup` | | `main` 3986bb7 | `wt/fta1-writeup` (E-593, E-594 registered first) |

Julia's commits: d549a3919d (parts 2 to 5: the could-join mode, the insertion's second pass, the guards, (B), the
switch, the shadow log), a110e913a3 (an insertion's search for the cache entries it meets, by could join), COMMITS_LATER.
TraitWorld's: 33aa31d (part 1), b473483 (the report names the pair).

## 1. What each part became

### 1.1 Ownership over every pair a declaration makes (part 1; traits §12.1)

- **The rule as built.** A declaration `@implement X S` makes a pair (S, Y) for the set written and for each set `Y` that
  `X` joins (its supertraits, transitively, by the set-in-set entries in force). Where the member is a trait, each of its
  declared members (`members_of`) in each of those sets too. Each pair is declared by the owner of its member or of its
  set; a pair other than the one written may also hold already (`M <: Y` before the declaration). A pair by neither owner
  is a pirate's: the warning names it, `no_pirates` refuses it (`OwnershipError`), strict mode refuses it where it would
  change code compiled by facts (`PirateError`, naming the pair and the set written).
- **Where.** `_check_membership_owner` asks `_pirate_joined_pairs` beside the pair written (`src/ownership.jl`); strict
  mode's `_declare_pirate!` names the pair; at an image's load under strict mode, `_strict_image_refusals` reads the image's
  own set-in-set memberships from its membership methods (they are not in force while the hook runs) and asks the same
  (`_image_joined_pirate`); the report of a pirate that ended deep code asks the pairs with "holds already" asked in the world
  before the membership's method (`_membership_method_pirate`, `_membership_method_pm`).
- **The sets a declaration joins are taken by type names** (`_sets_joined`): every set whose type name the written set's
  reaches through the set-in-set entries in force, the reachability compiler §4.5 prunes by. See §7, choice 1.
- **A tool:** `JULIA_TW_PAIR_LOG=<file>` logs each pirate's membership declared, in a session or while an image is
  written, by kind (`written`, `joined`).
- **Probe 1** (`probes/p1.jl`, the review's source; `logs/p1-b2.log`): by default the warning names the pair (`Int64`,
  `OldY`) and `caller(1)` turns `:set`, as the direct control does; under strict mode a `PirateError` and `caller(1)` stays
  0, as the control. **As images** (`probes/p1i.jl`, `pkgs/PA1`, `PB1`, `PC1`; `logs/p1i-b2.log`): the pair is logged at
  PB1's precompile; at load by default the report names `PC1.caller` ended; under strict mode the image's membership is
  refused at load and `caller(1)` stays 0.
- **The library's test set** "a pair through a set the trait joins" (`test/ownership.jl`, 10 tests).

### 1.2 The could-join mode, and cache guards by it (part 2; compiler §4.7, §5.5)

- **The mode.** A query in the could-join mode answers in the world where every type that could become a member of a set
  has joined it: a type that is no `never_member` meets every set (`intersect_membership`, `subtype_membership`: the
  answer is `jl_could_join`), `membership_may_reach` says yes, and no intersection is unmet (`jl_has_unmet_argument`,
  `jl_unmet_final_cells`). It is the task's own: the highest bit of its query-world field, kept by
  `jl_set_membership_query_world`, saved and restored with the field by the exception handlers (`jl_set_membership_could`).
  Memberships only add (but for a membership taken back, §7 choice 4), so what meets in this world bounds what meets in
  every later one. No cache holds an answer of the mode (subtyping and intersection keep none; the reach memo is not asked).
- **The guards.** `cache_method` asks its lookup at the widened signature in the mode, with no cache. A method that meets
  the signature only once a type joins a set guards the entry too: probe 4's entry at `Tuple{g, RX}` carries the guard
  `Tuple{g, AbsOld}` (`logs/p4-b2-11.log`), and the entry is right after a new subtype of `AbsOld` joins `RX`, with no
  lowering, in a session and as images under every mode (`probes/p4.jl`, `probes/p4i.jl`; `logs/p4i-b3.log`: stale 0 in
  all six). Past `MAX_UNSPECIALIZED_CONFLICTS` matches the entry is kept at the call's own types, as in Julia.
- **The insertion's search for the cache entries it meets** (could_lower_mt_cache, a110e913a3): at an insertion into a
  function with a method at a set, a live entry whose signature names a set, that the new method could meet and that no
  guard covers, is lowered; the next lookup caches it again with the method among its guards. This is R11's case in a
  session (an entry at `Tuple{gn, RXn}` made before `gn(::Mn)`, `Mn` joining later), the one disagreement the shadow log
  found at b2 (§2).

### 1.3 Fast paths and interferences by "could join" (part 3; compiler §5.2)

- **An insertion's second pass** (`could_meet_more`): after the present search for the methods the new one meets in the
  world before it, the methods it could meet are added, asked in the could-join mode: every method of its function where
  the new signature names a set (the typemap's intersection, with no replacement and no fast stop), else the function's
  methods at sets (`jl_func_methods_at_sets`; where neither signature names a set their meeting asks no membership). The
  present bookkeeping then runs over all of them (`invalidate_intersecting`): the fast paths and interferences hold
  whatever joins later. Code is still invalidated only by intersections in the actual world: an added method cannot cover
  a real intersection (it would have been found by the present pass), so `is_replacing` answers as before.
- **The replacement of a method** (an equal signature) is decided by the present pass alone: in the could-join mode two
  unrelated sets are under each other.
- **What it costs:** a method at a set keeps no fast path where its function has a method at a type that could join the
  set, or another set's method it is unordered with; a method at a concrete type keeps its own (it is more specific than
  the set's). Measured against the present walk's state at the loads: §4.
- **R8, R9, R10** answer as before with the walk keeping no state (`logs/rprobes-sw3.txt`).

### 1.4 The walk only for pairs of an older member and an older set (part 4; compiler §5.5, §9)

- **(B), the order of an activation** (`staticdata.c`, `jl_activate_methods`' passes): the image's membership methods
  (`Core.implements`) first, then its entries, then its other methods. Each of the image's methods is then inserted with
  its image's memberships in force, so its insertion meets the members its image puts under its sets, as a method defined
  after a declaration does. This is what makes a pair of an older member and a new set need no walk: the methods naming
  the new set are all the image's own (§7 choice 3: the review's "(B) is then optional" holds for dispatch's state, not
  for code).
- **The switch** (`jl_memberships_activated`, the walk core): a membership whose member is new with the image (a type or
  a set it defines, or a pattern bounded by its set whose bottom instance holds no value) is not walked; in the walk of an
  older member, the sets new with the image are left out of the closure (and with them their variable replays, the cut's
  bit 2). The walk keeps no fast paths and no interferences (`invalidate_intersecting` with the switch, the replayed
  method's own fast path): the insertions computed them. The cut's (C) (clear-only walks, `jl_membership_walk_fast_paths`,
  and C-186's lowering at a member left out) never runs. A session's declaration walks every pair: a type defined in the
  session may have code at it.
- **What is walked at an activation:** the pairs of an older member and an older set, which ownership limits to pirates,
  extensions, joint owners and one owner over several images (the review §4.3). At the library's load these are the
  library's memberships of Base's types in Base's sets (§4).
- **The removal's walk** (a membership taken back) is unchanged: taking back a set-in-set membership can unorder two sets'
  methods, which no could-join bound covers (§7 choice 4).

### 1.5 Shadow mode (part 5)

One mask, `JULIA_MEMBERSHIP_MOVE1` (or `jl_set_membership_move1`), keeps every mechanism selectable in one build: 1 the
could-join state and guards, 2 (B), 4 the shadow log, 8 the switch. The build's default is 11 (1, 2, 8); 7 (1, 2, 4) runs
the present walk in full (the cut's repeats in one world, bits 1 and 4, kept) on the could-join state and logs what it
does; 0 is the present mechanism, a control. The shadow log (`JULIA_MEMBERSHIP_SHADOW_LOG` prints each disagreement;
`jl_membership_shadow_stat` counts) notes each candidate in the entry's world and resolves it in the latest world once
the counter has advanced (`jl_membership_shadow_resolve`, after a declaration and after an activation):
- an **interference** the walk adds that the method's list lacks, where the two signatures meet only through a membership
  (in world 1, where no membership is in force, they do not meet); a pair that meets in every world is upstream's choice
  at the insertion (counted as "plain");
- a **fast path** the walk clears that was set, where the method's own signature has more than one match in the new world,
  asked with the lookup's fast stop off (`jl_set_dispatch_fast_stop`); else counted as spurious;
- a **cache entry** the walk lowers that would answer otherwise than the new world's most specific match, no guard
  excluding the meeting (`tools/cachecheck`'s rule); else spurious;
- an **instance made before the image** that a replay at a pair with a new side ends: noted where
  `invalidate_code_instance` lowers code valid in the latest world while such a replay runs (an image's own code, not yet
  validated, is not lowered there).

## 2. The shadow log

## 3. The ownership refusals, and what each port changed

## 4. The counts (E-593)

## 5. The timings (E-594)

## 6. The test matrix

## 7. Choices, each with its reason

## 8. The stop rule

## How to run
