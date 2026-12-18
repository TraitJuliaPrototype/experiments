# FT-A3 (a): the mode value and the record of each inferred call, in shadow (W-192, move 3 steps (e) and (a))

Steps (e) and (a) of [move 3's design](../../../writeup/plans/2026-12-18-fta3-record-of-calls.md) (§5, §4 step (a), §2,
§3, §7, §9), after [its Opus review](../../../writeup/reviews/2026-12-18-fta3-design.md) and the main session's decisions
on it. By one Opus agent, no further agent. **Nothing switches:** every present reader keeps deciding; the record is only
written and compared. The registry's E-598.

| Repository | Branch | Base | Worktree |
|---|---|---|---|
| julia | `fta3a` | `next` fbf12a7546 | `wt/fta3a-julia` (seeded from `julia-next` by `wt/fta3a-seed.sh`) |
| TraitWorld | `fta3a` | `unified` 05cd994 | `wt/fta3a-tw` |
| TraitDifferentialEquations | — (no change) | `unified` 21797a5 | `wt/fta3a-tde` (its `Project.toml` names `../fta3a-tw`, not committed) |
| experiments | `fta3a` | `main` 55aaceb2 | `wt/fta3a-exp` (this directory; gate `n108_call_record`) |
| writeup | `fta3a-writeup` | `main` 28240f6 | `wt/fta3a-writeup` |

