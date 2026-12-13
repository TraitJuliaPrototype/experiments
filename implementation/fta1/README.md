# FT-A1: move 1 — ownership over every pair, dispatch's state by "could join", the walk only for older pairs (W-192)

Stage FT-A1 of W-192: move 1 of [the architecture plan](../../../writeup/plans/2026-12-13-architecture-moves.md), as the
[Fable review of the architecture](../../../writeup/reviews/2026-12-13-architecture-fable.md) §4 specifies it (§4.1 the
supertrait channel, §4.2, §4.4 the rule "dispatch's state does not depend on the memberships in force", §4.5 the model,
its risk and its migration; probes 1 and 4 of §10). [Open issue 284](../../../writeup/open-issues.md). By one Opus agent,
no further agent. **Status:** built and run in full (§6); after the Opus review of FT-A1, its findings built (§9), and
the review's rule 8a withdrawn as unsound (§9.2, probe P8), a departure from the review on a rule that the main session
accepted. **Merged:** julia `next` 12e5027c34, TraitWorld `unified` 05cd994, experiments `main` 4cc299be (from
`fta1-clean`); the smoke run on the merged heads: §9.8.

| Repository | Branch | Head | Base | Worktree |
|---|---|---|---|---|
| julia | `fta1` | 0e78c4c9cd | `next` 311b2950c3 | `wt/fta1-julia` |
| TraitWorld | `fta1` | 34ab773 | `unified` 1dc4205 | `wt/fta1-tw` |
| TraitDifferentialEquations | — (no change: §3) | | `unified` 21797a5 | `wt/fta1-tde` (its `Project.toml` names `../fta1-tw`, not committed) |
| experiments | `fta1-clean` (§9.7; `fta1` holds the 20 MB blob) | | `main` e5b3a80 | `wt/fta1-root/experiments` (a root of its own) |
| writeup | `fta1-writeup` | | `main` 4bdee55 | `wt/fta1-writeup` (E-593, E-594 registered first; the references' text after the review) |

Julia's commits: d549a3919d (parts 2 to 5: the could-join mode, the insertion's second pass, the guards, (B), the
switch, the shadow log), a110e913a3 (an insertion's search for the cache entries it meets, by could join), cb54270936
(the shadow log's instances by path). Rows 313 to 319 of [Julia's changes](../../../writeup/design/julia-changes.md).
TraitWorld's: 33aa31d (part 1), b473483 (the report names the pair), 9cbd068 and 328d25d (gate n36: the joined sets'
walk as typed code). The builds: b1 d549a3919d's first form, b2 d549a3919d, b3 a110e913a3, b4 cb54270936. After the
review (§9): julia 1ceb8e0a7b, 095d5a2cb0, 6812fe8c41, 0e78c4c9cd (Julia's changes 320 to 324); TraitWorld d5186f2,
34ab773; builds b5 to b9.

## 1. What each part became

### 1.1 Ownership over every pair a declaration makes (part 1; traits §12.1)

- **The rule as built** (after the Opus review of FT-A1, H1 to H3; §9). A declaration `@implement X P` makes the pair
  written, (P, X), and, at the instances it names: (P, Z) for each set instance Z that X is under (an entry's set instance
  at the member, by intersection with its pattern, then each set's set-in-set entries); and for a trait P, (Q, X) and (Q, Z)
  for each member Q under P by the entries in force (`jl_set_entries_at`: a type, a family, a closed abstract type, a
  subset and its members, at the part of each under P), a set's kept forms left out. A pair other than the one written is
  a pirate's where the declarer owns neither side and it does not hold already by a declaration of Julia, of the declarer
  or of a package in its dependency closure (`_dep_closure`: the `Project.toml` dependencies, transitively; an extension's
  parent and triggers; at the prompt, the modules a module imports or uses). A pirate's pair: the warning names it,
  `no_pirates` refuses it (`OwnershipError`), strict mode refuses it where it would change code compiled by facts
  (`PirateError`, naming the pair and the set written); a followed pair's warning names it (its text taken before the
  declaration).
- **Where.** `_check_membership_owner` asks `_pirate_joined_pairs` beside the pair written (`_sets_over`,
  `_members_under`, `_holds_by`, `_dep_closure` in `src/ownership.jl`); strict mode's `_declare_pirate!` names the pair; at
  an image's load under strict mode, `_strict_image_refusals` asks every membership of the image whose pair written is
  owned, with the image's other memberships as pending entries (`_image_pending`, `_image_joined_pirate`: they are not in
  force while the hook runs); the report of a pirate that ended deep code asks the pairs with "holds already" in the world
  before the membership's method (`_membership_method_pirate`, `_membership_method_pm`).
- **A tool:** `JULIA_TW_PAIR_LOG=<file>` logs each pirate's membership declared, in a session or while an image is
  written, by kind (`written`, `joined`).
- **Probe 1** (`probes/p1.jl`, the review's source; `logs/p1-b2.log`): by default the warning names the pair (`Int64`,
  `OldY`) and `caller(1)` turns `:set`, as the direct control does; under strict mode a `PirateError` and `caller(1)` stays
  0, as the control. **As images** (`probes/p1i.jl`, `pkgs/PA1`, `PB1`, `PC1`; `logs/p1i-b2.log`): the pair is logged at
  PB1's precompile; at load by default the report names `PC1.caller` ended; under strict mode the image's membership is
  refused at load and `caller(1)` stays 0.
