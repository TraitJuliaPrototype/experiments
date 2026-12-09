# FT-6: Base (W-192; the design's rules 21 to 23)

Stage FT-6 of [the implementation plan for fully typed packages](../../../writeup/plans/2026-12-09-fully-typed-packages-implementation.md)
(its §5 and §8.1 item 6) for [the design](../../../writeup/plans/2026-12-09-fully-typed-packages.md) (rules 21 to 23).
The trees: julia `wt/ft3-julia` on branch `ft6` (from `next` 93c66a534b), the library `wt/ft3-tw` on branch `ft6`
(from TraitWorld `unified` 46aef12).

## The flag rows, written before each change to Base was built

`CLAUDE.md`: a change that touches Base is flagged before it is built; its row names the guarantees for plain code it
touches ([facts §2](../../../writeup/reference/facts.md#2-the-guarantees), [§13](../../../writeup/reference/facts.md#13-the-settings)),
and a proxy measured first says what it does not model. Written 2026-12-09, before the build of the changes.

| | Change | Guarantees for plain code it touches | The proxy, and what it does not model |
|---|---|---|---|
| B1 | **Base's default `show` in a build** (`test/trimming/juliac-trim-base.jl`): the build's `show(io::IO, x)` and `show_default` compiled per type, each field read with its declared type. | None in a session: the session's methods and code are not touched. In a build, G1 (the answer is Julia's or an error): the binary prints what the session prints, field by field. | The probe `prog/show_default.jl`: the binary's output against the session's. Not modelled: a field of an abstract declared type (its `show` is then a call at that type, resolved only by members), a cycle through `show_circular`, a type with `:compact` or `:typeinfo` printing. |
| B2 | **`@sync`'s typed task list** (`base/task.jl`, open issue 271 (a)): `@sync` binds a `SyncTasks` with a `Vector{Task}`, and keeps any other waitable as a function that waits on it, a member of `Core.Callable`; `put!` registers either. | G1: `@sync`'s value and its error (a `CompositeException` of each failed task's `TaskFailedException`, a waitable's own error) are as before. A registration after the block's end raises `InvalidStateException`, as a closed `Channel`'s `put!` does; the race's `ScheduledAfterSyncException` no longer arises (the end is atomic). Code that reads the sync variable as a `Channel` breaks: none in Base or the standard libraries. Plain code's inferred results: the expansion of `@sync` changes; a function's result does not. | (a) plain results (`../ft3/plain_results.jl`) against the head's build; Base's `threads_exec.jl` race test; the probe `prog/sync.jl`. Not modelled: packages that bind `sync_varname` themselves (`Experimental.@sync` keeps its `Channel`). |
| B3 | **The `atexit` hooks as `Core.Callable`s** (`base/initdefs.jl`): `atexit_hooks::Vector{Core.Callable}`; each hook run by `_run_atexit_hook` at its own type; the error report a function of its own (`_atexit_report`), which the build replaces by `showerror_nostdio`. | G1: the hooks run in the same order with the same arguments, and a hook's error prints as before in a session. A `Type` pushed into the internal `Base.atexit_hooks` directly fails its conversion (none in Base or the standard libraries; `atexit` takes a `Function`). One small instance per hook type at exit. | (a) plain results; the probe `prog/atexit.jl` in a session and as a binary. Not modelled: a hook that calls `exit(n)`. |
| B4 | **The program's end** (`test/trimming/juliac-buildscript.jl`, C-171): a trimmed program's `_main` ends by `exit(code)`, Julia's exit path (`jl_atexit_hook`: the hooks, then the finalizers); where `main` throws, the hooks run and the streams flush before the error leaves. | None in a session. In a build: the program runs its hooks and finalizers at its end, as a session does (G1). | Gate n78 at a file, a pipe and a terminal; the probe `prog/atexit.jl`. Not modelled: a finalizer whose function the build did not compile. |
| B5 | **Base's declared signatures** (`base/declared.jl`) and two sets of Base's own, `Base.Equatable` (members `Number`, `AbstractChar`, `AbstractString`, `Symbol`, `Nothing`) and `Base.BoolLike` (`Bool`, `Missing`), `public`, not exported. | None of plain code's results: only fully typed code reads a declaration (compiler §7.1), and no method is defined at the sets. A word per declared function's TypeName in the system image. Plain code may ask `Int <: Base.Equatable`, which is `true`. With the library loaded, a plain module's method of a declared function is inferred where it is defined, while its package is precompiled or at the prompt (rule 10's report, rule 3): a cost at precompile, and a warning for a disjoint result. | (a) plain results with and without the library, against the head's build; (b) what the library's late load ends (`w134/plain.jl late`); the declarations' counts (`../ft-audit/declcount.jl` with `FT_DECLARED=1`). Not modelled: the precompile time of a package with many methods of declared functions (measured on one port). |
| B6 | **`length` by `HasTLength{L}`** (TraitWorld's BaseTraits; no change to Base) | — (the library only) | the library's tests; the demonstrators' builds. |

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; julia `wt/ft3-julia`, the library
`wt/ft3-tw`, the depot `wt/ft3-depot` stacked on the workspace's.

| Script | What |
|---|---|
| `probes.sh <label> [programs…]` | `trimprobe.jl`: the programs of `prog/` as trimmed builds under `--trim=safe`, the verifier's errors, the binary's output against a session's: `logs/probe-<label>.log`, each build's log `logs/probe-<label>-<program>.build.log`. `DRIVER=` builds with another driver (the head's, copied to `wt/ft3-scratch/ft6-head-trimming`, for the baseline `base0`) |
| `controls.sh <label>` | (a) plain code's inferred results (`../ft3/plain_results.jl`), with and without the library, against `base0`, the head's build; (b) what the library's late load ends (`../w134/plain.jl late`): `logs/controls-<label>.log` |
| `gates_tests.sh <label> [pattern]` | every gate in force and every stage gate (`run_all.sh wt/ft3-julia`, `LIB=wt/ft3-tw`), then the library's test files: `logs/gates-<label>.log`, `logs/libtests-<label>.log` |
| `m-builds.sh <label> [apps…]` | the demonstrators' programs (table, report, plot, ode) trimmed, each binary's output against a session's: `logs/m-builds-<label>.log` |
| `csvdf.sh <label> [program]` | E-566's `csvdf` (or `city_report`) on the forks, trimmed: `logs/w166c-ft6-<label>-<program>.build.log` |
| `run_decl.sh <tag>` | each declaration's count: FT-0's tool (`../ft-audit/declcount.jl`, `FT_DECLARED=1`) over the signatures Base declares, in the forks' and the demonstrators' sessions: `logs/decl-{forks,demo}-<tag>.{txt,tsv,log}` |
| `x7.sh <tag> [which…]` | X-7, the calls left in Base that fully typed code reaches, by the build's check (`x7.jl`), and its ranking (`x7rank.py`): `logs/x7-<tag>-*.tsv`, `logs/x7-<tag>-rank.txt` |

The gates of this stage, kept in `gates/` here until they pass on these trees and the main session moves them to `../gates/`: `n86_base_declared.jl` (Base's own methods against its declarations, with its list
`n86_base_declared.list`) and `n87_trim_base_fixes.jl` (the fixes' programs as trimmed builds).

## Results

### 2026-12-09, the final round: julia `ft6` 3a79f46749, TraitWorld `ft6` 6a87511

| Check | Result | Log |
|---|---|---|
| the gates in force and the stage gates (`run_all.sh wt/ft3-julia`, `LIB=wt/ft3-tw`) | 118 and 9 passed; failed: n83, n84, n85 (FT-4's gates, not in these trees) | `logs/gates-ft6e.log` |
| FT-6's gates (`gates/`, kept here) | `n86_base_declared` passes (26 tests; 0 disjoint, 0 outside, 219 wider listed); `n87_trim_base_fixes` passes (three programs, 0 errors, the session's output) | `logs/staged-gates-ft6f.log` |
| the library's test files | 25 of 26; `verify.jl:231` fails as on the parent (FT-1b's `libtests-each`) | `logs/libtests-ft6e.log` |
| (a) plain results | against `base0`: 0 with another result but a closure's generated name; with the library 0 | `logs/controls-ft6e.log` |
| (b) the library's late load | ends 0 of 121,273 plain instances (`ft6a`, with `IntegerLike`'s `oftype`, `<=`, `*`, `isless`: 373; `ended.jl`, `logs/ended-ft6d.log`) | `logs/controls-ft6e.log` |
| the demonstrators' four programs, trimmed | 0 errors each; each binary's output (and PNG) the session's | `logs/m-builds-ft6e.log` |
| the five programs' check (gate n74) | 0 refusals | `logs/gates-ft6e.log` |
| `csvdf`, trimmed | 0 errors; 446 "no method" counted (CSV 282, Base 164) | `logs/w166c-ft6-ft6e-csvdf.build.log` |
| gate n70 (C-31's threads part), 8 runs of its closures case at 3 threads | the hooks kept as `Core.Callable`s in Base (c3d27e8592): 3 of 8 pass; Base without that change: 8 of 8; `next` 93c66a534b: 8 of 8; this round (the hooks typed in the build only): 8 of 8 | `logs/n70-repeat.log` |

Each number is a count on the build named; a number taken into the evidence needs its registry row. Compute nodes
csp14c01 to csp14c03, QoS standby, load 6 to 40; one run each; counts, no timings but where named.

### 2026-12-09: the fixes (`probe-base0.log`, `probe-ft6a.log`, `probe-ft6b.log`, `probe-ft6c.log`)

`base0`: julia `ft6` at 93c66a534b (the head, `next`), its driver. `ft6c`: julia 56c4fe7cf9 (Base: the typed `@sync`,
the hooks as `Callable`s, the declarations) with the driver at f5de2a6c78 (the default `show` per type, the build's
Base without a store and without a cleanup process, `_main` running the hooks and ending by `exit`).

| Program | `base0`: errors, the binary's output | `ft6c` |
|---|---|---|
| `sync.jl` (`@sync` over `@spawn`, `@async`, a failing task) | 2 (`wait` at `Any` in `sync_end`) | 0, the session's output |
| `atexit.jl` (hooks of zero and one argument) | 0, the hooks never run | 0, the session's output |
| `show_default.jl` (a struct's default `show`, `string`, `repr`) | 14 (`sizeof(x::Any)`, a field's `show` at `Any`) | 2: `write(io::IO, ::Char)` sums `write`'s results, `Any` at a stream typed `IO` (`show(stdout, x)`); a field of type `Vector{Symbol}` adds 24 in `show_vector`'s `:typeinfo` (`probe-ft6a`) |
| `errmsg.jl` (`repr`, `string` in a message; `println(e.msg)`) | 80, all at `print(io, ::AbstractString)` (`ArgumentError.msg`) | 80, the same |
| `caught.jl` (`catch e; showerror(stdout, e); println(e)` around `println(work(n))`) | 1,230 | 1,224 |
| `caught_typed.jl` (`catch e` around `work(n)`: the handler's type is `Union{TooFew, DomainError}`) | — | 116, all below `showerror(::IO, ::DomainError)`: `msg::AbstractString`, `val::Any`, the error hints' `Vector{Any}` |

- `ft6a` (the driver before the build's Base dropped the store's hook): `atexit.jl` 70 errors, from Base's own hooks
  (`SessionStore.save`, `temp_cleanup_atexit`), which now run at a program's end.
- The ODE program (`m-builds-ft6c.log`): 4 errors, `hasmethod(f, (Cint,))` at the `PartialFn`s the build counts as
  members of `Core.Callable` (every `Callable{A, S}` of the program shares values with the hooks' `Callable`); fixed in
  Base by `hasmethod(f, Tuple{Cint})` (c3d27e8592).

### 2026-12-09: the controls (`controls-base0.log`, `controls-ft6a.log`)

- (a) plain results, 8,170 methods of Base's and Core's exported functions: against `base0`, 0 with another result but
  one closure's generated name (`isapprox`'s keyword closure, `#733#734` against `#734#735`: Base has one closure more);
  2 methods only in FT-6: `put!(::SyncTasks, ::Task)` and `put!(::SyncTasks, ::T)`. With the library: 0 with another result against FT-6 alone.
- (b) the library's late load ends 0 of 121,432 plain instances (`base0`: 0 of 121,432).

### 2026-12-09: each declaration's count (`decl-forks-ft6a.txt`, `decl-demo-ft6a.txt`)

Julia 56c4fe7cf9, TraitWorld 46c7976; the forks' session (62 standard libraries, Tables, CSV, DataFrames,
PooledArrays, InlineStrings) and the demonstrators' (TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations,
CairoMakie, Distributions, Interpolations, IntervalArithmetic, OffsetArrays, StaticArrays, StatsBase, Unitful and the
plain twins). Methods: the forks' session; the demonstrators'. Base and the standard libraries from the forks' session.

| Declared signature | Methods | Base: within, wider, disjoint | Standard libraries | Disjoint elsewhere |
|---|---|---|---|---|
| `show(::IO, ::Any)::Nothing` | 277; 467 | 126, 11, 0 | 89, 5, 0 | DelaunayTriangulation 1 |
| `show(::IO, ::MIME, ::Any)::Nothing` | 125; 226 | 40, 12, 0 | 23, 17, 0 | Contour 5, DelaunayTriangulation 2, ComputePipeline 1, Cairo 1, Observables 1 |
| `print(::IO, ::Vararg{Any})::Nothing` | 45; 44 | 25, 4, 0 | 10, 0, 0 | — |
| `println(::IO, ::Vararg{Any})::Nothing` | 5; 5 | 4, 1, 0 | 0, 0, 0 | — |
| `showerror(::IO, ::Any)::Nothing` | 64; 92 | 35, 4, 0 | 9, 2, 0 | DelaunayTriangulation 3 |
| `repr(::Any)::String` | 1; 1 | 1, 0, 0 | 0, 0, 0 | — |
| `sprint(::Any, ::Vararg{Any})::String` | 1; 1 | 1, 0, 0 | 0, 0, 0 | — |
| `isequal(::Any, ::Any)::Bool` | 51; 80 | 20, 0, 0 | 9, 0, 0 | — |
| `isless(::Any, ::Any)::Bool` | 71; 84 | 17, 18, 0 | 5, 7, 0 | — |
| `hash(::Any)::UInt` | 3; 3 | 2, 1, 0 | 0, 0, 0 | — |
| `hash(::Any, ::UInt)::UInt` | 101; 119 | 38, 17, 0 | 20, 8, 0 | — |
| `==(::A, ::B)::Bool where {A <: Equatable, B <: Equatable}` | 98; 136 | 41, 26, 0 | 1, 0, 0 | — |
| `==(::Any, ::Any)::BoolLike` | 257; 356 | 90, 40, 0 | 39, 35, 0 | — |
| `!(::BoolLike)::BoolLike` | 4; 5 | 2, 0, 0 | 0, 0, 0 | — |
| `&(::BoolLike, ::BoolLike)::BoolLike` | 10; 15 | 6, 1, 0 | 0, 0, 0 | — |
| `|(::BoolLike, ::BoolLike)::BoolLike` | 9; 14 | 6, 1, 0 | 0, 0, 0 | — |
| `ndims(::Any)::Int` | 29; 30 | 10, 4, 0 | 2, 0, 0 | — |
| `eltype(::Any)::Type` | 128; 200 | 44, 27, 0 | 0, 4, 0 | — |
| `displaysize(::IO)::Tuple{Int, Int}` | 6; 6 | 4, 0, 0 | 1, 0, 0 | — |
| `displaysize()::Tuple{Int, Int}` | 1; 1 | 1, 0, 0 | 0, 0, 0 | — |

- No declaration has a disjoint method of Julia's own: none waits. Wider is an upper bound of a break (a method at an
  abstract signature inferring `Any`).