Julia's commits: 5d93a19eab (step (e)); 4d004a7616, b0c39fb980, 5bda08058a, 56f8af870e, 9eb2783636, e249541750 and
61c6ba31b3 (step (a)); rows 326 and 327 of
[Julia's changes](../../../writeup/design/julia-changes.md). TraitWorld's: 74ce776 (the probe's split of the boundary
pass, E-596, cherry-picked from `fta3`), bf1bbe1, b577e5a, f5dd4f1 (readers 5 and 12 in shadow), a1892da (a comment's
code name, after the runs of §2.6).

## How to run

On a compute node, from the workspace root (`tools-local/onnode.sh`, QoS standby):

```
tools-local/onnode.sh -c 8 -t 3:00:00 -- bash <this>/check.sh <label> corpus lib all     # the corpus, the library, every gate
tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this>/m-builds.sh <label>                 # the four trimmed programs
DEPOT=wt/fta3a-depot-shadow tools-local/onnode.sh -c 4 -m 32G -t 3:00:00 -- bash <this>/shadow.sh <label> cprows session rows tablecore
DEPOT=wt/fta3a-depot-shadow-ode tools-local/onnode.sh -c 4 -m 48G -t 3:00:00 -- bash <this>/shadow.sh <label> odecore
SHADOW=1 tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this>/check.sh <label> 'n9_*' 'n74_*' 'n8[345]_*' 'n95_*' 'n101_*'
tools-local/onnode.sh -c 16 -t 4:00:00 -- bash <this>/suites.sh <label> [tde forks nd mbuilds]
bash <this>/summarize.sh logs/shadow-*-<label>.log                                       # the counts by reader and class
```

Each writes `logs/<what>-<label>.log`; a preempted job is run again with the same label. `JT`, `LIB`, `DEPOT` name other
trees (`JT=julia-next` for a control on `next`).

## 1. Step (e): the mode value

- **What it is** (`Compiler/src/types.jl`): `CompileMode`, an immutable value with the design's fields (`policy`,
  `members_final`, `methods_final`, `joins`, `declarations`, `record`; `root`, `hook`, `assumed`, `modular`, `unopt`;
  `program`, `overlay`, `owner`) and three beyond the design's table (below); four kinds: `SESSION`, `RETURN_TYPE`,
  `package_mode(owner; …)`, `program_mode(owner; …)`. A `NativeInterpreter` holds one (`interp.mode`), in place of
  `plainrt`, `closed` and `overlay_table` (its method table is made from the mode's overlay). Each `closed_*` predicate
  is a field's read: `closed_build(interp)` is `methods_final !== :none`, `closed_package` `methods_final === :own`,
  `closed_program` `members_final`, `cache_owner` `owner`, `code_policy` `policy`, `closed_root`, `closed_modular`, the
  hooks the mode's fields.
- **The state is not the mode.** `ClosedCheck` keeps what a check accumulates (`opinsts`, `results`, `counts`, `codes`,
  the kept code as written, `settled`) and its tables, and the mode it was made in (`ClosedCheck.mode`, its `program` set
  at each call from the call's entries). The library's constructor `ClosedCheck(overlay; package, hook, assumed, unopt,
  modular, root)` is kept and makes the state and its mode, so the library needed no change for (e).
- **The twenty tables** of members by use (`CLOSED_USED_TYPES` … `CLOSED_INFERRED`, with `CLOSED_USED_PAIRS`,
  `CLOSED_NOTING`, `CLOSED_NO_MEMBER_MET`) are fields of `ClosedTables`, the state of a check (`ClosedCheck.tables`) or a
  build (`ClosedBuild.tables`). `CLOSED_FORWARDERS` stays a process memo (a property of methods, never reset).
- **A build's state, `ClosedBuild`,** is made by its driver: at its first setting (`trim_program!`,
  `closed_verify_world!`, the script's globals), and made the build in progress at its output's compile
  (`compile_and_emit_native`). Its mode is a program's under Julia's owner, each method by its policy, no record; its
  `program` is what `trim_program!` names (was `TRIM_PROGRAM`), its `verify_world` the build script's (was
  `_verify_trim_world_age`), its `report` `JULIA_CLOSED_BUILD_REPORT` (was `CLOSED_REPORT`). Julia's build script
  (`test/trimming/juliac-buildscript.jl`) calls `closed_verify_world!` and writes the build state's script globals.
- **Where no interpreter is at hand** (the joins' bound in `issimpleenoughtype`, `specialize_method`, the code cache's
  `get`/`setindex!`, the functions that note members by use), the check or build in progress is read: `CLOSED_ACTIVE`,
  set by `closed_check` for its duration (saved and restored) and by the build's driver from its output's compile. A new
  interpreter takes its default mode from it (`default_mode`): a session's, or, while a build compiles its output, the
  build's (every interpreter of that process then follows the closed rules, as `CLOSED_OUTPUT` made them); `return_type`'s
  then the build's with owner `:plain_rt` and every method plainly.

**Choices (mine):**
- **E1. A register of the check or build in progress** for the readers that have no interpreter. Replacing `CLOSED_JOINS`
  at the joins' bound needs the mode in Julia's lattice (`issimpleenoughtype` is reached from `tmerge` with a lattice, no
  interpreter), and at `specialize_method` (33 call sites in the compiler, some in the library) the interpreter; both are
  hot paths. The register is set and restored with the check, so a check nested in another would keep its own tables
  (before, the globals were shared). No reference states the mode value; the design's §5 does.
- **E2. Three fields beyond the design's table:** `notes` (a `--trim` process before its output's compile notes the
  instances its output compile infers again: was `JLOptions().trim` read at every call of `closed_process`, now once, where
  the interpreter is made), `report` and `verify_world` (the build's). An interpreter of another kind than Julia's native
  one has no mode and reads the process's option (`closed_process()`).
- **E3. `CLOSED_NO_MEMBER` is the rounds' state, in `ClosedTables`,** not the mode's field: it changes between the rounds
  of one check or build (set when no round adds a member), and its readers (`closed_member_type`, `operation_split_type`)
  have no interpreter. The design (§5, after B11) lists it as a switch.
- **E4. `return_type`'s answers read declarations in frames of a fully typed mode**, as before (the design's table says
  none): behaviour unchanged. `RETURN_TYPE.declarations` is `:fully_typed`, but no code reads the field (nor
  `members_final`): `reads_declarations` and `closed_program` decide as before (the review's S2: wire them or remove the
  fields before step (c)).