- **The library's test sets** "a pair through a set the trait joins" and "the pairs at the instance, a trait's members,
  holding by dependencies" (`test/ownership.jl`); gate `n105_pairs_rule` (H1's four cases by default and under strict
  mode, H2, H3, M1).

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

The present walk in full (mask 7) on the could-join state, each disagreement resolved in the latest world (§1.5). Julia
`fta1` cb54270936 (b4) unless named; one run each (counts are deterministic).

| Case | Interference (plain) | Fast path (spurious) | Cache entry (spurious) | Instance (the walk's own) | Log |
|---|---|---|---|---|---|
| the corpus, 103 rows, in one session (b3) | 0 (2) | 0 (112) | 0 (0) | 0 | `logs/check-c4-shadow.log` |
| the library's 26 files, in sessions (b3) | 0 (2) | 0 (407) | 0 (0) | 0 | the same |
| R1 to R12, as images and in sessions (b3) | 0 | 0 | 0 | 0 | `logs/rprobes-sh3.txt` |
| probe 4 in a session, as images and in a session; P5 | 0 | 0 | 0 | 0 | `logs/p4-b4-7.log`, `logs/p4i-b4.log`, `logs/p5-b4.log` |
| `using TraitWorld` | 0 (2) | 0 (73) | 0 | 0 (0) | `logs/loads-l2.txt` |
| the library loaded late | 0 (2) | 0 (126) | 0 | 0 (0) | the same |
| the ODE port | 0 (2) | 0 (300) | 0 | 0 (2) | the same |
| the forks | 0 (2) | 0 (218) | 0 | 0 (0) | the same |
| NetworkDynamics | 0 (2) | 0 (395) | 0 | 0 (2) | `logs/loads-l3.txt` |

**Found and resolved on the way:**
- **R11 in a session** (b2, `logs/rprobes-sh2/`): a cache entry at `Tuple{gn, RXn}` made before `gn(::Mn)` existed, `Mn`
  joining after the method's insertion: the session's walk lowered it, and it would have answered `gn(::RXn)`. A
  disagreement of the rule, not of an answer (the walk was still there). Resolved by the insertion's search for the
  entries it meets by could join (§1.2, a110e913a3), as the review's §4.4 lists it; 0 from b3 on.
- **What first counted as disagreements and was not** (the definitions refined, §7 choice 7):
  - instances "ended" at TraitWorld's own sets (b1): the image's own code, which the activation does not lower (it is
    not yet validated); counted from b2 only where code valid in the latest world is lowered;
  - interferences between two of Base's methods that meet in every world (`setindex!` on `Dict`, `get!`): upstream's
    insertion leaves out pairs a more specific method covers; counted as "plain";
  - the replayed method's own instance (P5, b3: `d(::Any)` at `Int`), which the walk bounds at the membership and an
    insertion keeps, as plain Julia does; and the conservative pass's endings at the kept forms (`TraitIndexing._read`
    at `Dynamic{SeriesProvider{…}}`, `Dynamic{ValueProvider{…}}`), types that were under their set before; both counted
    as "the walk's own" from b4. These 2 are the instances the load-cut review judged right to keep (E-589).
- **A tool's own failure:** b3's shadow log printed whole `CodeInstance`s, which overflowed the printer at the ODE port's
  and NetworkDynamics' loads (`logs/ode7-rerun.err`, truncated); from b4 it prints the method instance.

## 3. The ownership refusals, and what each port changed

`pairs.sh` with the pair log on (`logs/pairs-next1.log`, `logs/pairs-next1.txt`; julia `next` 311b2950c3, the rule being in
the library alone; TraitWorld 1dc4205 with the rule; a fresh depot, so that every package's declarations run in its
precompile):

| What | Pirates of the pair written | Pairs through a joined set (the rule's new refusals) |
|---|---|---|
| the library's 26 test files, in sessions | 9 (the tests' own pirates: `PirateScope`, `OwnThird`, `PMThird`, `RepThird`) | 0 |
| the demonstrators (env-demo: the ODE port, TraitCSV, TraitTables, TraitMakie, PlainTables) | 0 | 0 |
| the forks (CSV, DataFrames, Tables) | 0 | 0 |
| NetworkDynamics | 0 | 0 |

**No declaration of the library, the demonstrators, the ports or NetworkDynamics makes a pair through a joined set that
its declarer owns neither side of.** No port changes; no open issue from the ports. Every subtrait of another package's
trait in the ports is declared by a joint owner or has members its declarer owns. The rule's own case is probe 1 and the
library's new test set.

## 4. The counts (E-593)

**Replays per load by mode** (b4; `loads.sh`, `count.jl`; the replay log's kinds: `s` the member in the set's place, `v` a
variable bound by an argument; each load from its image already written, the logs on):

