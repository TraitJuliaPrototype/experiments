# W-197 (w197): the library's hooks in a build's process (open issue 312; compiler §10.1, §7.6; E-634 to E-637)

A priority stage for [open issue 312](../../../writeup/open-issues.md#5-implementation-and-measurements), found by the
review of stage m305 (F10, F4; E-633): a closed build checked no member of its program where it loaded the library from
its image.

- **The defect:** a process that writes an output that is not incremental (a trimmed build, a system image) defers every
  module's `__init__` to the output's start. The library's `__init__` installs the hooks the compiler calls. The library
  called its own `__init__` at a trimmed build's load from its source; from its image nothing ran, so the build had no
  hook at all (§1).
- **The fix** (julia `w197`, TraitWorld `w197`): the library declares its module, and Julia runs that module's
  `__init__` wherever a process loads it, from its source or its image, as a session does
  ([compiler §10.1](../../../writeup/reference/compiler.md#101-definition-and-image-hooks), the library's module). A member
  whose check fails refuses the build, named with the call
  ([compiler §7.6](../../../writeup/reference/compiler.md#76-a-closed-build)).
- **Status:** built and checked; stopped before the merge, for the Opus review. Gates n123 and n124 fail on `next` and
  pass on the fix (§5).

## How to run

From the workspace root, `source env.sh`, on a compute node (`tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- …`):

    bash experiments/implementation/w197/probe.sh <label> <julia tree> <library tree> [way ...]   # E-634, logs/probe-<label>.log
    bash experiments/implementation/w197/build.sh <label> <julia tree> <library tree> [prog ...]  # E-635, logs/build-<label>.log
    bash experiments/implementation/w197/sessionprobes.sh <label> <julia tree> <library tree>      # E-635, open issue 314
    bash experiments/implementation/w197/basechecks.sh <label> <julia tree> <library tree>         # E-635, open issue 314
    bash experiments/implementation/w197/gates.sh <label> <julia tree> <library tree>              # n123, n124 from this tree
    bash experiments/implementation/w197/mbuilds.sh <label>                                         # E-636 (JT, ENVDIR, DEPOTM)
    bash experiments/implementation/w197/sagc.sh <label>                                            # E-637, the GC-root check
    bash experiments/implementation/w197/audit_init.sh <library tree>                               # open issue 315

- `prog/hookstate.jl` prints, at its top level, what the process has of the library's state (`hookstate: …` lines);
  `prog/faultmember.jl` is E-633's program, with the methods `gtwice` makes printed.
- `env_demo/` is `../w156/env_demo` with the library at `wt/w197-tw`; the ODE port's suite ran from `wt/w197-tde`
  (21797a5, its `Project.toml` and its libraries' naming `wt/w197-tw`; not committed).
- The builds named: `next` as built when each run started (the log's header: `built …`); julia `w197` 9bf5e22fcd (the
  library's module), 7c4bbfeae1 (the failed member named; its verifier stopped at a string `*`), d5d6167518 (the head);
  TraitWorld `w197` 175795a. `next` was b56b254372 for `probe-next.log` and `build-next.log`, and fe608c8e02 for
  `gates-next.log` and `sessionprobes-next.log` (the main session merged m305 meanwhile).

## 1. What a build relied on `__init__` for (E-634)

The library's `__init__` (`src/TraitWorld.jl`, read by `audit_init.sh`: 18 statements) installs nine hooks and settings
of the runtime (the member hook, the fully typed hook, the definition, expansion, module-end, image and deletion hooks,
the check-ended hook, the check endings), resets the library's cursor into the memberships images activated, registers
three error hints and five load callbacks (its check at a package's load, strict mode's and the pirates' reports, the
residuals, the ambiguities), and reads strict mode's and the pirates' settings.

`prog/hookstate.jl` in each way a process loads the library (`logs/probe-next.log`, `logs/probe-next-sys.log`,
`logs/probe-fix.log`; grep `hookstate: __init__ ran`, `hookstate: hooks`, `hookstate: records`, `hookstate: answers`):

| Way | `next`: `__init__` ran | hooks | records (cursor of activated) | the member's answer | the fix |
|---|---|---|---|---|---|
| a session | true | (no getter) | 64 of 64 | `Sq{Int64} passed` | the same; every hook installed |
| a trimmed build, the library from its image | **false** | none (no callback, no hint) | **0 of 64** | **none** | true; every hook; 64 of 64; passed |
| a trimmed build, from its source (`--compiled-modules=no`) | true (the library's own call) | | 0 of 0 | passed | the same, by the runtime's rule |
| a system image's process, from its image | **false** | none | **0 of 64** | **none** | true; every hook; 64 of 64; passed |
| `make_executable`'s build (from its image) | **false** | none | **0 of 64** | **none** | true; every hook; 64 of 64; passed |

- In the build's process with no `__init__`, nothing of the library is in place: no member hook (so no member is checked,
  `jl_member_note_use` returns at its first test), no definition or expansion hook (the program's definitions are made
  as plain methods), no module-end hook, no image hook (images loaded after the library activate their memberships with
  no judgement of their methods), no fully typed hook, no load callback (the library's check at a later package's load,
  `_check_at_load!`), and the library's records of the memberships images activated are not made (BaseTraits' 64
  among them: the cursor stays at the image's 0).
- Every build of the four demonstrators ran so: `../w166/build_c.sh` writes the images first (`IMAGES=1`, its default),
  and `../m305/logs/build/w166c-m-fix-*.build.log` say `from source: none`. Writing the images first was open issue
  243's procedure, so that no package's top-level code runs in a build with no `__init__`: it is what made the library
  load from its image, where its own call does not run.
- `make_executable` and `make_library` start the same process (`TraitWorld/src/build.jl`, `_run_build`); JuliaC.jl's
  driver writes the same kind of output. The library's own call (`Base.JLOptions().trim != 0 && … && __init__()` in its
  module's body) covered only a trimmed build that loaded it from its source, and no system image.

## 2. Why the result checks did not catch it (E-635)

`faultmember.jl`'s `gtwice(x::Grow) = 2 * gsz(x)` makes one method in the session and in the build alike
(`logs/build-next.log`: `methods of gtwice: 1`): the build compiles it at the member's own type, `FW{Int64}`. There
`gsz(x)` is a call at a concrete type, resolved to `gsz(w::FW)`: no split over `Grow`'s members, so no branch
`Core._declared_wider` or `Core._declared_disjoint` exists to assert or refuse (compiler §7.6 puts them at a split's
branches, where a value is known only by its trait). At a concrete member the declared result is the member's check's
to hold, and the check never ran: there was no member hook. So there is no second gap. With the hook (the fix) the check
fails, its use is left to dispatch, and the build refuses the call (§3): nothing outside `Int` is compiled.

## 3. The fix

- **julia `w197` 9bf5e22fcd** (`src/module.c`, `src/toplevel.c`, `src/julia_internal.h`, `src/gf.c`):
  `jl_set_library_module(m)` sets a bit of the module's `trait_options` (`JL_MODULE_LIBRARY`), which the image's raw
  copy of the module keeps and a submodule does not take. `jl_init_restored_module` (an image's module) and
  `jl_end_new_module` (a module from its source) run that module's `__init__` where the process writes an output that is
  not incremental, and still defer it to the output's start. `jl_library_hooks()` lists the hooks installed, for a check.
- **TraitWorld `w197` 175795a:** the module's body declares the module (`ccall(:jl_set_library_module, …)`) in place of
  calling its own `__init__`; `__init__` installs each load callback and error hint once (`_callback_once!`,
  `_hint_once!`), since the output runs it again when it starts. A session's second `__init__` leaves 5 callbacks and
  3 hints (`logs/sessionprobes-fix.log`: `after __init__ again: callbacks 5, hints 3`); on `next` 10 and 6
  (`logs/sessionprobes-next.log`).
- **julia `w197` 7c4bbfeae1, d5d6167518** (`src/gf.c`, `Compiler/src/verifytrim.jl`): `jl_member_failed_checks()` lists
  the failed checks kept, and the verifier appends the member, its set and its check's failure to an "unresolved call"
  whose argument is that member. `logs/build-fix3.log`: `Error #1: unresolved call: the member FW{Int64} of Grow failed
  its check (ImplementError: FW{Int64} cannot be a member of Grow - gsz's method at FW{Int64} infers its result as
  Float64, outside the declared Int = Int64)`. 7c4bbfeae1's verifier stopped at a string `*` its module does not have
  (`logs/build-fix2-faultmember.build.log`: `UndefVarError(var=:*`); d5d6167518 calls `Base.string`.
- **The reference:** compiler §10.1 (the library's module), §7.6 (the build's process has the library's hooks; a member
  whose check fails refuses the build), traits §16 (the build's process loads the program as a session does).

`faultmember.jl` and `hookstate.jl` as trimmed builds, the library from its image (`build.sh`; grep `build exit`,
`member checks:`):

| Build | `faultmember` | `hookstate` |
|---|---|---|
| `next` b56b254372 (`logs/build-next.log`) | exit 0, 0 verifier errors, no member check; the binary prints `3.0` | exit 0; binary `18.0`; no member check |
| julia `w197` 9bf5e22fcd (`logs/build-fix.log`) | exit 1, 4 verifier errors (`unresolved call … gtwice((…)::FW{Int64})`, the `print` of its result); 53 checks, 12 failed | exit 0, binary `18.0`; 52 checks, 11 failed |
| julia `w197` d5d6167518 (`logs/build-fix3.log`) | exit 1, 4 errors, the member named with its failure; 53 checks, 12 failed | exit 0, binary `18.0`; 53 checks (52 by the queue, 1 at dispatch), 42 passed, 11 failed |

The 11 checks that fail in every build are Base's `Rational{S}` at `Equatable` ([open issue 314](../../../writeup/open-issues.md#5-implementation-and-measurements),
§4); no output of the two programs needs them. (`hookstate`'s `DIFFERENT` is its session's `hookstate:` lines on
stderr beside `18.0`.)

## 4. The pattern: where a guarantee rests on the library's `__init__` having run

`audit_init.sh` lists what `__init__` installs and every site of the library that asks `jl_generating_output()`
(`logs/audit-init-w197.txt`, `logs/audit-init-unified.txt`).

| Where the library loads | What it relies on | Before | Now |
|---|---|---|---|
| a session, the library from its image or source (`--compiled-modules` either way) | Julia runs `__init__` at the load | holds | holds |
| a precompile worker (an incremental output): the library a dependency | Julia runs a dependency's `__init__` at its load | holds | holds |
| a precompile worker: the library's own image | none: its own definitions are made without its hooks, by Julia's rule | by design | the same |
| the store's writer (an incremental output, the key's packages as dependencies) | as a precompile worker; a key with no package that needs the library compiles code of Base's sets only, whose members only Base declares | holds | holds |
| a trimmed build, the library from its image | the library's `__init__` | **no hook** (312) | fixed |
| a trimmed build, from its source | the library's own call in its body | held | the runtime's rule |
| a system image's process with the library | the library's `__init__` | **no hook** (the same rule) | fixed |
| the output's start (a binary, a system image) | `__init__` again: run twice | callbacks and hints twice | each once |
| a process that writes an output: the library's branches | `jl_generating_output()` read as an image's build | 20 sites, 0 read the kind of output | [open issue 315](../../../writeup/open-issues.md#5-implementation-and-measurements) |
| a session: Base's own pattern members at `Equatable` | the library's check at their first use | refused (314) | refused (314) |
| a process that starts from a system image holding the library and writes an output | the image's modules' `__init__`, which Julia runs at the start only where no output, or an incremental one, is written | **no hook** | **no hook**: open issue 312 stays open for it (the review's E-638, `../w197-review/logs/sysimg3-fix.log`) |
| the binary's own start | `__init__` at the output's start | hooks whose functions the trimmed binary does not hold | the same (nothing compiles there) |
| an operation's call at an explicit box, or at a value read from a field typed by the trait | a member noted where the box is made, the declared result asserted | the failed member's result taken (`1.5`) | the same: [open issue 316](../../../writeup/open-issues.md#5-implementation-and-measurements) |

- Code a session compiles before it loads the library uses Base's pattern members with no check. Base's patterns are
  closed families of Base's own types (`Rational{S}`, `Complex{S}` of Base's numbers; the kept forms of `Equatable`'s
  members), which no other module joins, so no fault of another module's member reaches it: not an open issue.
- [Open issue 314](../../../writeup/open-issues.md#5-implementation-and-measurements): the library refuses Base's
  `Rational{S}` and `Complex{S}` as members of `Equatable` ("has no contract: it is not a trait"): `f(x::Base.Equatable) =
  x == x; f(1 // 2)` raises `ImplementError` in a session with the library loaded, `true` without it
  (`logs/sessionprobes-next.log`, `logs/sessionprobes-fix.log`: `f(1//2) with the library loaded: raised`); 11 of 52
  checks of Base's numbers fail, plainly and after the build script's replacements (`logs/basechecks-fix.log`:
  `basechecks: 52 checks, 11 failed`). On `next` too. Builds now run these checks.
- [Open issue 315](../../../writeup/open-issues.md#5-implementation-and-measurements): 20 sites of the library tell a
  session from any output, none reads which output (`logs/audit-init-w197.txt`: `sites: 20; reading the kind of output
  (incremental or trim): 0`); a trimmed build's process now takes an image's build's branch at each, where before it did
  so only from the library's source.

## 5. The gates

- **n123_build_checks_members** (`../gates/`; traits §16, §5.10; compiler §7.6, §10.1): `prog/faultmember.jl` as a trimmed
  build, the library's image written first, the build's process loading it from there (else the gate tests nothing).
  Passes where the build is refused naming the member and its check's failure, or builds with the failure named and a
  binary that prints no value outside `Int`.
- **n124_build_has_library_hooks** (compiler §10.1): the hooks of the library's `__init__`, read from its source
  (`ccall(:jl_set_<name>_hook`, `jl_set_check_endings`; a setter the runtime's list cannot show fails the gate), installed
  in a session, a trimmed build's process from the library's image and from its source, and a system image's process; and
  in each every hook and setting the session has, `__init__` run, the records made up to the activated memberships, the
  member's answer, the callbacks and hints as in the session.

| Gate | `next` fe608c8e02 (`logs/gates-next.log`) | julia `w197` d5d6167518 (`logs/gates-fix.log`) |
|---|---|---|
| n123 | FAIL: `the build compiled the faulty member without naming its failure; the binary printed a value outside the declared Int: 3.0` | PASS (86 s) |
| n124 | FAIL: `image … __init__ ran false`, `sysimage … __init__ ran false`, the hooks not readable | PASS (28 s); with c5445ac (`logs/gates-fix2.log`) both pass |

Both are listed in `../gates/` as gates in force (`n*`).

- **For later** (the review, F12): n123's cases could add the store into a field (`../w197-review/prog/split.jl`), the
  forwarder and `Callable` (each refused or raising on the fix, wrong on `next`), and the box as an expected failure
  naming open issue 316.
- **"`__init__` ran"** in `prog/hookstate.jl` and `prog/faultmember.jl` is read from the runtime's list of hooks where
  the runtime has it (the member hook installed), else from the library's load callback. The logs above were written
  with the callback's reading; an image written by a process with the library installed carries the callback, so a
  process started from it reads `true` with no hook (the review's F7). In every way logged here the `hooks:` line agrees.

## 6. Choices (mine)

- **Where:** the installation is a rule of the runtime at the library's module's load (`jl_init_restored_module`,
  `jl_end_new_module`), by a mark the library sets in its definition and its image keeps. Not in a build driver: the
  drivers are several (`juliac-buildscript.jl` and its users, `make_executable`, `make_library`, JuliaC.jl, a system
  image's builder), and the case missed was a load path, not a driver. Not every module's `__init__` early: that changes
  plain packages' builds (their `__init__`s would run in the build's process, their state serialized). For the Fable
  checkpoint.
- **For every output that is not incremental,** not for `--trim` alone: a system image's process had the same gap.
- **`__init__` run twice** (in the process and at the output's start): made to install each callback and hint once.
- **The mark in `trait_options`,** a byte the image copies as it is, not a new field of `jl_module_t`: no layout change;
  `jl_get_module_trait_options` does not show it.
- **A failed member refused by the verifier as any call left to dispatch,** named with its failure; no new kind of fact.
  A program built without asking is refused too, as for any call its output leaves to dispatch.
- **`jl_library_hooks` and `jl_member_failed_checks`** as the runtime's interfaces for a check.

## 7. The demonstrators (E-636)

`mbuilds.sh` (`../w166/build_c.sh`, the library from its image, `env_demo/`), each build's process with
`JULIA_MEMBER_CHECKS_REPORT=1`; julia `w197` d5d6167518 with TraitWorld `w197` c5445ac (`logs/m-builds-fix2.log`; the
build logs' headers name `TraitWorld 929d206`, the workspace's checkout `build_c.sh` reads, not the environment's library):

| Program | Verifier errors | Output, PNG | Member checks (queue; passed, failed) | Bytes (julia `m305` 46468e4086) | Object (s) |
|---|---|---|---|---|---|
| table | 0 | equal | 52; 41, 11 | 4,918,776 (4,877,928) | 80 (46) |
| report | 0 | equal, equal | 52; 41, 11 | 7,556,600 (7,515,176) | 88 (50) |
| plot | 0 | equal, equal | 52; 41, 11 | 7,158,888 (7,128,688) | 82 (48) |
| ode | 0 | equal | 54; 43, 11 | 6,848,864 (6,787,632) | 84 (54) |

- Each binary's output equals its session's and `m305`'s binary's (julia 46468e4086, `../m305/logs/m-builds-fix.log`) (`logs/build/m-fix2-*.bin.out` against
  `../m305/logs/build/m-fix-*.bin.out`: `cmp` equal, four of four). On julia `m305` the builds checked no member (§1).
- **The 11 failed checks in each build are open issue 314's:** the table's build noted the same 52 members as
  `hookstate.jl`'s, Base's 26 numbers at `Equatable` and `Comparable` (`logs/m-builds-fix-trace.log`, MCR=2; the members
  compared with `logs/build-fix3-hookstate.build.log`), and of those only the 11 `Rational{S}` at `Equatable` fail
  (`logs/basechecks-fix.log`). No output needs them. A finding for the review, not repaired at the case.
- **The builds changed beside their outputs:** the binaries 0.4 to 0.9 % larger, the objects about 30 s longer
  (`m305`'s at a load of 12 to 15, these at 11 to 20). Located by the review (E-639, `../w197-review/logs/locate-table.log`,
  `locate-ode.log`; one node, one build after another): the table's build 47.9 s on `next` fe608c8e02, 93.4 s on the fix;
  the ODE program's 57.8 s, 83.7 s. About 26 s are the definition hook's rule 10 over the build script's replacements of
  Base's methods (`juliac-trim-base.jl`), 18 s the 52 member checks in the table's output phase; the bytes are
  `__init__`'s code and the checks' and the definition hook's data. A tension:
  [GT-43](../../../writeup/open-issues.md#gt-43-a-builds-process-with-the-librarys-hooks-costs-the-build-up-to-twice-its-time).
- With TraitWorld 175795a (`logs/m-builds-fix.log`): the same errors, outputs and member checks.

## 8. The checks (E-637)

The oracles (`../../tools/oracles/oracles.sh` of experiments `w195a` a4cbad1e, `LIB=wt/w197-tw`, `TDE=wt/w197-tde`):

| Check | Heads | Result | Log |
|---|---|---|---|
| the must-refuse corpus | julia d5d6167518, TraitWorld c5445ac | 98 of 103; the 5 expected failures (C-184, T-193, T-195, T-200 ×2) | `oracles3/summary.md` |
| the gates in force and the stage gates (n108 to n122 among them) | d5d6167518, c5445ac | 166 of 167; `n75_load_compiles` as open issue 289 | `oracles2/summary.md` |
| the same | d5d6167518, 175795a | 165 of 167: also `n36_library_deep` (`every hook is in the deep class: outside TraitWorld.__init__()`, the once-helpers' closures and keyword); c5445ac writes them as loops | `oracles/gates/n36_library_deep.jl.log` |
| n123, n124 from this tree | d5d6167518, c5445ac | pass | `logs/gates-fix2.log` |
| the library's 26 files | d5d6167518, c5445ac | 25; `declsigs.jl` as open issue 309 | `oracles2/summary.md` |
| the ODE port's suite; the forks' session check; NetworkDynamics' subset | d5d6167518, c5445ac | passes; passes; the two known failures (E-373) | `oracles3/suites.counts` |
| Julia's static check of GC roots, `gf.c`, `module.c`, `toplevel.c` | 7c4bbfeae1's `src` (d5d6167518 changes no C) | 0 findings | `logs/sagc-fix.log`: `checked: 3 files; findings: 0` |

## The runs

| Run | Build | Log |
|---|---|---|
| E-634 the ways of loading | `next` b56b254372; julia `w197` 9bf5e22fcd | `logs/probe-next.log`, `logs/probe-next-sys.log`, `logs/probe-fix.log`, `logs/probe-*-<way>.out` |
| E-635 the builds | `next` b56b254372; `w197` 9bf5e22fcd, 7c4bbfeae1, d5d6167518 | `logs/build-{next,fix,fix2,fix3}.log`, `logs/build-*-<prog>.build.log` |
| E-635 the session probes | `next` fe608c8e02; `w197` 7c4bbfeae1 | `logs/sessionprobes-{next,fix}.log`, `logs/basechecks-fix.log` (9bf5e22fcd) |
| the gates | `next` fe608c8e02; `w197` d5d6167518 | `logs/gates-{next,fix,fix2}.log` |
| E-636 the demonstrators | `w197` d5d6167518 | `logs/m-builds-{fix,fix2,fix-trace}.log`, `logs/build/` |
| E-637 the oracles | `w197` d5d6167518 | `oracles/` (175795a), `oracles2/`, `oracles3/` (c5445ac) |
| E-637 the GC-root check | `w197` 7c4bbfeae1 (`src` of the head) | `logs/sagc-fix.log` |
| the audit | TraitWorld `w197`, `unified` | `logs/audit-init-{w197,unified}.txt` |