- Methods of a declared function in none of its declared signatures (a form of call Base does not declare; the
  forks' session): `!` Base 1, the forks 2; `&` Base 8; `|` Base 8, standard libraries 2; `==` Base 1; `isequal`
  Base 1; `repr` Base 2; `show` Base 5, the forks 5; `showerror` Base 5, standard libraries 2.

### 2026-12-09: X-7 (`x7-ft6c.log`, `x7-ft6c-rank.txt`)

Julia 56c4fe7cf9, TraitWorld 8809113 (0606272 for `csvdf`); the build's check (`fully_typed`) with the build's Base laid
over. The city report's check was cancelled after 21 minutes (E-567's case); the rest ranked without it.

- The five demonstrators' programs: 0 refused, in Base or anywhere; "no method" counted in Base: `ode_cb` 2.
- `csvdf`: 63 refused, none in Base (the session's check; the build has 0 errors: a disagreement for E-561's
  comparison, not Base's); 178 "no method" elsewhere, 35 of them in Base, all in `unsafe_copyto!`, `convert` at a
  union split's arm (open issue 274's pattern).
- Base's public functions at stand-ins (57 signatures): the containers, `==`, `hash`, `isequal`, `isless`, `string`,
  `repr`, `show` and `print` of a struct pass (the default `show` per type, laid over from the build's Base); the sites
  left: `showerror` of Base's exceptions (94 sites: `MethodError` 71, `BoundsError` 9, `DomainError` 6, `TaskFailedException`
  2, one each `ArgumentError`, `KeyError`, `ErrorException`, `CompositeException`), `show` of a `Vector` and a `Dict` of a
  stand-in (`_typeinfo_implicit`, one each).
- The ranking, by sources reached: `Base.showerror` (7 sources, 24 sites), `Base.Experimental.show_error_hints` (3, 10),
  `Base._typeinfo_implicit` (2, 2), `Base.unsafe_copyto!` (1, 35 "no method"), `show_list` (13), `show_unquoted` (12),
  `show_method_candidates` (8), `escape_raw_string` (5), `show_convert_error` (3), then 16 functions with one or two.