| Load | The present walk (0): walks, replays (s / v) | The walk in full (7): replays (older-older / new side) | The switch (11): replays (s / v), walks and sets left out | Ended instances (0 / 7 / 11) |
|---|---|---|---|---|
| `using TraitWorld` | 37, 1,392 (278 / 1,114) | 7,394 (455 / 6,939) | **1,156** (42 / 1,114); 27, 81 | 36 / 36 / 36 |
| the library late | 37, 2,526 (278 / 2,248) | 14,387 (896 / 13,491) | **2,290** (42 / 2,248); 27, 81 | 12 / 12 / 12 |
| the ODE port | 37, 1,392 (278 / 1,114) | 28,286 (455 / 27,831) | **1,156** (42 / 1,114); 144, 81 | 739 / 741 / 739 |
| the forks | 117, 12,628 (2,280 / 10,348) | 23,627 (10,825 / 12,802) | **11,911** (1,563 / 10,348); 50, 130 | 619 / 618 / 618 |
| NetworkDynamics | 37, 1,392 (278 / 1,114) | 56,533 (455 / 56,078) | **1,156** (42 / 1,114); 160, 81 | 1,696 / 1,698 / 1,696 |

- **Under the switch every replay is at a pair of an older member and an older set.** At the library's, the ODE port's
  and NetworkDynamics' loads they are the same 1,156: the library's memberships of Base's types in Base's sets (the
  review's §4.3, the kind its step 5 moves into the system image). At the forks' load 11,911: the forks' memberships of
  older types in older sets (their joint owners' pairs). The present walk's own count is lower than the full walk's only
  by the cut's parts (bits 2 and 8, (C)), which the switch replaces by the rule on pairs.
- **The ended instances are the present walk's** at every load: the same lists (`loads-l2/ended-*.txt`; the forks' one
  extra in the present walk's run is a `FileWatching` pidlock closure of an image that run compiled again). The full walk
  ends 2 more at the ODE port's and NetworkDynamics' loads, by its conservative pass (§2).
- **`cachecheck`: 0 stale** after every load in every mode, after the corpus (3,912 entries) and after the library's files
  (4,846).
- **statediff, the switch against the walk in full** (`statecmp.jl`): the fast paths the switch leaves set that the full
  walk clears: 73, 126, 300, 218, 395 at the five loads, **every one right** (`harm.jl`, the lookup's fast stop off: 0
  wrong). The interferences the full walk adds and the switch lacks: 2 at each load, both pairs that meet in every world
  (Base's `setindex!` and `get!` on `Dict`). Nothing else differs.
- **What "could join" costs dispatch's state:**
  - against the present walk on this build (`loads-l2.txt`, "could join's cost"): no fast path the switch clears that
    the present walk keeps, at any load; interferences more: 0, 0, 31, 0, 82;
  - against the heads' build after the same loads (`headscmp.sh`, `logs/headscmp-h2.txt`; julia `next` 311b2950c3 with the
    same library): **1 fast path** the switch clears that the heads keep (`LinearAlgebra.^(::UniformScaling, ::Number)`),
    at both the library's and the forks' loads; 119 and 123 interferences more; the switch keeps 122 and 267 fast paths the
    heads' walk clears. The heads hold 2 and 6 interferences the switch lacks, all of pairs that meet in every world (the 4
    beyond the 2: `Durations.==`, `OrderedCollections.hash`, `Durations.round` against Base's and Dates' methods).

## 5. The timings (E-594)

One timing at the end, E-588's form (fresh processes, product setting, strict mode off, one thread, an image already
written; `w145/loads/load.jl`, `w134/plain.jl`). **The heads and the stage in one job, alternating** (`times2.sh t2`,
`logs/times2-t2.txt`; node csp14c01, load 44 to 45 of 128; julia `next` 311b2950c3 with TraitWorld `unified` 1dc4205
and the workspace's environments, against julia `fta1` cb54270936 under the switch with TraitWorld `fta1` 328d25d):

| Load | Heads | The switch |
|---|---|---|
| Dates alone | 36.4, 41.3 ms | 49.7, 27.6 ms |
| `using TraitWorld` | 211, 217 ms | **192, 184 ms** |
| the library loaded late | 275, 286 ms | **259, 248 ms** |
| the ODE port | 782, 773 ms | **624, 604 ms** |
| the forks | 1,740, 1,811 ms | **1,680, 1,626 ms** |
| NetworkDynamics | 3,319, 3,472 ms | **3,029, 2,788 ms** |

- Every load is 5 to 20 % shorter. **Against Dates alone the library's load is still about 5 times longer:** its walk is
  the 1,156 replays of the library's memberships of Base's types in Base's sets (§4), the pairs the review's step 5
  (BaseTraits' memberships in the system image) removes. Move 1 removes the walks of every other pair, which at these
  loads the cut had already mostly left out; what it adds back is the could-join pass at each insertion.
- The forks take 1.7 to 1.8 s on today's heads too: E-589's 1.34 to 1.39 s is of an earlier head, before FT-T2's
  numeric tier. A first run on another node (`times.sh t1`, `logs/times-t1.txt`; csp14c02, load 56 to 60) gave the same
  picture, with the present walk on this build as a control (the ODE port 805 to 818 ms under it, 586 to 669 ms under the
  switch); in its first run under the switch two images were compiled again (the late load's `using CSV, DataFrames`
  62.6 s, NetworkDynamics 61.1 s), which that run's numbers for them do not count.
- Not profiled: no load is longer than the heads', so E-594's criterion asks for no profile.

## 6. The test matrix

| Run | Build | What | Outcome | Log |
|---|---|---|---|---|
| c1 | b1, TraitWorld 33aa31d, the switch | corpus, library | **98 of 103** (X14, Y6, Z9, N13, N14 expected), **26 of 26**; `cachecheck` 0 stale | `logs/check-c1.log` |
| c2, c4 | b2, b3, the shadow log | corpus, library | the same; the shadow log 0 (§2) | `logs/check-c2-shadow.log`, `logs/check-c4-shadow.log` |
| g1 | b3, TraitWorld b473483, the switch | every gate, the stage gates | 139 of 140 (n36: `_sets_joined` outside the deep class), 9 of 9 | `logs/gates-g1.log` |
| n36b to n36d | b4, the library's fixes | n36 | **pass** with 328d25d | `logs/gates-n36d.log`, `logs/n36-libstatic.txt` |
| probes | b2 to b4 | probes 1, 4, P4i, P1i, P5; R1 to R12 under 0, 7, 11 | as §1 and §2 | `logs/p*-b4.log`, `logs/rprobes-*.txt` |
| **r1 (`fullrun.sh`)** | b4, TraitWorld 328d25d, the switch | the corpus, the library, every gate, the ODE suite, the forks' session check, the four programs trimmed | **corpus 98 of 103** (the same five expected); **library 26 of 26**; **gates 140 of 140**, **stage gates 9 of 9**; **the ODE suite passes**; **the forks pass**; **the four programs 0 errors each, outputs equal, PNGs equal** (4.9, 7.5, 7.1, 6.8 MB) | `logs/check-r1.log`, `logs/gates-r1.log`, `logs/suites-r1.log`, `logs/tde-r1.log`, `logs/forks-r1.log`, `logs/m-builds-r1.log` |
| nd | b4, TraitWorld 328d25d | NetworkDynamics' subset (`ndport/scripts/r3_nd_tests.jl`, `env-nd`) | as before: massmatrix 6, doctor 26, the ports' callbacks 14 and fixpoint 3 pass; diffusion 108 pass, 1 fail, 1 error, 24 broken and inhomogeneous 39 pass, 1 error, 12 broken (its two known failures, the counts of `ndport/README.md`) | `logs/ndsubset-r1.log` |

- The ODE suite ran in `wt/fta1-tde`, whose `Project.toml` names `../fta1-tw` (not committed), as FT-T2's.
- **A measurement contaminated by an edit:** the library was edited (n36's fix) while l2 ran; the processes after the edit
  found its images stale and compiled them again, so l2's NetworkDynamics rows under 0 and 7 count a precompile (27,058
  replays, `Base.Precompilation` among the ended instances). l3 counted NetworkDynamics again with no tree changing.
- The trimmed programs are smaller than FT-T2's (4.9 against 5.3 MB for `table`): not attributed (the heads' sizes not
  measured on this day).

## 7. Choices, each with its reason

1. **The sets a declaration joins, by type names** (`_sets_joined`): every set whose type name the written set's reaches
   through the set-in-set entries in force. Ownership is by type names, so the instance does not matter for the owner;
   for "holds already" a member is asked against the set's wrapper (any instance). The runtime's own closure
   (`membership_superset_sets`) answers by subtyping of instances and misses an entry that holds at some instances of a
   pattern written with its variables; the type names over-approximate, which can only refuse more (a parametric
   supertrait joined at some instances only is asked at every instance). Reached through a run-time site (gate n36).
   **Changed after the review (H2, §9):** the names both missed a pair and asked one the declaration does not make; the
   sets and "holds already" are now asked at the instance.
2. **"Holds already" exempts the pairs other than the one written.** A redeclaration of the pair written by neither owner
   stays a pirate's: it ends the entry in force and can change how the member serves the trait (its forwarding). A trait
   declared a member brings its declared members (`members_of`); a closed abstract type declared a member does not bring
   its subtypes: each chose its supertype, and the review names traits only (§4.1). **Changed after the review (H1, H3,
   §9):** a trait's members are read from its entries (every member, a subtrait's, families, closed abstract types), not
   from the candidates; "holds already" only by the declarer's dependency closure.
