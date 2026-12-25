# The architecture's facts: a dossier for the review (E-991)

**What this is.** The facts for a review that asks where the prototype, and Julia proper, can be made simpler or faster at the level of the architecture. It proposes nothing and ranks nothing. Order within a table is by size or by the path of a call, not by importance.

**Not this stage:** the other files here belong to an earlier stage of the same name (E-935 to E-938). The dossier's own files are in [`dossier/`](dossier/).

**Heads.** "`next`": julia f62ad2edb9 (tree `wt/ends-julia`), TraitWorld `unified` 1a8859d, experiments `main` ec254424. "Plain": Julia v1.13.2, 45b6d15e34 (tree `julia-vanilla`). Branches in progress are named where a number comes from them: `keep` (580bb7066a), `mem`, `whole`, `ode`, `drops`; their READMEs were read on 2026-12-25 and may move.

**How to read a number.** Each names its log or README. `X/logs/…` without a tree means `experiments/implementation/X/logs/…`; `keep`, `mem`, `whole`, `ode`, `drops` are in `wt/<branch>-exp/implementation/`. `D/` is this directory's `dossier/`. Times on shared nodes move by up to 1.7 times with the node and its load (§4.0).

**Sections:** 1 the parts · 2 the path of one call · 3 what is recorded about an answer · 4 where the time goes · 5 Julia proper · 6 constraints · 7 what is not known

## 1. The parts

### 1.0 Sizes and how they were counted

- The diff from v1.13.2 to `next` adds 27,813 lines and removes 2,569, in 119 files and 585 commits (`git diff 45b6d15e34 f62ad2edb9`).
- `D/sizes.py` gives each added line outside `test/` (27,675; `test/trimming` is in) to the definition that holds it, comments above it too: `D/functions.tsv`, 1,902 definitions.
- `D/mechanisms.py` gives each definition to one mechanism by its file and name: `D/mechanisms.tsv`. **This is a reading of names.** A function that serves two mechanisms counts once.
- "Commits" are commits with a line that still stands in that mechanism (`git blame`). A commit whose lines were all replaced since is not seen, so it is a lower bound on how often a part was changed.
- "Findings" are the numbered findings in `writeup/record/findings.md` that concern the mechanism, given by hand (`D/findings.py`, table `D/findings.md`). The list holds 507 numbers, from 308 on. Earlier defects are in the ledgers (`attic/writeup/record/`) and are not counted. "Fixed" is a row in the list's §2 or §2b.

