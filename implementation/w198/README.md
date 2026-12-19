# W-198 (w198): the member check at Base's sets whose contract is the declared signatures that name them (open issue 314; traits §10.4, §5.10, §4.5; E-640 to E-642)

A priority stage for [open issue 314](../../../writeup/open-issues.md#5-implementation-and-measurements), found by
W-197 (`../w197/README.md` §4): the library refused Base's own `Rational{S}` and `Complex{S}` as members of
`Base.Equatable` at their first use, with "Base.Equatable has no contract: it is not a trait".

- **The defect:** `f(x::Base.Equatable) = x == x; f(1 // 2)` raised `ImplementError` in a session with the library
  loaded, where plain Julia computes `true`; each of the four trimmed builds, which since W-197 run their member checks,
  failed 11.
- **The fix** (TraitWorld `w198`, the library alone; julia `w197` d5d6167518 used as built, read only): the member
  check reads the contract of Base's sets whose contract is the declared signatures that name them (`Equatable`,
  `BoolLike`) as `@implement Base.Equatable T` reads it, wherever a member is checked: at a family's member's first use,
  and at a member of a trait under such a set ([traits §10.4](../../../writeup/reference/traits.md#104-bases-declared-signatures),
  §5.10, §4.5). No rule of a reference changed; §10.4 states where the check runs.
- **Status:** built and checked; stopped before the merge, for the review. Gates n125 and n126 fail on `next`
  fe608c8e02 and on julia `w197` with TraitWorld `w197`, and pass on the fix (§5).

## How to run

From the workspace root, `source env.sh`, on a compute node (`tools-local/onnode.sh -c 4 -m 8G -t 0:30:00 -- …`):

    bash experiments/implementation/w198/basemembers.sh <label> <julia tree> <library tree>   # E-640: eqprobes, supereq, basemembers.jl; logs/basemembers-<label>.log
    bash experiments/implementation/w198/gates.sh <label> <julia tree> <library tree>         # n125, n126 from this tree (GATES= to choose); logs/gates-<label>.log
    bash experiments/implementation/w198/mbuilds.sh <label>                                    # E-641 (JT, default wt/w197-julia; env_demo/ names wt/w198-tw)
    julia --project=<TraitWorld> experiments/implementation/w198/basemembers.jl               # the tool alone (BASEMEMBERS_QUIET=1: failures and totals)

- `basemembers.jl` is the pattern's tool (§3); gate n125 includes it.
- `prog/eqprobes.jl`: a method at `Equatable` and at `BoolLike` at Base's members, with the library loaded and without.
  `prog/supereq.jl`: the same rule at a package's types (a family at `Equatable`, a trait `<: Base.Equatable`).
  `prog/costprobe.jl`: what one check costs (§4).
- `env_demo/` is `../w197/env_demo` with the library at `wt/w198-tw`. The ODE port's suite ran from `wt/w198-tde`
  (TraitDifferentialEquations 21797a5, its `Project.toml` and its libraries' naming `wt/w198-tw`; not committed).
- The builds named: `next` fe608c8e02 (`julia-next`) with TraitWorld `unified` 929d206 (the workspace's checkout);
  julia `w197` d5d6167518 (`wt/w197-julia`) with TraitWorld `w197` c5445ac (`wt/w197-tw`, read only) and TraitWorld
  `w198` a40b780 (the fix), 082ad33 (the declared functions kept per world), 47e4f2b (the head: a testset in
  `test/basetraits.jl`, no change to `src/`).

## 1. Why the check found no contract

- Base declares `Equatable` and `BoolLike` as open sets whose contract is the declared signatures that name them
  (`base/declared.jl`; traits §10.4): `==(a::A, b::B)::Bool where {A <: Equatable, B <: Equatable}`. Their TypeNames
  carry no contract slot of the library's layout (`svec(:trait_contract, …)`), which Base writes for its numeric
  hierarchy, `Comparable`, `Bounded` and `HasTLength` (`_base_trait!`), so the library's `contract(Base.Equatable)` is
  `nothing`.
- The library had two paths to a member's check:
  - `@implement Base.Equatable T` took its own path (`_implement_declared_set!`, `src/declared.jl`): it inferred each
    declared function that names the set at the member, and skipped a family ("checked at its instances' first use");
  - every other check went through `check_member` (`src/check.jl`), which read the library's contract alone and
    refused a set without one: `"$X has no contract: it is not a trait"`.
- A family's member is checked at its first use by the member hook (`check_first_use` → `_check_pattern_member` →
  `check_member`). Base's `Rational{S} where S<:…` and `Complex{S} where S<:…` are `Equatable`'s members by pattern;
  the hook found the pattern on the member's TypeName and called `check_member(Equatable, Rational{Int})`, which
  refused it. A concrete member (`Int`, `String`) has no pattern, so the hook had nothing to check: it passed.
  `Comparable`'s members passed: `Comparable` has a contract of the library's layout.
- **The same rule had a second hole:** `check_member`'s walk of the supertraits (`_contracts_of`) skipped a supertrait
  with no contract of the library's. A member of `IntegerLike`, `FloatLike` or a trait declared `<: Base.Equatable`
  was not checked against `==`'s declared signature, though it becomes a member of `Equatable` (traits §4.5: "`B`'s
  contract includes `A`'s"). A package's type whose `==` may return `missing` joined `Equatable` through such a trait,
  and fully typed code reads `==` at two members as a `Bool`.
- The rule that decides is traits §10.4 ("the check infers each declared function that names the set at the
  member"), §5.10 (a family's member checked at its first use) and §4.5. The library applied §10.4 at a declaration
  only.

## 2. The case, before and after (E-640)

`prog/eqprobes.jl` (`logs/basemembers-<label>.log`, grep `probe:`):

| Call | Plain Julia (library not loaded) | `next` fe608c8e02, TraitWorld 929d206 | julia `w197`, TraitWorld `w197` c5445ac | the fix (TraitWorld 082ad33) |
|---|---|---|---|---|
| `f(1 // 2)` | `true` | `ImplementError` (… has no contract) | `ImplementError` | `true` |
| `f(big(1) // 2)`, `f(true // false)` | `true` | `ImplementError` | `ImplementError` | `true` |
| `f(1 + 2im)`, `f(Complex(1//2, 3//4))`, `f(Complex(big(1.5), 2.0))` | `true` | `ImplementError` | `ImplementError` | `true` |
| `g(1//2, 2//4)`, `g(1+2im, 1+2im)`, `g(1//2, 0.5)` | `true` | `ImplementError` | `ImplementError` | `true` |
| `f(1)`, `f(1.5)`, `f("a")`, `f(:s)`, `f(nothing)`; `h(true)`, `h(missing)` at `BoolLike` | `true`; `false`, `missing` | the same | the same | the same |

`prog/supereq.jl`, the same rule at a package's types (grep `supereq:`):

| Case | `next`, `w197` | the fix |
|---|---|---|
| `@trait Key <: Base.Equatable`; `@implement Key Exact` (`==` a `Bool`) | accepted | accepted |
| `@implement Key Fuzzy` (`==` may be `missing`) | **accepted**; `Fuzzy <: Base.Equatable` | refused, naming `==` and its declared signature |
| `@implement Base.Equatable FamE{T} where T`, `eqself(FamE(1))` (`==` a `Bool`) | accepted; the first use **raises** (no contract) | `true` |
| `@implement Base.Equatable FamF{T} where T` (`==` may be `missing`) | refused at the declaration | the same |
| `@implement Key KFam{T} where T`, `keyself(KFam(1))` (`==` may be `missing`) | accepted; `true` (**the fault not seen**) | the first use refused, naming `==` |

No member that failed its check for a real fault passes on the fix: `FamF` is refused on both, and `Fuzzy` and `KFam`,
accepted before, are refused now.

## 3. The pattern: every declared membership of Base's sets (`basemembers.jl`, E-640)

The tool reads every open set whose TypeName belongs to Core, Base or the library's BaseTraits (which declares Base's
types members of its collection traits), and every entry in force of each, from the runtime (`jl_set_entries_at`): none
is pinned. The kept forms (`Dynamic{Z}`, `Compiled{Z}`) are left out (the box, checked where a value is boxed), and
`Core.Callable` (no contract at a member, traits §9). Each entry's member is expanded to concrete types: a family at
every type its variable's bound lists where the bound is a union (`Rational{S}`: 12; `Complex{S}`: 28), else at the
sample types that are its instances; an abstract type at the sample types below it; a set as a member (`IntegerLike`
at `Equatable`) through its own members. At each (member, set) pair:

- **hook:** the member hook, what a session and a closed build's queue run at the member's first use;
- **check:** `check_member` with the entry's instance at the member, what `@implement X T` runs (not for a pair
  through a set: its members' own checks hold their supertraits, §4.5).

`logs/basemembers-<label>.log` (grep `basemembers:`, `basemembers at`, `entries no pair reaches`):

| | `next` fe608c8e02, TraitWorld 929d206 | julia `w197`, TraitWorld `w197` c5445ac | the fix (082ad33) |
|---|---|---|---|
| pairs (direct; through a set) over sets | 637 (436; 201) over 19 | the same | the same |
| entries no pair reaches | 0 | 0 | 0 |
| the hook fails | **40**: the 12 `Rational{S}` and 28 `Complex{S}` at `Equatable` | 40, the same | **0** |
| the check fails | **63**: the 61 direct members of `Equatable`, the 2 of `BoolLike` ("has no contract") | 63, the same | **0** |
| every other set (`Additive`, `Arithmetic`, `Bounded`, `Comparable`, `ConvertsTo` (165 pairs), `FloatLike`, `HasTLength`, `IntegerLike`; BaseTraits' `BoundedText`, `Indexable`, `Iterable`, `Keyed`, `LinearOp`, `MutableIndexable`, `Reiterable`, `Resizable`, `Solvable`) | 0 failed | 0 failed | 0 failed |

- **Every failure is the one rule's:** the check read no contract at a set whose contract is the declared signatures
  that name it. No failure of another rule: no open issue for the pattern beside 314.
- **The check of Base's concrete members** (`Int` at `Equatable`, `Int8` at `ConvertsTo{Float64}`, …) is what the
  library would run at `@implement`; Base declares them without it. All 436 direct pairs pass it on the fix: Base's
  declarations hold the contracts as the library checks them.
- **Not reached by the tool:** a family's instances outside the sample types (a `Vector` of a package's type); the
  memberships packages declare. The tool asks the runtime for every entry, so a membership Base adds later is read;
  a family whose sample types hold no instance is listed (`entries no pair reaches`), which gate n125 refuses.

## 4. The fix

- **TraitWorld `w198` a40b780** (`src/check.jl`, `src/declared.jl`):
  - `_declared_set_problems(X, member)`: the check of `_implement_declared_set!`, now shared: at each declared
    signature that names `X`, the call at the member in each such position infers within the declared result.
    `_implement_declared_set!` calls it.
  - `check_member`: at a set with no contract of the library's that is one of Base's declared sets
    (`_is_declared_set`), the problems are `_declared_set_problems`'s (behind a run-time site: Base's functions inferred
    at the member are code outside the library's class). So the member hook checks `Rational{Int}` at `Equatable` at
    its first use, as `@implement` checks a type.
  - `check_member`'s supertraits: `_declared_supersets(inst)` lists the declared sets among the supertraits of the
    trait's instance (`Equatable` under `IntegerLike`, `FloatLike`, a trait `<: Base.Equatable`); each is checked at
    the member.
- **TraitWorld `w198` 082ad33** (`src/declared.jl`, `src/TraitWorld.jl`): the declared functions are found once per
  world. `_declared_functions()` walked every method of the table at each call: 21.8 ms in a session with the library
  (28,336 methods; `logs/costprobe-fix.log`: `_declared_functions() ms: 21.82`), and the check of one member at
  `Equatable` was that walk (`_declared_set_problems(Equatable, Rational{Int}) ms: 22.2`). A declaration is made by
  `@declare` (the session's list grows) or comes with an image's methods (a new world), so the list a walk found holds
  while the world and the session's list are unchanged. After it, 0.06 ms per check (`logs/costprobe-fix2.log`). The
  list is reset at `__init__`, so a process never reads a list its image kept from its build.
- **The reference:** traits §10.4 now says where the check runs (at a declaration, at a family's member's first use,
  at a member of a trait under the set) and lists gates n125 and n126 in its status. §5.10 and §4.5 already held the
  rule; no rule changed.

## 5. The gates

- **n125_base_members_checked** (`../gates/`; traits §10.4, §5.10, §4.5; facts §2.1): in a session with the library,
  `f(x::Base.Equatable) = x == x` and `g(x, y)` at Base's `Rational`, `Complex` (of integers, rationals and big
  floats) and plain members return plain Julia's result (the same `==` called directly); `basemembers.jl` over every
  declared membership: at least 100 pairs, at least two family members of `Equatable`, every entry reached by a pair,
  0 hook failures, 0 check failures; `@trait Key <: Base.Equatable`: `@implement Key Fuzzy` (`==` may be `missing`)
  refused naming `==`, and a family member of `Key` with such an `==` refused at its first use.
- **n126_build_base_members** (traits §10.4, §5.10; compiler §7.6, §10.4): `../w197/prog/hookstate.jl` as a trimmed
  build, the library's image written first, with the member checks' trace: the build's process loads the library from
  its image, the trace shows `Rational{…}` members noted at `Base.Equatable`, and the build's report shows 0 failed
  checks.

| Gate | `next` fe608c8e02, TraitWorld 929d206 | julia `w197`, TraitWorld `w197` c5445ac | the fix |
|---|---|---|---|
| n125 | FAIL (`logs/gates-next2.log`: `f(1//2) is ImplementError, plain Julia's true`; `@implement Key Fuzzy: accepted`) | FAIL (`logs/gates-w197b.log`, the same) | PASS, 18 s (`logs/gates-fix2.log`) |
| n126 | FAIL (`logs/gates-next.log`: `Rational members noted at Equatable: 0`, no member checks: no hook in the build's process, open issue 312) | FAIL (`logs/gates-w197.log`: `passed 42, failed 11`) | PASS, 81 s (`logs/gates-fix.log`: `passed 53, failed 0`) |

`logs/gates-fix.log` holds n125's run before `basemembers.jl` reached `LinearAlgebra.QR` (its sample types lacked one:
`entries no pair reaches: QR at Solvable{T}`, the gate's own guard); `logs/gates-fix2.log` is n125 with the tool as
committed.

## 6. Choices (mine)

- **The check at a supertrait** that is one of Base's declared sets: §4.5 applied as written, so a package's member of
  `IntegerLike`, `FloatLike` or a trait `<: Base.Equatable` is now checked against `==`'s declared signature at its
  declaration and at its first use. None of the ports declares such a member (grep of the library's tests and the
  demonstrators); the library's tests and the suites run as before (§8).
- **Not open issue 314's proposal** ("the check passes there", or a contract of the library's for `Equatable`): the
  first would accept a family member whose `==` is not a `Bool` (`KFam` above); the second would give `Equatable` two
  contracts. The member check reads the one contract the set has.
- **The declared functions kept per world** (082ad33): keyed by the world counter and the length of the session's
  list of `@declare`d functions, reset at `__init__`. A separate commit, so that it can be judged apart.
- **The tool's scope:** the sets of Core, Base and BaseTraits; the samples for an abstract member or an unbounded family
  are a fixed list of Base's, LinearAlgebra's and Dates' types (`_bm_universe`); a set as a member is expanded through
  its own members.

## 7. The demonstrators (E-641)

`mbuilds.sh` (`../w166/build_c.sh`, the library from its image, `env_demo/`), each build's process with
`JULIA_MEMBER_CHECKS_REPORT=1`; julia `w197` d5d6167518 with TraitWorld `w198` 082ad33 (`logs/m-builds-fix.log`; grep
`errors`, `member checks:`), against E-636 (TraitWorld `w197` c5445ac, `../w197/logs/m-builds-fix2.log`):

| Program | Verifier errors | Output, PNG | Member checks (queue; passed, failed) | E-636's (`w197`) | Bytes (E-636's) | Object (s) |
|---|---|---|---|---|---|---|
| table | 0 | equal | 52; 52, **0** | 52; 41, 11 | 4,927,208 (4,918,776) | 78 |
| report | 0 | equal, equal | 52; 52, **0** | 52; 41, 11 | 7,554,312 (7,556,600) | 82 |
| plot | 0 | equal, equal | 52; 52, **0** | 52; 41, 11 | 7,165,936 (7,158,888) | 82 |
| ode | 0 | equal | 54; 54, **0** | 54; 43, 11 | 6,842,536 (6,848,864) | 81 |

- **0 failed member checks in each build;** the same members checked as in E-636 (the 11 `Rational{S}` at `Equatable`
  now pass).
- Each binary's output equals its session's and E-636's binary's (`logs/build/m-fix-*.bin.out` against
  `../w197/logs/build/m-fix2-*.bin.out`: `cmp` equal, four of four); the PNGs equal their sessions'.
- The binaries differ from E-636's by 0.03 to 0.1 % (table +8,432, plot +7,048, report −2,288, ode −6,328 bytes): a
  member that passes has its uses compiled where a failed one left them to dispatch. Not located further.

## 8. The checks (E-642)

The oracles (`../../tools/oracles/oracles.sh` of experiments `w195a` a4cbad1e, `LIB=wt/w198-tw` 082ad33,
`TDE=wt/w198-tde`; `oracles/summary.md`), and the stage's gates from this tree (`gates.sh`):

| Check | Heads | Result | Log |
|---|---|---|---|
| the must-refuse corpus | julia d5d6167518, TraitWorld 082ad33 | 98 of 103; the 5 expected failures (C-184, T-193, T-195, T-200 ×2) | `oracles/summary.md`: `rows: 98 of 103 pass` |
| the gates in force and the stage gates (n108 to n122 among them) | the same | 166 of 167; `n75_load_compiles` as open issue 289 | `oracles/summary.md`: `KNOWN(289)` |
| n123, n124, n125, n126 from this tree | julia d5d6167518, TraitWorld 47e4f2b | pass. n123's faulty member is now the build's one failed check (`passed 52, failed 1`; E-635's run on TraitWorld 175795a, `../w197/logs/build-fix3.log`: `passed 41, failed 12`) | `logs/gates-fix3.log` (n124 to n126), `logs/gates-fix4.log` (n123) |
| the library's 26 files | TraitWorld 082ad33 | 25; `declsigs.jl` as open issue 309 (its summary as on c5445ac: `rule 10 at the check signature`, 6 pass, 1 fail) | `oracles/summary.md`: `KNOWN(309)`; `oracles/lib/declsigs.jl.log` |
| the library's `basetraits.jl` with the stage's testset | TraitWorld 47e4f2b; the same file with TraitWorld c5445ac | 95 of 95; with c5445ac 90 pass, 3 fail, 2 errors (the new testset) | `logs/libtest-fix.log`, `logs/libtest-w197.log` |
| the ODE port's suite; the forks' session check; NetworkDynamics' subset | TraitWorld 082ad33 | passes; passes; the two known failures (E-373) | `oracles/suites.counts` |
| Julia's static check of GC roots | — | not run: no C changed (julia unchanged) | — |

- `logs/gates-fix3.log`'s n123 failed in the harness, not the gate: `../w194/guard.jl` read `/proc/<pid>/stat` of a
  process that ended between the listing and the read, an empty string, and `findlast(')', st)` was `nothing`
  (`MethodError: no method matching +(::Nothing, ::Int64)` in `group_rss_mb`). The guard now skips such a process (and
  a `status` file gone the same way); the rerun passes (`logs/gates-fix4.log`). The guard serves gates n119 to n126.

## The runs

| Run | Build | Log |
|---|---|---|
| E-640 the session probes and the tool | `next` fe608c8e02 + TraitWorld 929d206; `w197` d5d6167518 + `w197` c5445ac; `w197` d5d6167518 + `w198` 082ad33 | `logs/basemembers-{next,w197,fix}.log` |
| E-640 earlier runs of the tool | the same, before the dedup by instance (`ConvertsTo` 15 pairs) and before QR's sample | `logs/enum0.log` (the sets and entries), `logs/basemembers-fix2.log` (082ad33, 636 pairs) |
| E-640 the cost of one check | `w198` a40b780; 082ad33 | `logs/costprobe-fix.log`, `logs/costprobe-fix2.log` |
| the gates | as above | `logs/gates-{next,w197,fix}.log` (n125, n126), `logs/gates-{next2,w197b,fix2}.log` (n125), `logs/gates-fix3.log`, `logs/gates-fix4.log` (n123 to n126 on the head) |
| E-642 the library's new testset | `w198` 47e4f2b; `w197` c5445ac | `logs/libtest-{fix,w197}.log` |
| E-641 the demonstrators | `w197` d5d6167518 + `w198` 082ad33 | `logs/m-builds-fix.log`, `logs/build/` |
| E-642 the oracles | `w197` d5d6167518 + `w198` 082ad33, experiments `w195a` a4cbad1e's oracles | `oracles/` |