3. **(B) built and on** (mask bit 2). The review (§4.4) calls (B) optional once dispatch's state is by "could join"; for
   code it is not. An image that defines a set, a method of an older function at it and a membership of an older type in
   it changes code compiled before the image through the image's own method: probe P5 (`probes/p5.jl`, `logs/p5-b3.log`):
   with (B) the switch ends the older caller (`caller(1)` is `:x`); the switch without (B) (mask 9) leaves it at `0`.
   With (B) that is Julia's own insertion, as for a method defined after a declaration.
4. **The removal's walk unchanged, with its state updates.** Taking back a set-in-set membership can make two sets' methods
   unordered, which no could-join bound covers (could join bounds what a later membership adds). Memberships taken back
   are rare (traits §5.13). **Changed after the review (H4, §9):** the removal's walk kept no dispatch state at all; a set
   taken back out of a set now unorders the methods at its two sides (gate n106).
5. **A session's declaration walks every pair** (the switch acts at an activation only): a type defined in the session may
   have code at it, and a session has no image boundary. Its walk keeps no state either: the shadow log over the corpus and
   the library's files, all in sessions, finds no disagreement (§2). **After the review (§9):** a session's declaration
   leaves out what holds already too (rule 8b, which holds by the least fixpoint wherever a membership is declared).