| Mechanism | Lines added in Julia | Definitions | Commits | Findings (fixed) | Stages named in the fixed rows |
|---|---|---|---|---|---|
| Memberships: declared, activated, ended | 3,960 | 123 | 94 | 18 (7) | m368 |
| Sets in the type system | 3,535 | 276 | 136 | 26 (18) | m424, m440, t527 |
| Invalidation by definitions, method order, lookup | 3,139 | 223 | 104 | 27 (19) | s475, s550, t498 |
| Declared operations, splits, results | 2,797 | 162 | 133 | 39 (31) | chk1, chk3, decl, ops |
| Closed build: members counted in rounds | 2,125 | 123 | 83 | 24 (8) | ftb |
| Record of calls | 1,885 | 139 | 22 | not separable | (fta3, rep) |
| Member check at first use, its queue | 1,752 | 88 | 59 | 32 (24) | w336, w336b, w352, m384, m494 |
| Policy per method, facts, the G2 bit | 1,579 | 159 | 76 | not separable | – |
| Absences, dropped methods, final cells | 1,401 | 55 | 55 | 31 (25) | m510, t561, ends |
| Inference and optimizer, not separable | 1,195 | 152 | 131 | – | – |
| Session store, images | 1,105 | 94 | 40 | not separable | – |
| Program's check and verifier | 921 | 47 | 45 | 19 (11) | keep, quick2, whole |
| Probes, counters, traces | 728 | 43 | 28 | – | – |
| Reach (which open questions a call's code reads) | 389 | 29 | 18 | not separable | – |
| Waits, interrupts, leases | 181 | 23 | 13 | 15 (12) | m391 |
| Recursion judged by definitions | 164 | 9 | 11 | 15 (11) | ord, rec |
| The rest (codegen, GC, printing, …) | 819 | 157 | 94 | – | – |

In the library (findings only; sizes in 1.2): the bounds engine 171 (77), the present package check 4 numbered (0) and the rows T-203 to T-248, output and printing of programs 43 (6), reports 17 (1).

**Files that grew most:**

| File | v1.13.2 | `next` |
|---|---|---|
| `src/gf.c` | 5,396 | 13,203 |
| `src/subtype.c` | 5,592 | 7,365 |
| `src/datatype.c` | 2,376 | 4,358 |
| `src/jltypes.c` | 4,011 | 4,706 |
| `Compiler/src/abstractinterpretation.jl` | 4,627 | 7,232 |
| `Compiler/src/typeinfer.jl` | 1,792 | 2,847 |
| all of `Compiler/src` (with `ssair/`) | 32,655 | 41,313 |

### 1.1 The mechanisms in Julia

Each: what it does; the rule or guarantee that needs it (`writeup/reference/`, §); what it rests on.

**Sets in the type system.** A trait is an abstract type that types may join later; `All{S,X}` is an intersection of sets.
- Subtyping, intersection, `typejoin`, specificity and type application each ask the entries of a type's `TypeName`, within the world of the question.
- Rule: compiler §4.1, §4.5, §4.9, §4.10. Rests on: memberships (the entries), worlds.
- Places: `subtype_membership` (`src/subtype.c`:1490), `intersect_membership` (5263), `jl_could_join` (2193), `jl_type_all` (`src/jltypes.c`:661), `ask_open_bounds` (2344).

**Memberships.** `@implement` makes an entry on the member's `TypeName`, with a method of `Core.implements` that carries its worlds and its backedges. A walk then finds what the entry changes: calls that said "no", calls that dropped a method, methods whose order or ambiguity changes.
- Rule: compiler §4.2, §4.3, §5.5, §5.6; guarantee facts §10 ("a membership behaves as a method does").
- Rests on: the method table's own invalidation, absences, the index of methods that name a set.
- Places: `jl_declare_membership` (`src/datatype.c`:1554), `jl_activate_memberships` (803, for an image), `jl_delete_membership` (1735), `membership_dispatch_walk_core` (`src/gf.c`:6907, 406 lines, the largest function added), `jl_membership_replay_sigs` (6576), `membership_removal_walk_one` (7594).
- The walk has two parts: absences of the pair ended through `implements`' backedges, and methods *replayed* at the member, as if each were defined again there (compiler §5.5).

**Absences, dropped methods, final cells** (the records of a negative). A negative answer about a set is folded with an *absence edge*: a lookup of `implements(Type{<:X}, Type{S})` that finds nothing.
- Forms in use: (1) an absence edge for a folded `isa`/`<:`; (2) the same edge for a method a lookup dropped, returned by the lookup as *cells*; (3) an edge at the union of the dropped types, one per set; (4) *final cells*, a negative at a pair no membership can change, with no edge; (5) an empty intersection relied on (`relied_meet`); (6) the bound asked by a type application; (7) `nortsite`/"not consistent" where nothing can be recorded.
- Rule: compiler §4.8, "a negative is recorded, or it is not folded". **It is kept by each caller in inference, one by one**; finding 561 lists `typeintersect` and `tmeet` as places that answer without a record, and calls the class a weak point.
- Rests on: memberships, plain edges and `reinfer.jl`.
- Places: `add_absence_edge!` (`Compiler/src/typeutils.jl`:177), `drop_position` (`gf.c`:11752), `ml_matches_dropped` (11866), `drop_unmet_matches` (12091), `membership_absence` (`datatype.c`:605).

**Invalidation by definitions, method order, lookup.** Plain Julia's, extended: the order of two methods at sets is the order of the subsets; a wide cache entry is made only where no member could be served wrongly.
- Rule: compiler §5.1 to §5.4. Places: `jl_method_table_activate` (`gf.c`:5128; plain 2953), `invalidate_intersecting` (4867), `membership_ambiguities` (12945).

**Member check at first use.** The first time a member's type is used at a set, the library checks its methods against the contract. Inference notes each (type, set); a queue outside inference asks; code that rests on an unanswered note waits, and on a failed one ends.
- Rule: compiler §10.4, traits §5.10. Rests on: the library's hook, tasks, the compile queue.
- Places: `jl_member_note_use` (`gf.c`:10497), `member_queue_drain` (10770), `member_hook_at_dispatch` (11050), `member_hook_at_pair` (11069).

**Policy per method.** A method is compiled *plainly* or *by facts*: by facts, a call at a signature that is no fact is a run-time site with the result `Any`. An instance can hold one code of each policy. `G2` is a bit: every edge at any depth is a fact.
- Rule: facts §2 to §6 (G1, G2), compiler §1 to §3.2. Places: `Compiler/src/facts.jl` (500 lines), `jl_compile_method_internal_policy` (`gf.c`:8189), `jl_method_policy` (`src/module.c`), `edges_satisfy_g2` (`facts.jl`:278).
- Readers of the G2 bit: G2's claim, strict mode, what an image keeps, the session store, the counts (compiler §3.2).

**Declared operations, splits, results.** A call of a trait's operation at a value known only by its trait has its declared result, without a lookup. In a session the call becomes a split over the first candidates (`MAX_OPERATION_SPLITS` = 4) and then a table of targets; in a closed build a split over every member, up to 64 (`MAX_CLOSED_SPLITS`).
- Rule: compiler §6.8, §7.1 to §7.4; facts §9. Base's own declarations: `base/declared.jl` (734 lines).
- Places: `declared_operation_result` (`abstractinterpretation.jl`:184), `declared_call_result` (367), `operation_split_type` (1862), `handle_call!` (`ssair/inlining.jl`:1719), `split_table_ptr!` (520), `jl_split_table_ptr` (`gf.c`:3181).

**Closed build: members counted in rounds.** In a program every set is final. The members are those *used*: read from the optimised code of what the program reaches. The first round starts with few; a round that finds more ends what was split with fewer, and infers again.
- Rule: compiler §7.6, facts §13.3. Rests on: splits, the optimizer's output, the compile queue.
- Places: `typeinf_ext_toplevel` (`typeinfer.jl`:2456), `closed_note_used!` (2300), `closed_candidates_grew` (`abstractinterpretation.jl`:1310), `closed_build_reinfer!` (1838), `closed_member_split` (1740). At most 16 rounds; then a set that still grows is left dynamic. One more round, "no member is a fact", if a split had none.

**The program's check and the verifier.** `closed_check` runs the same rounds without code generation and answers whether the program builds (`fully_typed`, `make_executable`).
- Rule: G-6 in goals.md; traits §14. Places: `closed_check` (`typeinfer.jl`:2623), `verify_typeinf_trim` (`verifytrim.jl`:1144; 706 lines added).
- On `keep`: answers that read nothing of the program are kept across sessions; +678 lines over 20 files; notes on each result say what it read.

**Record of calls.** For each frame, what inference settled or left at each call, as data on the result.
- Rule: compiler §3.4. **Its status there: Planned;** written in every check and for fully typed session code, read by `fully_typed`'s session part and its causes, *by no check's verdict*. `recordshadow.jl` (447 lines) compares it with the readers in use, in a log only.

**Recursion judged by definitions.** In code by facts and in closed builds, a call is a recursion of a frame only if it holds every definition the frame's types are made of.
- Rule choice: findings 759, 733. Place: `type_definitions!`, `recursion_by_definitions`, `limited_signature` (`abstractinterpretation.jl`:2927), beside plain Julia's test in `abstract_call_method` (2725).

**Session store, images.** Memberships, member checks and check instances are kept in images as pairs beside the methods. The session store writes what a session compiled (deep G2 roots) as statement lists, compiled into images later.
- Rule: compiler §9. On by default under the setting `all` only; on `keep` it also holds the check's code. Places: `base/sessionstore.jl` (644), `jl_restore_package_image_from_stream` (`src/staticdata.c`:4611).

**Reach.** Bits that say which open questions the code of a call reads, so that dispatch can ask a member's check only where it matters. Used by `jl_apply_generic_reach` (`gf.c`:11500) and codegen.

### 1.2 The mechanisms in the library (TraitWorld `src/`, 28,965 lines; tests 5,468)

| Part | Files | Lines | What | On by default |
|---|---|---|---|---|
| Traits, contracts, `@implement` | trait, implement, operations, traitbase, BaseTraits, bundle, derive, laws, like, contract, namedparts, delete, assume | about 5,400 | The declarations; writes Julia's entries | yes |
| Declared signatures | declared, raises, ownership | 2,309 | `@declare`, owner-only functions, who may say what | yes |
| Member check | check, checkinstance, classify, atbox | 1,825 | The hook's answer, kept as code instances of owner `:member_check` | yes |
| Program's check, package check (the *present* check) | fullytyped, package, standin, composing, strict | 6,127 | `fully_typed`, `_check_methods`: an entry inferred at *stand-ins* for its variables | yes |
| **Bounds engine** (the second check) | bounds, bounds_builds, bounds_workload | 6,689 | The same question by an abstract interpreter of its own (`BoundsInterp`), overloading Julia's inference | **no** (preference `bounds_engine`) |
| Erasing | erasing, callable, dynamic, compiled, runtime | 1,141 | `Dynamic{X}`, `Compiled{T}`, `Callable{A,S}`, forwarders | yes |
| Builds | build, buildbase, build_io, build_errors, session, quick, quick_program, ahead | 3,130 | Trimmed and quick build, replay of the prompt's inputs, replacements of Base's printing | yes |
| Reports | causes, report, errors, hints, surface | 1,696 | Why something is refused | yes |

- **Two check engines answer one question.** The present check runs at each checked module's end; the bounds engine replaces it where compiled in. Known differences: T-203 to T-215, T-246 to T-248 (the present check accepts, the engine is right), 584 (the reverse for rule 5).
- **Stand-ins.** The present check infers an entry at concrete types made up for each variable (`OpaqueBits`-like, `standin.jl`, 1,689 lines). The engine reads variables as such, with stand-ins at some places.
- Branch `ode` adds 17 rules and about 600 lines to `bounds.jl`.

### 1.3 What rests on what

| Mechanism | Needs |
|---|---|
| Sets in types | memberships' entries, worlds |
| Memberships | methods and backedges of `implements`, absences, index of methods at sets, dispatch walk |
| Absences | edges, `reinfer.jl`, lookups that return cells |
| Member check | memberships, compile queue, tasks and locks, library |
| Splits | declared operations, candidate order, dispatch tables |
| Closed build | splits, optimised code, the queue, the verifier, replaced Base methods |
| Program's check | closed build's rounds, cache of its own owner, replaced Base methods |
| Package check (present) | program's check, stand-ins, boundary hook |
| Bounds engine | Julia's inference by overloads, closed program state for some rules, declared signatures |
| Kept checks (`keep`) | session store, notes, absences, hidden-recursion index |
| Quick build | program's check, session replay, an image per set of packages |

## 2. The path of one call

`f(x)` with `x` known only as `x::Trait`. Lines are `next`'s, `Compiler/src/` unless said.

### 2.1 In a session

1. **Dispatch at run time**, if the caller is not compiled: `jl_lookup_generic_` (`src/gf.c`:11244): a cache per call site, then the method cache by the tuple type. On a miss `member_hook_at_dispatch` (11050) looks the method up *once to see whether the call uses a member*, and then `jl_mt_assoc_by_type` (2519) looks it up again to serve it.
2. **Compile:** `jl_compile_method_internal_policy` (`gf.c`:8189) → `jl_type_infer_policy` (597). Inference holds one global lock, as in plain v1.13.2.
3. **Inference of the call:** `abstract_call_gf_by_type` (`abstractinterpretation.jl`:1938), in this order:
   - `declared_operation_result` (184): is it an operation of the trait? Then its declared result; **no edge** (`DeclaredResultInfo`);
   - `operation_split_type` (1862): the candidates; for each, `abstract_call_gf_by_type` is called again with that member's type and `operation = false`. So one written call is inferred once at the trait and once per candidate;
   - `declared_call_result` (367), only in code that reads declarations;
   - `find_method_matches` (2452) → `jl_matching_methods_cells` (`gf.c`:7862): the matches, and the cells of what was dropped;
   - the edges for relied matches and memberships; the note for a member's check (`member_check_answer`, 81);
   - per match, `abstract_call_method` (2725): recursion limits, then `typeinf_edge` (`typeinfer.jl`:1226), then constant propagation, which may infer the same instance again with constants.
4. **Optimizing:** `handle_call!` (`ssair/inlining.jl`:1719) looks the split's methods up from the stored info, or makes a table for the rest (`split_table_ptr!`, 520).
5. **Queue:** what the compiled code invokes is compiled; the member queue is drained (`member_queue_drain`, `gf.c`:10770); code on a failed member ends.
6. **First run of the table:** `jl_split_table_ptr` (`gf.c`:3181) makes the pointer per type met.

**Repeated in a session** (each with its source):
- the lookup at a dispatch miss: twice, as above (`gf.c`:11050, 2519), where the hook is set and an argument may hold a member;
- an instance with callers of both policies: inferred and compiled once per policy (compiler §2.3);
- `return_type` answers: inferred again under the owner `:plain_rt` (`types.jl`:439; compiler §1.4);
- the prompt compiles four instances per new type of result, one a closure over the value (finding 940; plain Julia too).

### 2.2 In a package check

1. The module's end calls `_package_check_at_end` (`TraitWorld/src/package.jl`:998).
2. Per entry method, `_check_methods` (471) makes a signature of stand-ins, and runs `CC.closed_check` with `package = true` (`typeinfer.jl`:2623): the rounds of 2.4, with cache owner = that check.
3. In inference, the boundary hook (`_boundary!`, 165) sees each call with its types; `closed_abstract_hook` (`abstractinterpretation.jl`:758) and `record_pending_lookup!` note what is not settled.
4. Faults narrow the stand-ins and the entry is checked again: `_walk_and_narrow!` (819).
5. The precompile workload then infers and compiles the same methods again at the real types, under the ordinary owner: a passed check compiles nothing ahead (finding 909).

**Repeated:** each checked module is checked on its own: the program's modules cost 0.96 s each (present check) or 0.34 s (engine), after the first (`pkb/README.md`). A trimmed build's process runs `_package_check_at_end` again for every module of the program: 16 modules, 37.7 of 63.4 s (`ftb/README.md`, `ftb/logs/p2-main/`; finding 654). A one-line edit checks the whole package again (654).

### 2.3 In an image

*Writing:* the workload's code as in 2.1, plus the pairs of memberships, passed member checks and check instances. *Loading* (`src/staticdata.c`:4611):
1. objects restored and relocated;
2. the library's image hook, the member checks brought (4676 to 4693);
3. memberships in force *before* the image's other methods (`jl_activate_methods` in two passes, 4715 and 4723, around `jl_activate_memberships`, 4720), each with its walk over methods in force;
4. `insert_backedges` (`base/loading.jl`:1350, `reinfer.jl`:71): each code instance's edges verified: `verify_call` looks up the signature again (486), `verify_absence` asks each pair once (638);
5. module `__init__`s; the library's own as soon as its module is loaded.

**Repeated:** an answer is asked once when the image is written and once per session per edge. Same code in two images of two packages is validated in each. An image can lose code at its own package's load though nothing changed: 3 or 10 codes for the four ports, by load order, 15 or 22 with branch `ode` (`drops/README.md` 1; findings 941, 942). In that stage's random test (12,000 lookups, 200 seeds, 20 memberships each) memberships end 69,593 codes whose lookup finds the same methods and 2,459 whose lookup changed, and 35 answers stay stale.

### 2.4 In a trimmed build

`typeinf_ext_toplevel` (`typeinfer.jl`:2456):
1. `make_executable` first asks `fully_typed` in the session (the check of §1.1). Then a new process loads the packages, replays the program, and builds.
2. The queue (`compile!`, 1963) takes `main`, infers it, optimises it, and queues what it invokes.
3. `closed_note_used!` (2300) reads all reached optimised code for the members it uses.
4. `closed_candidates_grew`: if a set gained members, `closed_build_reinfer!` and `closed_invalidate_callers!` (2261) end every instance with a split of it and its callers; back to 2.
5. If a split had no member, one more round with "no member" as a fact (not in a package's check: its sets gain members later).
6. The verifier reads all code (`verifytrim.jl`); then code generation, LLVM, link.

**Repeated, counted:**

| Where | What | Source |
|---|---|---|
| Target's check | 19,210 frames inferred in 4 rounds; 12,959 instances at the end of an earlier build's check | `mem/README.md` §6; `keep/README.md` |
| Target's own code in the check | 1,619 inferences for 719 instances that hold | `kept/README.md` |
| Target's build | 27,336 frames in 4 rounds; rounds 3 and 4 find no new member and take 5.8 of 14.1 s | `mem/README.md` §6 |
| Check, then build | the same program inferred by rounds twice, in two processes | code |
| Build's start | the packages' modules checked again (2.2) | `ftb` |
| Quick build | the check, then a statement list, then an image process that compiles the program's own code from inference on | `quick2/README.md` |

## 3. What is recorded about an answer

### 3.1 The prototype

| Record | Says | Made | Kept | In an image | Ended by | Read by |
|---|---|---|---|---|---|---|
| Dispatch edge `(n, sig, callees…)` | these methods answer `sig` | `stmtinfo.jl` add_edges | `ci.edges` | verified by `verify_call` | a method that changes the matches | invalidation, image, G2 |
| Edge at the call's own signature `(1, sig, edge)` | as above, where the instance is wider than the call | inference | `ci.edges` | the same | the same | the same |
| Absence edge (`implements` with 0 matches) | the type is not in the set | `add_absence_edge!` | `ci.edges` | `verify_absence`, one ask per pair | a membership of the pair | invalidation, image |
| Cells of a dropped method | why the lookup left it out | `drop_unmet_matches` (C) | become absence edges | as above | as above | inference |
| Cells at a union of dropped types | one absence per set for many | lookup | as above | as above; "every type" where it cannot be named (7,963 of 11,681 records in the random test of `drops`) | any membership of the set | inference |
| Final cell | no membership can change the pair | `jl_membership_final_cells` | nothing | nothing | nothing | the lookup |
| Positive membership | a type is a member by this entry | `record_memberships!` | edge to the membership's method instance; `min_world` | entry in force, or refused | membership taken back | invalidation, world |
| `IR_FLAG_TYPES_PROVEN` | the statement's type tests are proved | inference | on the statement, through inlining | with the code | with the code | codegen |
| Effect bits `nortsite`, `nodyncall` | no run-time site; no dynamic call | inference | `ipo_purity_bits` | yes | with the code | callers' folding, fully typed mode |
| Flag FACTS (`0b100000`) | compiled by facts | compile | `ci.flags` | yes | – | cache lookup by policy |
| Flag G2 (`0b10000`) | every edge at any depth is a fact | `edges_satisfy_g2` at finish | `ci.flags` | yes | with the code | image keep rule, store, strict mode |
| Flag MEMBER_ENDED, OUTPUT | ended by a failed member; inferred for a build's output | the queue; the build | `ci.flags` | no | – | runtime |
| Member note (type, set, caller) | the code rests on this check | `jl_member_note_use` | a list and queue in C | passed checks as pairs | the check's failure | queue, waiting tasks |
| Check instance (owner `:member_check`) | a member's check holds | `checkinstance.jl` | code instance, edges | validated; the library judges a failed one again | its edges | library |
| `CallRecord` | what was settled or left at each call | `callrecord.jl` | analysis results | yes | with the code | `fully_typed`'s session part, reports; no verdict |
| `ClosedTables`, `ClosedCheck` | members used and where, candidate counts, results, flows | the rounds | the check object | not on `next`; on `keep` partly | a round; the check's end | rounds, verifier |
| `AnswerNote` (`keep`) | the answer read members, a build's replacement, a final fact | inference | result, cycle, callers | yes, in the checks' list image | edges of the answer | what to keep across sessions |
| Hidden-recursion index (`keep`) | calls whose limit depended on a frame above | after each question | list image | yes | – | whether kept code may serve |
| Package verdict | the module passed, with its residuals | `_mark_check!`, engine's kept verdict | module binding, image | present check: only with the same dependencies; engine: every question it asked | an ended entry | later packages |
| Declared result, `declared_covers` | what a method or function promises | `@declare`, Base's file | `Method`, `TypeName` | yes | never by itself | inference, check |

### 3.2 Plain Julia v1.13.2

| Record | Says | Kept | In an image | Ended by |
|---|---|---|---|---|
| Dispatch edge | the matches at a signature (`stmtinfo.jl`:25 to 310) | `ci.edges` | `verify_call` (`reinfer.jl`:469) | method change |
| Invoke edge | an `invoke` signature's method | `ci.edges` | `verify_invokesig` (625) | method change |
| Binding edge | a global's partition | `ci.edges`; binding backedges | revalidated | binding replaced |
| Typename backedge | a missing method at a type | `tn.backedges` | re-inserted | method added |
| Effects | purity, nothrow… | `ipo_purity_bits` | yes | with the code |
| `LimitedAccuracy` | the answer depended on frames above; not cached | nowhere | no | – |
| World range | when all of it holds | `ci.min/max_world` | from verification | – |

## 4. Where the time goes

### 4.0 Conditions

- Three new profiles were made (`D/logs/`): the target session on both arms, the first check, and precompiling and loading. perf at 499 Hz, user cycles only, frame pointers; `D/where.py` classes each sample. LLVM's stacks are cut, so LLVM includes JIT linking and whatever asked for it.
- **Times move with the node.** The target session's steps up to "it runs" took 6.4 s on csp14c02 at load 90 (`ends/logs/session.log`) and 3.8 s on csp14c03 at load 100 of 128 (`D/logs/session-next.log`), the same build. Shares are safer than seconds.
- CPU time is of all threads; wall time is given beside it.

### 4.1 The target session

`D/logs/session-next.log` (julia f62ad2edb9, csp14c03, load 103 of 128, images written, third run; 24 inputs: load a CSV, describe, a histogram, fits, an ODE, a plot):

| | CPU s | Share |
|---|---|---|
| all | 3.95 | |
| LLVM and JIT linking | 1.84 | 46.5 % |
| image load | 0.82 | 20.8 % |
| – data restored, relocated | 0.34 | |
| – code validated by its edges | 0.21 | |
| – methods put in force | 0.13 | |
| – memberships put in force | 0.13 | |
| other libraries, libc | 0.40 | 10.2 % |
| garbage collection | 0.22 | 5.7 % |
| inference (of it method lookup 0.04, subtyping 0.01) | 0.20 | 5.1 % |
| Julia's optimizer | 0.20 | 5.1 % |
| code compiled in the process, running | 0.08 | 2.0 % |
| packages' and Base's image code, running | 0.09 | 2.4 % |
| run-time dispatch | 0.01 | 0.2 % |
| the library's own code | <0.01 | 0.1 % |

- Per step the table in the log gives the same split: "the fits" 0.48 s, 0.31 of it LLVM; "solve" 0.15, 0.10 LLVM; `using` 0.86, 0.54 image load.
- **A step that compiles one small function costs about 0.05 s, 0.03 to 0.04 of it LLVM.** Each of the seven inputs that only define a function is one.
- Compiled instances of the packages' code: 24 at the base, 23 with the packages typed whole (`whole/README.md`). Of the 24, 15 are Base's display code; with all 24 in the image the first look takes 81 ms for 173, `describe` 3 for 193 (finding 909).
- **The plain twin** (v1.13.2 with upstream CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5; the same tasks without the schema and `main`; `D/logs/session-plain.log`, same node, load 105): 33.4 s of CPU.
  - LLVM 16.7 s (49.8 %); image load 3.7 (11.1 %: validation 1.37, restore 1.21, methods 1.07); other libraries 3.0 (8.9 %); inference 2.9 (8.7 %, of it lookup 0.44, subtyping 0.25); optimizer 2.9 (8.7 %); GC 2.65 (7.9 %); run-time dispatch 0.13.
  - Steps, unsampled: `using` 14.4 s of wall time for 5.2 s of user CPU (the rest was not located, §7; 6.0 s in `ux1`), load and show 4.6, first saved histogram 9.9, fits 1.7, solve 1.2, data and solution 5.2. An input that only defines a function: 0.05 s, as on the prototype.
  - The shares of LLVM are alike in both arms (47 and 50 %), the amounts are not.
- **Older, three arms** (`ux1/README.md`, E-971): prototype 5.0 s, plain 30.3 s, Python 1.2 s to the end of step 6. Plain compiles 66 instances to show the table, 404 for the first saved histogram, 226 for the last figure. The packages differ as well as Julia: it is no comparison of the compilers.

### 4.2 The first check of a program in a session

`D/logs/check.log` (csp14c06, load 56 of 128). Unsampled 6.12, 6.13 s; the same question again 0.22 s. One earlier step, reading the build's Base, 0.18 s.

| The first check, sampled 6.20 s | CPU s | Share |
|---|---|---|
| all threads | 6.87 | |
| inference | 2.91 | 42.4 % |
| – the compiler's own code | 1.58 | |
| – method lookup | 0.68 | |
| – subtyping, intersection | 0.35 | |
| – types made | 0.20 | |
| – allocation | 0.10 | |
| Julia's optimizer | 1.90 | 27.6 % |
| garbage collection | 0.92 | 13.4 % |
| LLVM and JIT linking | 0.88 | 12.9 % |
| other libraries, libc | 0.15 | 2.2 % |
| the library's own code | 0.04 | 0.6 % |

- The check generates no code for the program. The 0.88 s of LLVM is code compiled *for the check's own running*.
- Rounds: 3.91, 1.42, 0.57, 0.44 s (`mem/logs/rounds.log`); rounds after the first are 38 % of the whole.
- Of 12,959 instances, 12,610, with 90 % of the inference time, neither read a member nor name a type of the session; 4.3 of 5.1 s is Base's code; their typed trees are 4.2 MB compressed, read back in 50 to 65 ms (`keep/README.md`, E-982).
- On `keep`: 6.15 to 6.20 s → 1.98 to 2.15 s; a second program 1.10 → 0.72 s; the first session of a new depot 4.9 s, and its image (38 MB) written in the background in 7 s (`kept/logs/turns-k.log`, no other work on the node). Loading and validating the image 0.16 s. Of its load (7,072 samples): restore 141, backedges 105, scan of new code 90, methods 79 + 77, `verify_call` 54 (`kept/logs/loadprof-a.log`).
- Plain Julia has no such check. Its nearest is the verifier at the end of a `--trim` build.

### 4.3 The quick build

After an edit, 2.1 to 2.2 s (`quick2/logs/times.log`, load 94 of 128):

| Part | ms |
|---|---|
| the check | 1,122 |
| statements written | 123 |
| image process (Julia's start 265 of it) | 880 to 960 |
| link | 31 to 37 |

First of a session: Base read 255, check 5,710 to 5,860, statements 360 (`quick2/logs/first.log`, load 49), 7.7 s in all; `keep` 3.7 s. First of a set of packages: 170 to 225 s to prepare an image of 340 MB, once. The packages' compiled code comes from that image. Plain Julia has no counterpart measured.

### 4.4 The trimmed build

The target, `quick/logs/c1.log` (csp14c04, load 22): the object 24.8 to 25.2 s, link 0.09 to 0.14 s; one thread for LLVM 32.8 s; `-O0` 23.5 s. Sampled at one thread, 33.0 s:

| | s | Share |
|---|---|---|
| LLVM, for the output | 9.84 | 29.9 % |
| before the output: start, packages, script | 5.49 | 16.7 % |
| inference | 4.88 | 14.8 % |
| Julia's optimizer | 4.35 | 13.2 % |
| LLVM, for the process's own code | 3.28 | 9.9 % |
| garbage collection | 1.68 | 5.1 % |
| writing files | 1.67 | 5.1 % |
| process's own code inside inference | 0.82 | 2.5 % |
| code generation to LLVM | 0.50 | 1.5 % |
| image data | 0.38 | 1.2 % |
| verifier | 0.05 | 0.2 % |

The session's `make_executable` adds its check before that. On another node: trimmed 36 s, quick 13.6 s (`sc2/README.md`).

Against plain Julia at a program of the same task (`ftb/README.md`, `logs/p2-main/`, csp14c25, load 60):

| Program | object, s | inference and optimizer | code generation and LLVM |
|---|---|---|---|
| hello, plain v1.13.2 | 5.7 | – | – |
| hello, `next`, without the library | 11.3 | – | – |
| 16 small modules, plain v1.13.2 | 12.4 | 1.2 | 6.2 |
| the same program on `next` | 21.4 | 7.1 | 8.1 |
| fully typed, 16 modules | 63.4 (37.7 checks) | 6.7 | 6.8 |
| table | 22.7 | 5.2 | 5.9 |
| ODE | 29.4 | 8.1 | 7.3 |

### 4.5 Precompilation and loading

Precompiling into an empty depot, dependencies present (`D/logs/load-next.log`, csp14c03; CPU seconds of all threads):

| Package | Wall s | CPU s | LLVM | Inference | Optimizer | Library's own code | Other |
|---|---|---|---|---|---|---|---|
| TraitWorld | 26.3 | 36.8 | 23.8 (65 %) | 1.8 | 1.6 | – | libc 4.1, runtime 2.2 |
| TraitTables | 5.4 | 6.7 | 4.0 (59 %) | 0.4 | 0.35 | 0.1 | |
| TraitCSV | 12.9 | 13.4 | 2.0 (15 %) | 4.0 (30 %) | 4.1 (30 %) | 0.1 | GC 1.6 |
| TraitMakie | 20.3 | 21.7 | 7.1 (33 %) | 1.9 | 1.4 | **7.0 (32 %)** | libc 1.6 |
| ODE port | 6.0 | 7.2 | 4.1 (57 %) | 0.55 | – | – | image load 0.6 |

- What TraitMakie's 7.0 s in the library's image code are was not located (§7).
- Each row is the package alone. The ODE port's inner packages (ODECore and others) are not in it. `kept/logs/loads-k.log`, on an idle node, counts what a package builds of its own dependencies too: library 20.2, TraitCSV with TraitTables 16.0, TraitMakie 18.1, the ODE port with its inner packages 21.9 s.
- With the engine compiled in and the packages typed whole, precompilation is 19 to 111 % longer and images up to 3.4 times as large (`whole/README.md`). ODECore's check in the engine 18.7 s, on `ode` 36.5 to 58.7 s.

Loading all five in a new process: 750 to 797 ms, first 1,117 (`D/logs/load-next.log`); 526 to 544 ms on an idle node, the library alone 229 to 235 (`kept/README.md`). Sampled, five processes, 5.25 s of CPU with Julia's start (1.15 s, the system image's restore 0.64):

| | s of 5.25 |
|---|---|
| data restored, relocated (Julia's own image 0.64 of it) | 1.43 |
| code validated by its edges | 0.71 |
| memberships put in force | 0.61 |
| methods put in force | 0.60 |
| LLVM | 0.44 |
| garbage collection | 0.31 |
| packages' `__init__` | 0.07 |

Loads in instructions: TraitWorld 1.658 G, the ports 5.553 G, four plain packages 1.255 G on the same Julia (`ends/logs/cost*`).

**Plain Julia** (v1.13.2, upstream's packages; `D/logs/load-plain.log`, csp14c03, load 106 of 128):

| Package, precompiled alone | Wall s | CPU s | LLVM | Inference | Optimizer |
|---|---|---|---|---|---|
| CSV | 28.5 | 39.8 | 28.0 (70 %) | 1.8 | 2.1 |
| DataFrames | 32.7 | 43.6 | 27.8 (64 %) | 2.9 | 3.2 |
| OrdinaryDiffEqTsit5 | 11.6 | 14.3 | 9.0 (63 %) | 1.0 | 1.0 |

- CairoMakie was not precompiled again (many minutes).
- Loading CSV, DataFrames, CairoMakie and OrdinaryDiffEqTsit5: 13.2 to 16.3 s of wall time, five processes; 5.5 s of user CPU each, Julia's start in it. By class, five processes, 27.7 s: validation by edges 6.1, restore 5.7, methods in force 4.9, GC 3.4, image code 2.8, LLVM 0.8. The wall time beyond the CPU was not located (§7).

### 4.6 The prompt

- The display of a result: 36 to 72 ms per new type of result, plain v1.13.2 the same (finding 745, `ux1`). Four instances per type; 60 of the 183 instances a session compiled (finding 940).
- An input that defines a function: about 0.05 s, mostly LLVM (4.1).
- A definition of a plain method: 6,000 definitions 18.83 G instructions (`ends/logs/`); up to 9 % moves with the linker's placing of lowering's interpreter (finding 936).
- The first solve compiles again code that the image had and lost at its own load: 23.4 → 58.5 ms (`ode/README.md`; findings 941, 942).

### 4.7 Reports, and the compiler itself

- A report of what is not fully typed: 5.2 s first (17.0 before stage `rep`): closed check 66 % (inference 31, optimizer 26), compiling the reporting code 21 %, the session's record query 7 % (`rep/README.md`). 82 % of 8,564 instances are Julia's own at Julia's types.
- On a compile-heavy workload code generation is about 74 % of compiling; of it LLVM's optimization 84 % at `-O2`, emission 7 %, machine code 6 % (`e548/README.md`). The compiler compiled *by facts* runs 3.3 times slower outside code generation, mostly run-time dispatch (same).

### 4.8 The eight places side by side

Shares of CPU time. "–": not separated by that profile.

| | Inference | Optimizer | LLVM | Link | Lookup, subtyping | Invalidation, image | GC | Library's code |
|---|---|---|---|---|---|---|---|---|
| Session | 5 % | 5 % | 47 % | in LLVM | 1.4 % (inside the first two) | 21 % | 6 % | 0.1 % |
| First check | 42 % | 28 % | 13 % | in LLVM | 17 % (inside the first two) | 0 | 13 % | 0.6 % |
| Trimmed build | 15 % | 13 % | 40 % | 0.3 % | – | 1 % and the start | 5 % | – |
| Precompile TraitWorld | 5 % | 4 % | 65 % | in LLVM | 1.4 % | 1 % | 1 % | – |
| Precompile TraitCSV | 30 % | 30 % | 15 % | in LLVM | 8 % | 3 % | 12 % | 0.7 % |
| Load | – | – | 8 % | in LLVM | inside the image's 65 % | 65 % | 6 % | – |
| *Plain:* session | 9 % | 9 % | 50 % | in LLVM | 3 % (inside the first two) | 11 % | 8 % | – |
| *Plain:* precompile CSV | 4 % | 5 % | 70 % | in LLVM | 0.7 % | 0.8 % | 2 % | – |
| *Plain:* load | 0.1 % | 0.1 % | 3 % | in LLVM | inside the image's 61 % | 61 % | 12 % | – |

## 5. Julia proper

### 5.1 How v1.13.2 does it

Lines in `julia-vanilla`.

**Recursion limited by the frames above a call.** `abstract_call_method` (`Compiler/src/abstractinterpretation.jl`:623) walks up the stack for a frame of the same method. Where one matches (`edge_matches_sv`, 761: the parent's method must match too, unless a hard limit), `limit_type_size` (`typelimits.jl`:17) widens the signature if it grew against that frame.
- The source says so: "this heuristic depends on the non-local state, so we must record the limit later".
- A limited answer is marked (`poison_callstack!`) up to that frame. It is not cached. Each other caller below infers it again.
- So an answer may depend on who asked first (issue 45388 below).

**One cache per owner.** Each code instance has an `owner`; `NativeInterpreter`'s is `nothing` (`types.jl`:419). A cache lookup is by instance, owner and world (`cicache.jl`:66 to 84). Two owners share nothing. A frame of another owner does not count for the recursion test (`edge_matches_sv`).

**Images hold what a workload ran.** `enqueue_specializations!` (`Compiler/src/precompile.jl`:279) takes what was inferred or compiled while the package precompiled (`newly_inferred`, `src/staticdata_utils.c`:85) and `precompile` statements. Nothing says which declared signatures are to be held.

**Invalidation by edges and worlds.** A new method (`jl_method_table_activate`, `src/gf.c`:2953) ends code whose recorded signature it meets, unless a more specific match still holds; ending a code ends its callers through backedges, at any depth (`invalidate_code_instance`, 2168; `_invalidate_backedges`, 2216). **The caller ends even where the new answer is equal.** At load, `insert_backedges` (`reinfer.jl`:71) looks up every edge's signature again (`verify_call`, 469), with a short way by the stored interference graph.

**Optimizing per instance.** `optimize` (`optimize.jl`:1034) runs eight passes (`run_passes_ipo_safe`, 1058) once for each instance *and once for each constant-propagated variant*. The optimised tree is stored compressed only where it can be inlined; otherwise a caller that needs it infers again (`compile!`, `typeinfer.jl`:1636, asks `typeinf_ext` with `SOURCE_MODE_GET_SOURCE`).

**From inference to LLVM.** `add_codeinsts_to_jit!` (`typeinfer.jl`:1573) gives one instance after another to the JIT. One global lock holds inference (`jl_typeinf_lock`, `src/gf.c`:416, 478); LLVM's own work is outside it. All code is compiled at the session's one level before its first run; the interpreter runs top-level code that does not require the compiler (`jl_code_requires_compiler`, `toplevel.c`:434) and modules set to `compile=min`.

**The compiler's own code in a session.** The system image holds the compiler compiled for `NativeInterpreter`. An `AbstractInterpreter` of a package's own, or a method added to a function of `Compiler`, compiles what it uses of the compiler for its own type, or ends that part of the image.

**The prompt.** `eval` of the input on the backend; `print_response` (`stdlib/REPL/src/REPL.jl`:621) → `__repl_entry_display` → `Base.invokelatest(display, val)` (606) → `display(::REPLDisplay, ::MIME, x)` (556) → `show(io::IOContext, mime, x)`. Each method specializes on the value's type; the value is handed to the backend in a closure of its type.

**A trimmed build.** `typeinf_ext_toplevel` (1720) → `compile!` (1636): one queue from the roots, no rounds; what stays dynamic is found by the verifier at the end. Every program infers its code anew, but may take inferred code of images (below, 58834).

### 5.2 What upstream has tried, plans or refused

Two kinds of source, marked in the last column:
- **log**: the commit is in the local v1.13.2 history; date and number read there;
- **page**: the GitHub page was read on 2026-12-25 through a tool that answers questions about a page. Figures are its reading of the authors' words and were not checked a second time. "v1.13.2 has it" is not claimed for anything after 2026-10-14.

Links: `https://github.com/JuliaLang/julia/pull/<n>` or `/issues/<n>`.

**Recursion limits and the order of inference**

| Number | Date, state | One sentence | |
|---|---|---|---|
| [45388](https://github.com/JuliaLang/julia/issues/45388) | 2022-05-20, open | "Typeinference depends on execution order but should not"; no plan stated. | page |
| [48059](https://github.com/JuliaLang/julia/pull/48059) | 2022-12-31, open, no merge | Limits by the whole path of the recursion, not one edge; open doubts about termination and inference time. | page |
| [50694](https://github.com/JuliaLang/julia/pull/50694), 50696 | 2023-08, merged | Permits recursive type traits, and reducers that recurse indirectly. | log |
| [56551](https://github.com/JuliaLang/julia/pull/56551) | 2024-11-14, merged | A cycle's inference is completed even for recursive cycles. | log |
| [59974](https://github.com/JuliaLang/julia/pull/59974) | merged 2025-11-01; in 1.13 2026-09-20 | All methods of a cycle are visited again; before, `Union{}` could be cached for some. | log, page |
| [61264](https://github.com/JuliaLang/julia/pull/61264) | 2026-03-15, merged | Constant propagation's unfinished results are cached, so that it ends. | log |
| [63516](https://github.com/JuliaLang/julia/issues/63516) | 2026-10-01, open | The limiter takes two unrelated `ComposedFunction`s for a recursion; 49.7 s against 6.1 s on 1.13.1; 1.2 million frames thrown away. | page |
| [63933](https://github.com/JuliaLang/julia/issues/63933), 63934 | 2026-10-18, closed, backported 2026-11-10 | Limited answers, not cached, still stored backedges; a chain of them overflowed the stack at invalidation. | page |
| [64116](https://github.com/JuliaLang/julia/pull/64116) | merged 2026-12-03, for 1.14 | A caller in progress reuses its own limited answers; Hecke's precompilation from no end in 10 min to 57 s; repeats through different callers stay. | page |
| [64479](https://github.com/JuliaLang/julia/pull/64479) | closed 2026-10-30, as a duplicate | The same kept on the stack for every caller below the cause: 595,000 frames for 67,000 instances on 1.13.3, 75,000 with it. | page |

**Inference, the JIT and locks**

| Number | Date, state | One sentence | |
|---|---|---|---|
| [46825](https://github.com/JuliaLang/julia/pull/46825) | 2022-11-23, merged | Removed the lock on inference. | log |
| [55106](https://github.com/JuliaLang/julia/pull/55106), [56179](https://github.com/JuliaLang/julia/pull/56179) | 2024-07-14, 2024-10-18, merged | Code generation without one big lock. | log |
| [56880](https://github.com/JuliaLang/julia/pull/56880) | 2025-01-02, merged | Inference says what to compile, by code instances as edges. | log |
| [60689](https://github.com/JuliaLang/julia/pull/60689) | 2026-01, merged | Took the global lock back "temporarily": trampolines between code compiled at once cost more than threads gained ([60241](https://github.com/JuliaLang/julia/issues/60241)). | log, page |
| [61255](https://github.com/JuliaLang/julia/pull/61255) | merged 2026-04-28, for 1.14 | Several code instances go to the JIT as one batch; removes that lock. | page |
| [64019](https://github.com/JuliaLang/julia/issues/64019) | closed 2026-11-04 | 1.14.0-alpha1's link time grew with the session; 1.13.2 does not have it. | page |
| [61888](https://github.com/JuliaLang/julia/pull/61888) | 2026-05-23, draft | Interpret first, compile hot code in the background; no gain for precompilation measured; objections: predictability, long loops; the `-O0` middle level was given up. | page |
| [61957](https://github.com/JuliaLang/julia/pull/61957) | 2026-06-29, merged | A package image respects the optimization level asked for. | log |
| [60259](https://github.com/JuliaLang/julia/pull/60259) | 2025-12-10, merged | Compiles a closure's code when its type is known. | log |

**Images, loading, precompilation**

| Number | Date, state | One sentence | |
|---|---|---|---|
| [47184](https://github.com/JuliaLang/julia/pull/47184) | 2022-12-27, merged | Native code in package images. | log |
| [48054](https://github.com/JuliaLang/julia/pull/48054) | 2023-01-05, merged | No extra inference while an image is written. | log |
| [54894](https://github.com/JuliaLang/julia/pull/54894), [56499](https://github.com/JuliaLang/julia/pull/56499) | 2024-11-01, 2025-01-15, merged | Forward edges in each code instance; their validation written in Julia. | log |
| [58131](https://github.com/JuliaLang/julia/pull/58131) | 2025-05-28, merged | One method table for all functions. | log |
| [58948](https://github.com/JuliaLang/julia/pull/58948) | 2025-07-22, merged | Stores which methods meet which; loads 10 to 20 % shorter, about half of an earlier loss. | log, page |
| [58172](https://github.com/JuliaLang/julia/pull/58172) | 2025-04-22, merged | Large inferred trees are no longer stored. | log |
| [57435](https://github.com/JuliaLang/julia/issues/57435), 65011 | closed 2026-12-25, in 1.14 | Binding backedges of an image are inserted only when a binding is replaced; loads 2 to 7 % shorter. | page |
| [63859](https://github.com/JuliaLang/julia/pull/63859) | merged 2026-10-20, for 1.14 | A system image's build kept no inferred tree and inferred Base twice; 159 → 127 s; a trimmed program 16.2 → 14.6 s. | page |
| [59850](https://github.com/JuliaLang/julia/pull/59850) | 2025-10-16, merged | The REPL's own precompile workload again. | log |
| [1.13's highlights](https://julialang.org/blog/2026/09/julia-1.13-highlights/) | 2026-09-10 | Precompiles about 30 % faster than 1.12; objects of images are not marked by the collector ([61474](https://github.com/JuliaLang/julia/pull/61474)). | page |
| [Newsletter, July 2026](https://julialang.org/blog/2026/07/this-month-in-julia-world/) | 2026-07 | Compile times "have continuously regressed since v1.10"; a list of PRs on it (61920, 62031, 61958, 62238, 61982, 61967 and others). | page |

**Invalidation**

| Number | Date, state | One sentence | |
|---|---|---|---|
| [62297](https://github.com/JuliaLang/julia/pull/62297) | merged and reverted in 1.13, 2026-09-01 | End code at any ambiguity: "an insufficiency in the `.edges` format", which does not say whether an ambiguity was seen. | log |
| [63227](https://github.com/JuliaLang/julia/pull/63227) | 2026-09-20, merged | A "no method" edge ends when a method is deleted. | log |
| [62658](https://github.com/JuliaLang/julia/pull/62658) | 2026-08-07; landed about 2026-11 | No edge for a call that taught inference nothing; Static.jl's recompiling 23.8 → 1.2 s. | page |
| [blog, 2020](https://julialang.org/blog/2020/08/invalidations/) | 2020-08 | How invalidation works and what causes it. | page (project's own research note) |
| Early cutoff: keep a caller whose callee's new answer is equal | – | **Nothing found** in one search. The project built one and removed it (§6.4, the code slot). | search |

**Trimmed programs, dynamic calls**

| Number | Date, state | One sentence | |
|---|---|---|---|
| [58817](https://github.com/JuliaLang/julia/pull/58817) | 2025-06-27, merged | The trim mode goes to inference. | log |
| [58834](https://github.com/JuliaLang/julia/issues/58834), 61983 | closed 2026-07-09 | A trimmed build could take code inferred without its settings from images; it has a cache of its own now (1.14). | page |
| [62559](https://github.com/JuliaLang/julia/pull/62559) | 2026-07-29, draft | `TypedCallable{A,R}`: a callable with stated types, called in the latest world; a second part is to serve `--trim`. | page |

- Whether REPL display's cost per type has an issue of its own: one search, none found.
- `writeup/record/julia-1.14-scan-2026-10-27.md` lists 1.14's changes by the prototype's patched areas (binding partitions 62452, `reset_safe` 60281, syntax versions 60018).
- Not looked for: talks (by the newsletter, JuliaCon 2026 has one on compile times); issues before 2020.

## 6. Constraints that bind every proposal

### 6.1 The guarantees

- **G1** (facts §2.1): code by facts computes what plain code computes, in the same world, with the same effects, or raises. Exception: values decided by inference.
- **G2** (facts §2.2): deep G2 code is ended only by a definition that changes dispatch at one of its facts, a binding redefined, or a membership of a pair it relied on. Exceptions are listed there.
- **Strict tier** (facts §2.3): with strict mode, only a stakeholder's change.
- **Plain code** (facts §13.1): keeps all of Julia's inference, speed, invalidation, results. A program that loads no library behaves as v1.13.2.
- **The goals** (goals.md §1): G-1 less recompilation; G-2 no slowdown where types are known; G-3 what is compiled is kept; G-4 downsides small and stated; G-5 better errors; G-6 fully typed code is exactly the code that compiles ahead; G-7 a path for the ecosystem; G-8 one mechanism, easy to teach.
- **Tensions that stand:** goals.md §3, 18 rows. Near this review: GT-3 (compiler and Base are plain), GT-7 (split tables per session), GT-8 (code outside the deep class), GT-9 (cost for code without traits), GT-12 (check at each edit), GT-39 (the package check multiplies precompile time), GT-43 (the build's process with hooks).

### 6.2 What the user decided, not open

| Decision | Place |
|---|---|
| Fully typed is a property of the package; another fully typed package does not change it. | findings §3, 2026-12-23 |
| The check at the bound stays; open is how good it is. | findings §3, 2026-12-23 |
| So: a plain package's member may end a verdict; a fully typed package's may not. | the same |
| Assumptions are written with `@assume`, listed, checked at run time. | findings §3, 2026-12-23 |
| An ambiguity between two packages' methods is tolerated and reported; whoever loads both breaks it. | findings §3, 2026-12-23 |
| A guarantee may not require a caller to know whether an API is concrete or generic. | goals.md §1; alternatives §8 |
| No claim of better steady-state speed; only no regression, and `compiled_for`. | goals.md §1 |
| One implementation, on a patched Julia; stock Julia is a baseline only. | CLAUDE.md; alternatives §9 |
| The session store is built (2026-12-05). The setting `all` is a user's choice. | CLAUDE.md; alternatives §4 |
| Defects of plain Julia are recorded; fixed only if made worse here or against a guarantee. | CLAUDE.md, 2026-12-23 |
| Principled fixes at a rule, never a patch at a case. The ports follow the design. | CLAUDE.md |
| Profile before a change for speed; a slower compiler is tolerable for now. | CLAUDE.md, 2026-12-04 |
| The overarching aim: one session from a CSV to a binary, guided by Rust, Swift, Mojo. | `plans/2026-12-24-one-session.md` |
| An intermediate quick build without the compiler inside is wanted. | finding 808, 2026-12-24 |

### 6.3 Rules that bind a change

- A change that touches Base, or a type the ecosystem specializes on, is flagged first, with the guarantees for plain code it touches and a proxy measured (CLAUDE.md).
- A membership's entry is ended by its world, not removed from its list: readers take no lock, and a task in an older world may need it (alternatives §2).
- A session's facts can change; a program's cannot. A guard for the one is not inherited by the other (lessons §1).
- What a build may assume of the packages' code is decided by who asks for it: the output's rules or the process's (findings 611 to 613, 643 to 649).
- An image's code of the library must hold wherever it is loaded; the library's `__init__` runs wherever Julia runs one (compiler §10.1).

### 6.4 Tried and not taken

`writeup/design/alternatives.md`; those near this review:

| What | Why not | § |
|---|---|---|
| The check of the member inside inference, in place | the hook runs Julia code where the runtime may not wait | 2 |
| The member check's failure ends the instance's cached code | what rests on it is the *code*, not the instance | 2 |
| A forward index of each check's cone | no kept instance to read, drops constants' instances, goes stale | 2 |
| Pointer tables and witness tables for dynamic values | replaced by the split at the call | 3 |
| The facts policy as package code (an interpreter of the package's own) | replaced by the mode in the compiler | 4 |
| A code slot per call site, with a caller marked and checked again where a callee's answer is equal | kept one instance and no time on nine loads; +8.5 % on one Base test, +15 % machine code | 4 |
| G2 one level deep; G2 found by a walk where read; "ask for a deep callee" | did not say which code loads end; more code; more than half of a port's instances rest on such callees | 4 |
| Guarded devirtualization at run-time sites | a failed guard is a silent cliff | 4 |
| A global filter that ignores later definitions | unsound for ordinary code | 9 |
| Caches across sessions by load order, by view, by environment | plain code's validity depends on load order; emptied by any manifest change; 8 ms per part | 7 |
| Remembering an image's validation for an unchanged environment | 0.6 to 0.8 s of a 3.7 to 4.3 s load, moderate for its complexity; a branch exists | 7 |
| Validity by fingerprints of the stakeholders' methods | Julia's own validation is exact and as fast | 7 |
| A store of optimised trees | code generation is twice inference on the session measured | 7 |
| A content key and an own loader for stored machine code | needs a relocation of its own; F-27, C-52, planned in facts §12 | 7 |
| Loading a stored entry at the first miss | not taken *then*; recorded as a proposal | 7 |
| Workloads off, the store in their place | precompile 74 → 39 s, but the session 7.3 to 7.6 s against 2.9 to 3.1 | 7 |
| A closed build's rules as a list | replaced by "what is final" as the one input | 8 |
| Every place typed by an abstract type as a set by use | counts every value of a type that leaves the followed code | 8 |
| A build's queue bounded by a count of instances, then by depth | cut splits; did not end | 8 |
| `live`: a member counts when its frame is inferred | −9 % of the check; in a trial, on `mem` (not refused) | mem §6 |
| The library's image as home of the kept check | load +120 ms for everyone, only 6.8 → 6.0 s | kept §3 |

Lessons that restrict (lessons.md): a cost beside a rule is not the rule's until a profile says so; a cache recurs only where its keys recur; a cache is keyed by what stays the same across the edit it should survive.

## 7. What is not known

**Measurements missing**
- Why TraitMakie spends 7.0 s of its precompilation in the library's image code (4.5). The profile keeps no names for it.
- Where the time of ODECore's own precompilation goes: the new profile holds only the ODE port's outer package.
- The JIT's linking apart from LLVM's passes: LLVM keeps no frame pointers.
- How much of a session's LLVM time is the optimizer and how much emission, on the target session. Only `e548`'s workload has it.
- The kernel's time and the file system's (page faults of images): perf counts user cycles only here. Plain Julia's `using` took 13 to 16 s of wall time for about 5 s of user CPU, so its wall time here compares badly with other nodes' (6.0 s in `ux1`).
- The cost of each mechanism of §1.1 for plain code, apart: known only as sums (GT-9; `ends/logs/cost*`).
- The share of a load's membership walks by package.
- How often one signature is looked up more than once in a session or a check. `drops` counts 12,000 lookups in random programs, not in the session.
- What the four rounds of a *package's* check cost: rounds were counted for programs only.
- Threads: G1's text says untested; stages m391, m494, ord tested some.

**Facts with one source or a weak method**
- The mechanisms' sizes rest on names; "commits" on lines that stand.
- Findings were given to mechanisms from their first sentences.
- §5.2's pages were read once, by a tool, not in full (58948 and 62658 are longer than what was read).

**Questions open in the record that bear on the architecture**
- Whether a verdict of the present check and of the engine should both exist: the list of what must be fixed first is in findings §4 ("Before the bounds engine is switched on").
- Whether the record of calls can carry the verdict (compiler §3.4; stage fta3's plan).
- What the count of members should read: optimised code (now), inferred frames (`mem`'s trial); findings 943 to 948, 952, 955.
- Whether an answer that depended on the order of questions can be told apart from one that did not, without the index `keep` builds (findings 685, 849, 954).