- **E5. The build's mode has the method's policy** (as before: a build infers each method by its policy, and crosses
  policies, §2.4), where the design's table gives a program `plain`; a program's check stays plain.
- **E6. Saturation is per check** (the one change of behaviour): the saturated sets (`CLOSED_SATURATED`) were a process
  global that only a build emptied, so a set saturated in one check stayed saturated, its call dynamic, in every later
  check of the session; now each check starts with its own tables, unless it is kept. No gate exercises saturation (it
  needs 1,024 members or growth past 16 rounds), and no document relied on the old behaviour (compiler §7.6 and C-182
  speak of a build's rounds). The other tables were emptied at each check's start or end, or are only a build's.

**The checks** (julia `fta3a` 5d93a19eab, built from a tree that already held (a)'s first edits, which the build's
first stage had read before they were made: the image holds no record; TraitWorld bf1bbe1; one run each):

| What | Result | Log |
|---|---|---|
| the must-refuse corpus | 98 of 103; X14, Y6, Z9, N13, N14 the expected failures | `logs/check-e1.log` |
| the gates | 142 of 143 and the 9 stage gates; `n75_load_compiles` fails, and fails alike on `next` fbf12a7546 with a fresh depot in front of the workspace's and with the workspace's own (8 compiles at the load, Base's own: `iterate(::Dict{String,Any})`, `_atexit` recompiled; the gate's bound is 4; open issue 289) | `logs/check-e1.log`, `logs/gate-n75-e1.log`, `logs/gate-n75-ctl-next.log`, `logs/gate-n75-next-wsdepot.log` |
| the four trimmed programs | 0 errors, each output equal to a session's, both PNGs equal; sizes within 2.3 KB of `next`'s on the same library (the same order as two runs of one build, FT-S3's five runs: 2.2 KB) | `logs/m-builds-e1.log`, `logs/m-builds-ctl-next.log` |

## 2. Step (a): the record of each inferred call, written and compared in shadow

### 2.1 What is built (julia `Compiler/src/callrecord.jl`, `recordshadow.jl`)

- **The writer** is inference, at the three points the design names: `abstract_call_known` (a wrapper around its body,
  `abstract_call_known_impl`, where the hooks are asked), `abstract_call_unknown` (the same; B4) and each call's result
  (a continuation on the call's future; the statement's own, where `stmt_info` is set, marks the statement's evaluation
  complete). The calls of each statement are pending in the frame (`InferenceState.callrec`, made where the mode says
  the frame is recorded); the last evaluation of a statement wins.
- **Where the frame's result is final** (`finishinfer!`, after `type_annotate!`, before the optimizer), they become the
  frame's `CallRecord`: one `CallRow` per call the code as written makes, in statement order, the first row of a
  statement its own call and the others flagged nested (a splat's iterations and its call, `!==`'s `===`, a closed
  build's `invokelatest`). The record is stacked on the inference result's `analysis_results`, which its code instance
  takes (`jl_fill_codeinst`, `jl_update_codeinst`); a constant's frame's rides in its inference result, which its
  caller's row holds (`frames`, and `targets` where it is read there).
- **The row** (`pc`, `kind`, `below`, `flags`, `line`, `targets`, `callee`, `argtypes`, `origin`, `frames`): the kinds of
  §2.1 (`CR_FACT` … `CR_NOMETHOD`) by the rules of §2.2 (rule 1 the splat, `splat_settled`; rule 2 the optimizer's
  builtins, `special_builtin`; rule 3 a constant, `row_constant`; rules 4 to 7 a lookup's cases, `lookup_kind`; rule 6
  an ambiguous lookup left to dispatch, reaching nothing); the flags (on a returning path, only raises, from a
  declaration, left to the program's members, owner-only callee, marked to be inlined, read at both, nested, a covering
  lookup, an open value, ambiguous, unknown static parameters); `below` from each target's bits; `targets` the code
  instances the call reaches (`row_targets!`), read at a constant's frame where that frame is settled below and the
  instance is not and the callee can be inlined (marked), at both where neither is settled (§2.3); `callee` and
  `argtypes` for a call not settled, a call that only raises, a call of a callee that is no constant and a call at an
  open value in a package's check (constants kept only where they are names, types, modules, strings, plain bits or
  singletons); `origin`, each argument's reaching definition in the code as written (`record_origin`: an argument, a
  row with what made it, a field with its declaring type, an element of a container, `iterate`'s tuple followed to its
  container, a global, a variable joined from paths of different types, a `new`).
- **"Settled below"** (`settled_below`) is decided once per record, from its rows down its targets: a record's own rows,
  a callee without a record by its code's bits; a record met again while deciding counts as settled.
- **Where it is written** (the mode's `record`): every frame of a check (`:every`); in a session the frames of a method
  in a fully typed mode (`:fully_typed`); none for `return_type`'s answers and a build under `--trim` (§3.4 names a check
  and fully typed session code; nothing in a build reads it until reader 4's switch). Session records go into a
  package's image with its code: the review's small package in a fully typed mode keeps its 7 records through its image
  and loads them intact (E-606, P2). No package of the ports is in a fully typed mode, so their images hold none, and the
  four trimmed programs say nothing about records in images.
- **An on-demand record** (`call_record_on_demand`): the instance inferred again at a policy, with the record on, into
  no cache, and checked against the session's code for it (result type and effects equal, B10), `:same` or `:differs`.
- **The shadow log** (`JULIA_RECORD_SHADOW=<file>`, off by default; the readers never throw into a check or inference):
  reader 4 in `closed_check` after the verifier (`TrimVerifier.shadow_reader4`: the verifier's faults of every class,
  each keyed by the innermost frame of its statement's inlining stack, the statement's index in that frame's code as
  written and the callee, against the rows not settled of every record the entries reach, unpruned; also keyed by file
  and line; the record-only lines classed by whether the build has the frame; per check the writer's counts); reader 1
  in `finish!` (`shadow_reader1`: each recorded code instance's `nortsite`, `nodyncall` against its rows); readers 5
  and 12 in the library (TraitWorld `src/recordshadow.jl`: the boundary pass replayed from every record the package
  check made, each round's and each constant's frame's; the walk's sites against the record's query from the entry,
  down the settled rows whose `below` says a fault lies below, the records on demand where the session has none).

### 2.2 The shadow log over the comparison set (E-598)

julia `fta3a` 61c6ba31b3 (the second tree `wt/fta3a-julia-s`, the same commit), TraitWorld `fta3a` (below), TraitTables
e1ec1f4, TraitDifferentialEquations 21797a5; one thread; compute nodes csp14c01 to csp14c04 (QoS standby, loads 5 to 45
of 128); one run each (counts). Runs `s7` (`logs/run-<case>-s7.log` with the totals, `logs/shadow-<case>-s7.log` with
every line) and `g7` (the gates, `logs/check-g7.log`, `logs/shadow-g7.log`); `summarize.sh` and `reader1class.py` give
the classes below. Earlier runs (`s2` to `s6`, the writer and the shadow as they were fixed, §2.5) are kept.

**Reader 4, the build's verifier in a check, against the record** (every record of the check's reach, unpruned), keyed by
the frame, the statement's index in its code as written and the callee; by file and line in parentheses:

| Case | Checks | Verifier | Record | Both | **Verifier alone (I1)** | Record alone |
|---|---|---|---|---|---|---|
| the corpus, 103 rows: package checks | | 44 (37) | 44 (37) | 44 (37) | **0** | 0 |
| the corpus: programs' checks | | 40 (39) | 40 (39) | 40 (39) | **0** | 0 |
| CP1 to CP4 (constant frames): package, program | | 2, 0 | 2, 0 | 2, 0 | **0** | 0 |
| `RT12`, `RT12b` (a session's run-time sites, a set by use) | 2 | 6 (4) | 9 (5) | 6 (4) | **0** | 3: a set by use (rule 9) |
| `TableCore` | 7 | 3 (3) | 3 (3) | 3 (3) | **0** | 0 |
| `ODECore` | 43 | 1,047 (542) | 5,885 (1,833) | 1,046 (541) | **1**: an asserted result (below) | 4,839: 4,751 past a row the record leaves to dispatch (open issue 286), 88 in frames the build has |
| gates n9, n74, n83 to n85, n95, n101: package checks | 61 | 17 | 22 | 17 | **0** | 5 (2 past a row left to dispatch) |
| the same: programs' checks | 20 | 5 | 44 | 5 | **0** | 39 (36 past a row left to dispatch) |

- **The one line in I1's direction** is of the class *an asserted result*: `getproperty(::Dynamic{ODEProblemTrait{…}},
  ::Symbol)`, `dynamic.jl:45`, `Core._declared_wider` (`ODECore`'s first check): the build's branch at a member by use
  whose result it cannot show within the operation's declared result, which it asserts and names as a warning (compiler
  §7.6). The record calls the split settled (it is: the build resolves it, with an assertion), and has no rule that
  names the assertion. Not K1 (K1 is a call the record calls settled that the verifier finds unresolved; an asserted
  call is resolved), but a class the design's I1 lists and the record does not carry: open issue 287. E-597 did not
  compare asserted results (its probe left them out).
- **`ODECore`'s faults the record names alone** are open issue 286's class, as E-597 found (1,332 by line there; 1,292 by
  line here).
- **Constant frames** (§2.3): 275 calls read at their constant's frame and marked to be inlined in `ODECore`'s checks,
  70 in `TableCore`'s, 34 in the corpus', 7 in the CP rows', 626 in the gates'; 2,061 read at both in `ODECore`'s.
  Rule 12 (a marked call the optimizer does not inline) is not compared per call by the shadow log; the review's probe
  measured it: 62 of 62 marked calls inlined, none leaving an `:invoke` of the callee at its statement (E-606, P7).

**Reader 5, the boundary pass**, the uses the hook recorded against the pass replayed from the rows at an open value:
the corpus 49 of 49; `TableCore` 25 of 25; `ODECore` 2,131 of 2,131; the gates 102 of 102 (none either way, with or
without module prefixes).

**Reader 12, the session walk**, its sites against the record's query of step (b) (from the entry's record, down the
settled rows whose `below` says a fault lies below; the records on demand where the session has none, each checked
against its code, B10: in the corpus 63 the same, 1 refused (its code's result or effects differ), 2 with no code to check
against; in the CP rows and the sessions 6 the same; in the gates 430, 6, 65):

| Case | Walk | Record | Both | Root causes alike | Walk alone | Record alone |
|---|---|---|---|---|---|---|
| the corpus' programs | 12 | 3 | 3 | 1 | 9 | 0 |
| CP1 to CP4 | 61 | 0 | 0 | 0 | 61 | 0 |
| `RT12`, `RT12b` | 7 | 9 | 7 | 4 | 0 | 2 |
| the gates | 84 | 147 | 64 | 58 | 20 | 83 |

- The walk's sites the record does not name lie where the session's code has no fault below the entry's calls: the walk
  reads each callee at its instance by facts, the record follows the code's own bits (`below`), and stops where they say
  nothing lies below. In the CP rows they are the constant frames' (the instances of `pick1`, `ntuple` have the sites; the
  session code inlines the constant's frame, which has none); in the corpus `!==` (the walk reads it at the code before
  inlining, where the optimizer makes it a builtin: rule 2), `Num`'s `Expr` calls (row N6) and row U9's `samekey`
  (rule 6, B5). The record's sites the walk misses are T-202's class (a match that does not cover the call;
  `RT12`'s `hidden(TABLE[1])`, `RT12b`'s `g(x)`) and, in the gates, the walk stopping at its bound.
- Root causes: of the sites both name, 63 of 74 alike; the record's reaching definition names an element of the
  container a loop iterates where the walk says "a value" (F5), a joined variable where it says a result.

**Reader 1, the facts bits**, each recorded code instance's `nortsite` and `nodyncall` against its rows:

| Where | Instances | Alike | Unlike, by class |
|---|---|---|---|
| package checks (corpus, CP, `TableCore`, `ODECore`) | 54,553 | 52,678 | 1,114 a call left to the program's members (the check types it by a declaration and the bit counts it a call left to dispatch; the verifier does not); 303 a call left to dispatch on a path that only raises (inference's effects merge every call, the record's rule is by path); 180 a constant's frame; 44 a recursion cycle (B6); 42 a lookup's cases (B5); 192 other |
| programs' checks (corpus, CP, sessions) | 4,415 | 4,415 | none |
| session code in a fully typed mode | 159 | 152 | five in rows U1 and U9 (B5); two in CP2 (`ntuple(f, 3)`) and CP4 (`setproperty!` at a constant name): Base's constant frame has no record in a session, so the call is read at its instance (C-188) |
| the gates (every mode) | — | — | 146 package (131 left to the program's members), 147 program (54 other, 29 the record names a call the code does not, 18 lookups, 24 constant frames, 16 paths that only raise, 6 cycles), 11 session |

Reader 1 switches at step (c), after B5 and B6 (the design §4): these are its inputs (open issue 288).

**The writer's cost, as a count** (the record's rows, their argument types and targets; a packing model of 16 bytes a
row, 8 an argument type, 4 a target, no images):

| Check | Records | Rows | Rows with types | Argument types | Targets | Model bytes |
|---|---|---|---|---|---|---|
| `TableCore`, first check (21 entries) | 645 | 2,753 | 380 | 1,067 | 1,493 | 58,556 |
| `TableCore`, 7 checks | 1,629 | 7,007 | 679 | 1,924 | 3,633 | 142,036 |
| `ODECore`, first check | 3,981 | 23,177 | 5,260 | 16,031 | 12,324 | 548,376 |
| `ODECore`, 43 checks | 36,775 | 195,553 | 53,600 | 161,095 | 100,865 | 4,821,068 |

These count the records reached from the entries, by a packing model; every code instance of a check carries a record.
**The record as built is not the packed one** (targets as objects, A2; a vector per row; every constant frame's record
held by its row): about 124 to 153 bytes a row, 4.7 to 6.8 times the compressed code it summarizes; a check allocates
+3 to 4 %, and a kept check retains +33 % (`TableCore`, +9.2 MiB) and +27 % (`ODECore`, +54.3 MiB) (the review's
probes, E-606, P3 and P9). The design's K3 was measured on E-597's packed record (26 %, 34 %), not on the record as built,
which exceeds its bound about tenfold: open issue 290. No timing was taken here.

### 2.3 Choices (mine)

- **A1. A statement's targets are on its first row;** the nested rows (a splat's iterations and its call, `!==`'s `===`)
  carry their callee, types and kind, no targets: a splat left to dispatch reaches nothing through its iterations, and
  the statement's rules decide what its call reaches.
- **A2. Targets as objects, not a range of the code's edges** (the design's packing): a code instance, else its instance,
  else the match (a lookup whose result became `Any` before inference reached the match: the build compiles it all the
  same; read at the instance the build compiled, where the record is read), and a constant's frame's record where the call
  is read there. Every one but the last names one of the code's edges (I4); the frame is the instance's edge read at its
  constant. A departure from the main session's decision on the design review's B9 (targets as a range): the record as
  built costs 4.7 to 6.8 times the code it summarizes (E-606; open issue 290).
- **A3. An edge made for a result inference did not cache** (`codeinst_as_edge`: no code, no record, no bits) names its
  instance: "settled below" and `below` read the instance's cached code. Before this, 74 of the verifier's `ODECore`
  faults were past such edges (§2.5).
- **A4. The lookup as the hook met it:** whether a generic function's lookup covers the call, and the lookup's own types
  where inference looked the callee up at other types than the call's (`!==` at `(Any, Any)`), are kept with the row:
  the boundary pass's second hook is asked there.
- **A5. Constants kept in the argument types** only where they are a name, a type, a module, a string, a plain bits value
  or a singleton; partial structs widened: a session's record goes into the package's image with its code.
- **A6. No record in a build under `--trim`** (the build's mode `record = :none`): compiler §3.4 names a check and fully
  typed session code; nothing in a build reads it before reader 4's switch, and its image would carry it.
- **A7. Rule 7 as E-597 read it:** a lookup with a match whose static parameters are unknown is left to dispatch, the one
  covering match the inliner can compile included, and a lone such match reaches nothing (C-187).
- **A8. "Settled below" decided once per record, where the caller is written,** a record met again while deciding
  counting as settled; and the design's completion where neither frame is settled (both read) only for a callee that can
  be inlined (a callee that cannot is read at its instance, §2.3's own exception).
- **A9. The shadow's keys:** the verifier's fault keyed by the innermost frame of its statement's inlining stack (a
  method instance) and the statement's index in that frame's code as written (the debug information's own index); a
  splat keyed by the function it calls, on both sides (E-597's "callee named apart"). By file and line as well.
- **A10. Reader 12's comparison is step (b)'s query** (from the entry's record, down `below`), not E-597's (the records of
  the frames the walk inferred): the shadow shows what switching the reader would change.

### 2.4 What the shadow found while the writer was built (runs `s2` to `s6`; each fixed at its rule)

- **The shadow's switch was read once and kept** (`s2`): the system image kept "off"; read where it is asked now.
- **The shadow broke the check it compared** (`s2`, an operator missing in the verifier's bare module): its readers now
  never throw into a check or inference; reader 1 is called in the latest world.
- **Edges made for results not cached** (`s3`, `s5`): `ODECore`'s first check named 91 faults the record did not reach;
  the reach resolved such an edge to nothing, and "settled below" read its empty bits as settled, so no call was read at
  its constant's frame (0 on `ODECore`, 275 after A3).
- **Matches inference did not reach** (`s5`): a lookup at an abstract argument whose result became `Any` keeps no edge for
  its later matches (`_all` at `AbstractArray`, `diagind` at `IndexStyle`); the build compiles them. Kept as matches (A2).
- **A splat's callee** (`s5`, 8 lines keyed apart): the verifier names the splatted function.
- **The lookup's own types** (`s6`, 2 of the boundary pass's 2,131 uses on `ODECore`): A4.

### 2.5 What did not hold, or is open

- **An asserted result is a class the record has no rule for** (one line in I1's direction on `ODECore`; open issue 287).
  Not K1, the main session decided (2026-12-19): an asserted wider result is a build's warning, not a refusal (compiler
  §7.6); the record names asserted and disjoint results before reader 4 switches (step (c)).
- **Reader 1's classes** (open issue 288): in a package's check the bits count the calls the check leaves to the
  program's members, which the verifier takes as resolved; inference's `nodyncall` is merged from every call's effects,
  on paths that only raise too, where the design's rule is by path; constant frames, cycles (B6), ambiguous lookups (B5).
  Step (c) needs a rule for each before reader 1 moves.
- **A constant's frame without a record is never read at the frame** (C-188): in a session, Base's constant frames have no
  record, so a fully typed caller's call into `ntuple(f, 3)` or `setproperty!` at a constant name is read at its
  instance (CP2, CP4: two of fully typed session code's seven unlike instances). The proposal (the review's S4): read such
  a frame by its effect bits. Gate `n108_call_record` carries it as an expected failure.
- **"Settled below" depends on the order of the questions** and is kept in images (the review's S3): before (b) or (c).
- **Reader 12** names more sites than the record's query where the walk reads an instance the code does not run (a
  constant's frame inlined, `!==`), and fewer where the record follows calls the walk misses (T-202): step (b)'s question.
- **Open issue 286 stands:** `ODECore`'s 4,751 faults the record names alone past rows it leaves to dispatch.
- **The register of the check or build in progress** (E1): the joins' bound and `specialize_method` read the mode of the
  check or build in progress, not the interpreter's (the design's §5 wants every predicate a field's read).

### 2.6 The checks of the merge candidate (julia `fta3a` 61c6ba31b3 in `wt/fta3a-julia`, TraitWorld `fta3a` f5dd4f1)

One run each, compute nodes csp14c01 to csp14c04 (QoS standby, loads 40 to 68 of 128); the shadow log off. The work was
paused on 2026-12-18 at 21:39 CET (the user's pause) with the gates of `f2` running, left to finish, and its suites'
last two steps cancelled; they were run again after the restart (`f2b`).

| What | Result | Log |
|---|---|---|
| the must-refuse corpus | 98 of 103; X14, Y6, Z9, N13, N14 the expected failures | `logs/check-f2.log` |
| the library's 26 test files, each in a process of its own | 26 pass | `logs/check-f2.log` |
| the gates | 142 of 143 and the 9 stage gates; `n75_load_compiles` fails as on `next` fbf12a7546, with a fresh depot and with the workspace's own (open issue 289) | `logs/check-f2.log`, `logs/gate-n75-*.log` |
| gate `n108_call_record` | passes | `logs/gate-n108-f2.log` |
| the ODE port's suite | passes | `logs/tde-f2.log` |
| the forks' session check | passes | `logs/forks-f2.log` |
| NetworkDynamics' subset | its six files as on FT-A1's run: the two known failures (`diffusion_test` 108 pass, 1 fail, 1 error; `inhomogeneous_test` 39 pass, 1 error), the others pass | `logs/nd-f2b.log` |
| the four trimmed programs | 0 errors, each output equal to a session's, both PNGs equal | `logs/m-builds-f2b.log` |
| the comparison set with the shadow log on (E-598) | §2.2 | `logs/run-*-s7.log`, `logs/shadow-*-s7.log`, `logs/check-g7.log` |

Julia's static check of GC roots: not run, no file in `src/` changed. The stage stops here, before the merge, for the
Opus review; the main session merges.

### 2.7 After the Opus review of the build (`writeup/reviews/2026-12-19-fta3a.md`: merge after changes)

The review's findings F1 to F6, L1, L2 and L4 corrected in the write-up (this README, open issues 287 to 290, E-598's
row, the evidence row, compiler §2.7's and §3.4's status lines, C-188, the decision row, open issues §3); S1 to S4 and the
record's form entered in the design's order of the steps (§4) as preconditions of (b) and (c), S1 as a follow-up. No code
change; gate `n108_call_record` gains C-188's expected failure (run on 61c6ba31b3: `logs/gate-n108-r1.log`).

**Old probes that read globals step (e) removed** (L4; history, not fixed: they fail on a build with step (e)):
- `experiments/implementation/e566/callers.jl` (`CLOSED_REPORT`);
- `experiments/implementation/w139/dbg_used.jl` (`CLOSED_USED_TYPES`);
- `experiments/implementation/w190/odecb/session_trace.jl`, `g10_probe.jl` (`CLOSED_CANDIDATE_COUNTS`, `CLOSED_NO_MEMBER`);
- `experiments/implementation/w158/*/patch_*.jl` and `w158/probes/rounds.jl`, `flowdebug.jl` (the `CLOSED_*` tables).