6. **The instance-level fast path set at an image's validation** (`jl_promote_mi_to_current`) is set without a lookup and
   not by "could join". Reasoned, not probed: it serves `verify_call`'s dispatch-edge shortcut; a match dropped at an unmet
   intersection is covered by the absence edge the caller recorded (compiler §5.6), which a later member's membership
   method meets. For the review. **Changed after the review (M2, §9):** set by one match in the could-join mode, as
   `cache_method`'s.
7. **The shadow log's definitions** (§1.5): an interference counts only where the pair meets through a membership (upstream
   leaves out pairs a more specific method covers); an ended instance only where a caller's dispatch or missing-method edge
   at the member's signature is ended, at a pair with a new side (the walk's own bounding of the replayed method's
   instances, which an insertion keeps as plain Julia does, and its conservative passes, which end every specialization
   they meet, are counted apart). Both first counted more and were refined on what they found (§2). **After the review:**
   `tools/cachecheck` asks with the fast stop off, as `harm.jl` does.
8. **The old walk's parts kept, inert under the default.** The packet allows the removal in this stage only if the switch is
   clean. It is clean on every case run (§2), but the shadow log works by running the present walk's state updates and
   noting what they would change, and mask 0 is the present mechanism: removing them now removes what the review needs to
   rerun the log on its own cases. The removal (the cut's bits 2 and 8, the clear-only walks `jl_membership_walk_fast_paths`,
   `membership_lower_at_member`, the walk's state updates, the masks) is left to the small stage after the review.
9. **The library's closure is not the runtime's export.** b1 exported `jl_membership_superset_sets` for the library; the
   library asks by type names instead (choice 1), and b2 removed the export. **After the review (§9):** the library walks
   the entries at the instance itself (`_sets_over`); the runtime gives it the entries naming a set (`jl_set_entries_at`).

## 8. The stop rule

Not met. No case was found where a membership the could-join bound missed changes dispatch: the shadow log is empty on the
corpus, the library's files, R1 to R12, probes 1, 4, P5 and the five loads (§2), the switch's fast paths that the full walk
clears are right (harm 0), and the ended instances are those of the present walk (§4). "Could join" is the bound by
construction for what a later membership adds: in the could-join mode every type that is no `never_member` meets every
set (patterns and bounded variables included: a variable's bound is a subtype question asked in the mode), and no
intersection is unmet. It is not a bound for a membership taken back (§7 choice 4), whose walk is kept.

## 9. After the Opus review of FT-A1

[The review](../../../writeup/reviews/2026-12-13-fta1.md) (merge after changes) and the main session's decisions on it:
H1 and H2 block, H3 is decided (a pair holds already only by the declarer's dependency closure), H4 is fixed if small,
H5 is a Deviations row, M1, M2 and choice 7 are built, and the load's next rules (§8 of the review: 8a, 8b) are built in
this stage. Its probes Q1 to Q7 are in `../fta1-review/` (merged from its branch); their runs here are `r5`.

| Build | julia | TraitWorld | What it adds |
|---|---|---|---|
| b5, b6 | 1ceb8e0a7b | d5186f2 | H1 to H3, M1 (the library); H4, M2, 8a, 8b, `jl_set_entries_at` (Julia); b6 a GC root of 8b's shadow branch |
| b7 | 095d5a2cb0 | 34ab773 | 8b by the least fixpoint, a derived walk never narrowed (the corpus's W2 failed on b6) |
| b8 | 6812fe8c41 | 34ab773 | 8b's satisfaction asked at an entry whose set instance shares the member's variables |
| b9 | 0e78c4c9cd | 34ab773 | **8a withdrawn** (probe P8): every derived pattern is walked |

### 9.1 What each finding became

- **H1, a trait declared a member** (built). Its members are read from the entries at the set and, through each subset, at
  the sets under it (`_members_under`, `jl_set_entries_at`): a subtrait's member, a family, a closed abstract type, a
  subset, at the part of each under the trait; a set's kept forms left out. At an image's load under strict mode every
  membership whose pair written is owned is asked, with the image's other memberships as pending entries
  (`_image_pending`; the early return for an owned member is gone).
- **H2, at the instance** (built). The sets a declaration joins: an entry's set instance at the member, by intersection
  with its pattern (`_instance_at`), then each set's set-in-set entries (`_sets_over`); a pair's holding: the same walk from
  the pair's member, a reached instance of the pair's set by subtyping between instances of one set (`_holds_by`).
- **H3, holding by the dependency closure** (decided by the main session, built). `_dep_closure`: Julia, the declarer's
  owner, a package's `Project.toml` dependencies transitively (an extension's parent and triggers, from Base's record),
  at the prompt the modules a module imports or uses.
- **M1** (built): the warning's text is taken before the declaration (`_declare_pirate!`).
- **The probes** (`../fta1-review/logs/*-r5.log`, b9): **Q2** 12 of 12 told, strict mode's caller unchanged in each (8 not
  told before); **Q3** owner-first accepted (the owner is a dependency), owner-last warned with the pair named (M1),
  `names` accepted (`Int <: OldY` false); **Q1, Q7** stale 0 under 11, 7, 0; **Q6** stale 0 under 11 and 0 (H4); **Q5b**
  2 disagreements under 11 and 0 (H5, C-191).
- **H4, the removal walk** (fixed, `membership_removal_unorder`): a set taken back out of a set clears the fast paths of
  the methods at the member set (and the sets under it) and at the closure's sets, of each pair of one function meeting in
  the could-join mode, at the methods and their instances, records each in the other's list of interferences, ends the
  instances of each at the other's signature with their callers, and lowers the functions' cache entries. Gate
  `n106_removal_unorders` (from Q6, with a caller compiled before the removal).
- **H5** (older, not this stage's fix): compiler's Deviations row C-191, Q5b its expected failure.
- **M2** (built): `jl_promote_mi_to_current` sets the instance's fast path only at one match of the lookup at its
  signature in the could-join mode, with no cache, where the function has a method at a set (counter 15 of
  `jl_membership_shadow_stat`: 0 refusals at the five loads).
- **Choice 7** (built): `tools/cachecheck` asks with the fast stop off.
- **Gates:** `n105_pairs_rule` (H1's four cases by default and under strict mode, H2, H3, M1), `n106_removal_unorders`,
  `n107_derived_pattern_older_instance` (P8).

### 9.2 The load's rules: 8b built, 8a withdrawn

- **Rule 8b, a pair that holds already is no pair,** built by the least fixpoint (compiler §5.5):
  - an entry the world before already satisfies (its member, for every value of its variables there, under its set) is
    not walked, derived patterns included: subtyping is the least relation closed under the entries, and the old one is
    closed under it. An entry whose set instance shares the member's variables (a kept form) is asked at both at once,
    `Tuple{P, Type{I}} <: Tuple{T, Type{S}} where T<:S where S`;
  - for a member whose types are fixed (no set in it, a variable's bounds included, or a set), the sets of the closure it
    was under are left out, with their variable replays, and the derived patterns are searched from the other sets (the
    search adds back each set a derived pattern's own closure reaches);
  - **a derived walk is never narrowed.** The review's wording, "a set of the closure at which the member, at its instance
    and for every value of its variables, was under it", asked at a derived pattern, quantifies over the old values of its
    variables, which the membership grows: on b6 the corpus's row W2 failed in a session (40 patterns `B_k{Z} where Z<:S`
    and `Int` joining `S`: `B_k{Int}` kept `f(::Any)`). The pattern held already as a pattern; its new instance did not.
- **Rule 8a is unsound and is withdrawn** (b9). "A derived kept-form pattern bounded by an image's own set is a new-side
  pair" (its bottom instance holds no value) does not hold: the pattern's instances at the member's types are older types
  whose values older code holds. Probe P8 (`probes/p8.jl`, `pkgs/Q8D`, `Q8P`; `p8.sh`): an image's set `S8` joins the
  older set `X8` with an older method `k(::X8)`; `H8{Z}`, `Compiled{Z}` and `Dynamic{Z}`, each bounded by `S8`, are members
  of `S8`; the older type `M8` joins `S8`. On b8 (8a built), as an image under the switch, older code at `H8{M8}`,
  `Compiled{M8}` (what `compiled_for` makes) and `Dynamic{M8}` keeps `k(::Any)`: **3 stale**; in a session and under 7 and 0,
  0 (`logs/p8-b8.log`). On b9, 0 in every mode (`logs/p8-b9.log`). At the top level such a pattern is left out because the
  members' own walks and their derived patterns cover those instances; leaving the derived walks out loses them. The
  library's loads did not show it, since no older code there is at such a type.
- **The principled form of what 8a aimed at** (a proposal, open issue 284): rule 8b at a derived pattern's new instances,
  the pattern with its bounded variable at the types the membership adds (`Dynamic{Z} where Z<:AbstractVector` for
  `AbstractVector` joining `Indexable`), asked in the world before at each set of the derived walk's closure. At the
  library's load each such instance was under `HasTLength{Int}` already, by Base's kept forms. The nested case (a kept
  form's own instances joining the set, `Dynamic{Dynamic{M}}`) is the design question it leaves.

### 9.3 The recount after H1 to H3

`pairs.sh b6` (`logs/pairs-b6.txt`, `pairs-b6.log`; julia 1ceb8e0a7b, TraitWorld d5186f2, a fresh depot): **the rule
refuses no declaration of the library, the demonstrators, the forks or NetworkDynamics** (0 pairs at each precompile and
load). The library's tests log 14, all their deliberate pirates (9 pairs written, 5 beyond it). No port changes.

### 9.4 The replays per load (E-593; b9, `logs/loads-l6.txt`)

Replays at each load, one fresh process each, images written (julia 0e78c4c9cd, TraitWorld 34ab773; csp14c01, load 65
to 69 of 128). 0: the present walk; 11: the switch (the build's default). b4: the switch before the review (§4); b8: with
rule 8a (`logs/loads-l5.txt`, the library, the late load and the ODE port only, before the job was stopped for b9).

| Load | 0 | 11, b4 | 11, b8 (8a and 8b) | **11, b9 (8b)** | ended instances, 0 / 11 | shadow (7) | harm |
|---|---|---|---|---|---|---|---|
| `using TraitWorld` | 1,392 | 1,156 | 272 | **839** (30 s, 809 v) | 36 / 36 | 0 | 0 of 73 |
| the library late | 2,526 | 2,290 | 524 | **1,658** | 12 / 12 | 0 | 0 of 126 |
| the ODE port | 1,392 | 1,156 | 272 | **839** | 739 / 739 | 0 | 0 of 300 |
| the forks | 12,628 | 11,911 | — | **11,579** | 622 / 618 | 0 | 0 of 187 |
| NetworkDynamics | 1,392 | 1,156 | — | **839** | 1,695 / 1,695 | 0 | 0 of 597 |

- **What 8b removes at the library's load** (839 against b4's 1,156): the walks of the library's memberships of Base's
  types whose closure reaches Base's sets they were under (`AbstractVector` at `HasTLength{Int}`), each at those sets
  with its variable replays.
- **What stays** (`loads-l6/walks-lib-11.txt`): `Callable`'s kept forms (`Dynamic{Z} where Z<:Callable` and `Compiled`,
  136 replays: a new pair, declared by the library for Core's set), `HasTLength`'s kept forms (136: Base's own entries,
  derived again where a derived pattern of the image's sets adds `HasTLength{L}` back to the search), and the derived
  kept forms of the image's own sets at older sets (`Dynamic{Z} where Z<:Indexable` at `HasTLength{Int}`, about 570: the
  96 derived patterns rule 8a took, each changing nothing here only because its instances at the member's types were
  under those sets already). The last two are what §9.2's proposal (8b at a derived pattern's new instances) would remove.
- The counters (`count.jl`): derived patterns the activation's test for a member calls new (8a's, walked) 96 at the
  library's, the ODE port's and NetworkDynamics' loads, 170 at the forks'; walks of an entry already satisfied 0 (the
  library declares no redundant membership); sets left out as held 6; M2's refusals 0, 13 at the ODE port's load, 3 at
  NetworkDynamics'.
- statediff 7 against 11, the direction that matters: the fast paths the switch leaves set and the full walk clears are
  all right (harm, asked with the fast stop off); the full walk adds 2 interferences a load, of pairs meeting in every
  world, as at b4.

### 9.5 The timings (E-594; b9)

`times2.sh t3` (`logs/times2-t3.txt`): the heads (julia `next` 311b2950c3, TraitWorld 1dc4205) and the stage (julia
0e78c4c9cd, TraitWorld 34ab773, the switch) in one job, alternating, two runs each after a warm-up; E-588's form (one
thread, an image already written); csp14c01, load 64 to 66 of 128 from others' jobs.

| Load | Dates alone | Stage (b9) | Heads |
|---|---|---|---|
| (Dates, in the same job) | 37.3 to 46.2 ms | | |
| `using TraitWorld` | | **185, 199 ms** | 203, 216 ms |
| the library late | | **206, 249 ms** | 241, 267 ms |
| the ODE port | | **516, 570 ms** | 709, 790 ms |
| the forks | | **1,439, 1,636 ms** | 1,476, 1,743 ms |
| NetworkDynamics | | **2,624, 2,985 ms** | 3,095, 3,326 ms |

- Every load is shorter than the heads' (the ODE port by a quarter, the others by 2 to 15 %, within a run's spread for
  the forks); about as E-594's b4 numbers (§5: 184, 192 ms for the library; 604, 624 ms for the ODE port), the node
  busier.
- The library's load stays about 4 to 5 times Dates': its 839 replays (§9.4). The next step for it is `Callable`'s kept
  forms in the system image, then 8b at a derived pattern's new instances (open issue 284).

### 9.6 The test matrix on b9

julia 0e78c4c9cd, TraitWorld 34ab773 (b9); compute nodes csp14c01 and csp14c02, load 55 to 69 of 128 from others' jobs.

| Run | Result | Log |
|---|---|---|
| the corpus, through `after.jl` | 98 of 103 (the 5 expected failures of deviation rows: N13, N14 T-200, X14 T-193, Y6 C-184, Z9 T-195); W2 passes again (it failed on b6); cachecheck 0 stale; the shadow log empty | `logs/check-r4.log` |
| the library's 26 files | 26 of 26; cachecheck 0 stale; the shadow log empty | `logs/check-r4.log` |
| every gate in force and every stage gate | 143 of 143 (with `n105_pairs_rule`, `n106_removal_unorders`, `n107_derived_pattern_older_instance`), 9 of 9 | `logs/gates-r4.log` |
| the ODE port's suite | passes | `logs/tde-r4.log`, `logs/suites-r4.log` |
| the forks' session check | passes | `logs/forks-r4.log` |
| the four trimmed programs | table, report, plot, ode: 0 errors, each binary's output equal to a session's (the plots' PNGs equal) | `logs/m-builds-r4.log` |
| NetworkDynamics' subset | as before: massmatrix 6, doctor 26, callbacks 14, fixpoint 3 pass; diffusion 108 pass, 1 fail, 1 error, 24 broken; inhomogeneous 39 pass, 1 error, 12 broken (its two known failures) | `logs/ndsubset-r4.log` |
| the library's ownership tests | 44 of 44 | `logs/probes-b9.log` |
| the review's probes Q1 to Q7 | §9.1 | `../fta1-review/logs/*-r5.log` |
| probe P8 | stale 0 under 11, 7, 0, as an image and in a session | `logs/p8-b9.log` |
| the pair recount | §9.3 (b6) | `logs/pairs-b6.*` |

The same matrix ran on b7 (the corpus 98 of 103, the library 26 of 26, NetworkDynamics' subset, the probes; the full run
stopped for b8) and on b8 (the corpus, the library, the probes, NetworkDynamics' subset; stopped for b9).

### 9.7 The 20 MB log

The branch `fta1-clean` (experiments) is `fta1` rewritten as the review's §9 gives it, without a force push: the first
three commits cherry-picked onto `e5b3a809` with the truncated log in 57db2bfd's place (`git diff fta1 fta1-clean`:
empty; no blob over 1 MB in `e5b3a809..fta1-clean`), then the review's probes merged and this section's work on top.
`fta1` on the remote still holds the blob until it is deleted; `fta1-clean` is the branch to merge.

### 9.8 The merge and the smoke run on the merged heads

The main session accepted the departure on 8a (it removes a skip: the walk only does more) and the merge: julia `fta1`
into `next` (12e5027c34), TraitWorld `fta1` into `unified` (05cd994), experiments `fta1-clean` into `main` (4cc299be),
each merge commit's tree the branch's, no blob over 1 MB in any merged range. `smoke.sh` on the merged heads (`julia-next`
built on a compute node, `build-m1.out`; the workspace's depot):

| Run | julia-next | Corpus | n105, n106, n107, n76, n25, n56, n72 | Static check of GC roots (gf.c, datatype.c, subtype.c, staticdata.c, gc-stock.c) |
|---|---|---|---|---|
| s1 | 12e5027c34 | 98 of 103 | all pass | 2 findings (gf.c stopped at an undeclared `jl_set_dispatch_fast_stop`; staticdata.c an unrooted symbol, from 4704f101b2) |
| s2 | f704c65154 (both fixed) | 98 of 103 | all pass | 3 (gf.c read whole: values rooted by a caller, read from a static global or a struct field) |
| s3 | fbf12a7546 (promised rooted) | 98 of 103 | all pass | **0** |

Logs: `logs/smoke-s1.log` to `smoke-s3.log`, `logs/sagc-s1.log` to `sagc-s3.log`, `logs/build-m1.out` to `build-m3.out`.
The remote experiments branch `fta1` (the stage's first four commits; its tree that of 6ef4f5a3 in `main`; the 20 MB blob)
is deleted after the merge.

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; `ulimit -c 0`. The scripts resolve the
root as `wt/fta1-root` (`TW_ROOT` follows it), each setting a depot of its own (`wt/fta1-depot*`). `MOVE1` sets
`JULIA_MEMBERSHIP_MOVE1` (unset: the build's default, 11).

| Script | What |
|---|---|
| `build.sh <label> [tree]` | build `wt/fta1-julia` (seedcheck first) |
| `probe.sh <file.jl> <label> [args…]` | a probe on the stage's trees, one fresh process per argument set |
| `probes.sh <label>` | probe 1 (four cases), probe 4 in a session (11, 7), probe 4 as images and in a session (0, 7, 11), probe 1 as images (default, strict) |
| `p5.sh <label>` | probe P5 under 11, 9, 7, 0 |
| `rprobes.sh <label> <move1>` | the load-cut review's R1 to R12 under one mode |
| `pairs.sh <label>` | part 1's count: the pair log over the library's tests, the demonstrators, the forks, NetworkDynamics |
| `check.sh <label> [corpus] [lib] [gate patterns…]` | the corpus and the library's files through `after.jl` (cachecheck, move 1's counters), the given gates |
| `loads.sh <label> [loads…]` | the loads counted under 0, 7, 11 (`count.jl`), statediff (`statecmp.jl`), `harm.jl`, the ended instances' diff |
| `headscmp.sh <label>` | dispatch's state after the same loads on the heads and on the switch |
| `gates.sh`, `suites.sh`, `m-builds.sh`, `fullrun.sh` | FT-T2's, on the stage's trees |
| `times.sh <label>` | E-594 |
| `times2.sh <label>` | E-594: the heads and the stage alternating, with Dates alone |
| `b5probes.sh <label>`, `p8.sh <label>`, `ndsub.sh <label>` | after the review: the ownership tests and Q1 to Q7; probe P8 under 11, 7, 0; NetworkDynamics' subset |
| `smoke.sh <label>` | the smoke run on the merged heads (§9.8) |
