# FT-6b: the decisions on FT-6's findings (W-192)

Stage FT-6b of W-192: the decisions of [the review of FT-6's findings](../../../writeup/reviews/2026-12-09-ft6-findings.md)
and the decision row "FT-6's findings, after the Opus review" ([the decision log](../../../writeup/record/decisions.md)).
Each item closes a deviation row: L-69, T-179, C-178, T-178, C-181, C-179, C-177, C-180, C-182.

The trees: julia `wt/ft3-julia` on branch `ft6b` (from `next` 3a79f46749), the library `wt/ft3-tw` on branch `ft6b`
(from TraitWorld `unified` 6a87511). FT-6's tools (`../ft6/`) are reused; their logs stay there.

## Status, for the next session (2026-12-09, at the coordinator's word to wind down)

**b3, the head's round (julia fef069ab0f), was running when the report was sent** (job 3924162, `final.sh b3`, SKIP_N70=1): its probes, the four programs, the controls and the gate suite land in `logs/*-b3.log`. Read them first.

The heads: julia `ft6b` (`wt/ft3-julia`), TraitWorld `ft6b` (`wt/ft3-tw`), both pushed. C-180's work is on julia
`ft6b-c180` (dd05f1c32c), not on `ft6b`.

| Item | Row | State | Commits | Shown by |
|---|---|---|---|---|
| 1 | L-69 | **done** | TraitWorld 08e624f (test in 9296a7b) | `test/basetraits.jl`, "a kept form's forwarding method: the declared signature" (b1: passes) |
| 2 | T-179 | **done** | julia 4842d675fd, fef069ab0f (the protocol public); TraitWorld 9296a7b | `basetraits.jl` (b1: passes); control (b): the library's late load ends 0 of 121,399 plain instances (b1) |
| 3 | C-178 | **done** | julia 4842d675fd | `show_default` trimmed: 0 errors, the session's output (b2); n86 in the suite (b3). Plain results at a receiver typed `IO` narrowed (17; B8's flag was wrong, below) |
| 4 | T-178 | **done: it held** | the test in TraitWorld 9296a7b | `basetraits.jl`, "a wide range's check at HasTLength{Int} fails at first use" (b1: passes); no change to the code |
| 5 | C-181 | **done** (b3: the ODE program 0 errors, the session's output) | julia cd325202c8 (the hooks back in Base, and `closed_inputs_differ`) | the ODE program trimmed (b2) |
| 6 | C-179 | **diagnosed; not fixed.** The fix on the head (53eb52b3ae) does not close the window: gate n70 0 of 8 on b2. The second fix, from b2's evidence, is on julia `ft6b-n70` (from ad568f0a97; one commit, it rebases onto the head), **not built** | julia 53eb52b3ae, ad568f0a97 (trace removed); `ft6b-n70` | gate n70: 0 of 8 (b2), `logs/n70-b2.log`, `logs/n70-instances-b2.log` |
| 7a | C-177 | **partly done:** the declared accessors (`io_typeinfo`, `io_color`) and the hints by signature are built; the payloads go by C-180 | julia c14067c758 | FT-6's probes on b2: `errmsg` 80 errors (FT-6: 80), `caught_typed` 110 (116) |
| 7b | C-180 | **partly done, off the head** (`ft6b-c180`): the rule as built refuses Base's own printing in every trimmed program (below); a fix is designed, not built | julia `ft6b-c180`: 331059093d (a place not closed refused), dd05f1c32c (the split at closed sites, E-573's counts, the check's saturation) | the probes on b1 (below) |
| 7c | E-573 | **not run** | — | — |
| 8 | C-182 | **built, not shown by a program** (no program of the suite saturates) | julia 6946839394 (the build); the check's half is in dd05f1c32c on `ft6b-c180` | — |

**C-179 on b2.** After a failing run, the second closure's code is live (worlds 40298:∞, the constant 2) with an edge
to `use70`'s code that the failure ended in every world (`logs/n70-instances-b2.log`): my check after the wait found
nothing ended yet. In `jl_member_queue_drain` and at dispatch, a check leaves (`member_check_leave`, which a waiting
task watches) *before* its state is set and before `member_failed_user` ends the code, so the waiting task wakes
first. `ft6b-n70` reorders both: a check ends only once its answer and the code it ends are in place. The next session
builds it and runs gate n70 eight times (`n70repeat.sh <label> gate 8`); 53eb52b3ae may then be redundant.

What a next session does first: build `ft6b-c180` with the fix of "C-180 on b1" below, run FT-6's probes and the four
programs (no regression against b2), then E-573.

## The flag rows, written before each change to Base was built

`CLAUDE.md`: a change that touches Base is flagged before it is built; its row names the guarantees for plain code it
touches ([facts §2](../../../writeup/reference/facts.md#2-the-guarantees), [§13](../../../writeup/reference/facts.md#13-the-settings)),
and a proxy measured first says what it does not model. Written 2026-12-09, before the build.

| | Change | Guarantees for plain code it touches | The proxy, and what it does not model |
|---|---|---|---|
| B7 | **`IntegerLike` and `HasTLength{L}` in Base's image** (`base/declared.jl`; T-179): two open sets with their contracts (as data for the library, and the operations for the compiler), `lengthtype(::Type) = Int`, the equation's protocol at the kept forms (`_equation_value`, `NoEquation`, moved from the library), the kept forms' memberships, and **new methods of Base's functions at Core's kept forms**: `+`, `-`, `*` (at `IntegerLike` and at `Int`), `isless`, `<=`, `oftype(::Dynamic{<:IntegerLike}, ::Int)`, `one`, `zero`, `Int(::Dynamic{<:IntegerLike})`, `length(::Dynamic{<:HasTLength})`, each also at `Compiled{…}`; and Base's memberships `Signed`, `Unsigned` in `IntegerLike`, `AbstractArray`, `AbstractDict`, `AbstractSet` in `HasTLength{Int}`. | G1 in a session: no value of plain code is a kept form, so no plain call reaches the new methods, and every answer is as before. G2 (facts §2.2): the methods exist in the system image before any code is compiled against the method table, so they end no code; what changes is inference of plain calls at an abstract first argument, which now match up to two more methods (`oftype(::Any, ::Int)`: 1 method becomes 3, within `max_methods`): a plain result may widen. `lengthtype`, `IntegerLike`, `HasTLength` are new names, `public`, not exported. The product setting (§13.1) and the setting `all` (§13.2) alike; trimmed binaries (§13.3): no plain program's split changes, since no plain value is a kept form. | (a) plain results (`../ft3/plain_results.jl`, 8,170 methods of Base's and Core's exported functions) against FT-6's final build (`base0` of this stage: julia 3a79f46749), with and without the library; (b) the library's late load (`../w134/plain.jl late`): 0 ended expected, against 373 when the library declared the same methods (FT-6's `ft6a`). Not modelled: plain packages' own code at `oftype(::Any, ::Int)` and the like compiled in their images (the control reads Base's and Core's functions only); a package that defines `Base.lengthtype`'s name for itself. |
| B8 | **`IO`'s operations declared** (`base/declared.jl`, `base/iotrait.jl`; C-178): `write(io::IO, ::UInt8)::Int`, `read(io::IO, ::Type{UInt8})::UInt8`, `unsafe_write(io::IO, p::Ptr{UInt8}, n::UInt)::Union{Int, UInt}`, `unsafe_read(io::IO, p::Ptr{UInt8}, n::UInt)::Nothing`; the same results on `IO`'s contract, which a call at a receiver typed `IO` splits by. | None of plain code's results: a declaration is read only by fully typed code (compiler §7.1), and a contract's result only at a receiver typed `IO` in fully typed code or a closed build. Every stream of Base returns these types already (the review's probe, §5: 13 types, vanilla 1.13.2 and `ft6` alike; `Process`'s `write` infers `Any` through `pipe_writer(io)::IO`, and returns an `Int` when it runs). With the library loaded, a package's method of `write(::MyIO, ::UInt8)` returning another type is reported where it is defined (rule 10), and a fully typed caller asserts. In a trimmed binary (§13.3) a stream's `write` that returns another type raises `TypeError` at the assertion, where the session returns its value (G1 allows an error). | gate `n86_base_declared` (Base's own methods against the declarations: 0 disjoint expected); (a) plain results; `print(stdout, x)` of a struct trimmed (`../ft6/prog/show_default.jl`), its output against the session's. Not modelled: packages' streams (`TranscodingStreams`, `Sockets.TCPSocket`) and what they return; `Process`, whose `write` the build's split reaches through `pipe_writer`. |
| B10 | **The data Base's printing reads, typed** (C-177; the design's rule 21): (a) an `IO`'s context read by declared accessors, `io_typeinfo(io) = get(io, :typeinfo, Any)::Type` and `io_color(io) = get(io, :color, false)::Bool`, where Base's printing read the property untyped (`show.jl` 5 reads, `set.jl`, `some.jl`, `namedtuple.jl`, `strings/annotated_io.jl`); (b) the error hints kept by their signature, `Base.Experimental._hint_handlers::IdDict{Core.TypeName, Vector{Pair{Type, Core.Callable{Tuple{IO, Any, Vararg{Any}}, Any}}}}` (was `Vector{Any}` of tuples). | G1 in a session: a context whose `:typeinfo` holds a value that is no type, or whose `:color` holds no `Bool`, raises `TypeError` where Base printed (`arrayshow.jl` already asserts `:typeinfo::Type`; `ioproperties` already needs a `Bool` in its `?:`); `annotated_io`'s `get(io, :color, false) == true` becomes the `Bool` itself (`1 == true` is no longer read as colour). A hint registered as a callable object that is no `Function` and no declared `Callable` fails at `register_error_hint` (a `convert` error) where it was kept. Code that reads `_hint_handlers` as `Vector{Any}` of tuples breaks: none in Base or the standard libraries (REPL's test empties it). Plain results: the accessors' callers infer as before or narrower. | (a) plain results; FT-6's probes (`../ft6/prog/`: `show_default.jl`, `errmsg.jl`, `caught_typed.jl`) as trimmed builds, their errors against FT-6's `ft6c`; the library's `hints.jl` and `messages.jl` tests. Not modelled: packages that read `_hint_handlers` (an internal of `Base.Experimental`); contexts set by packages with non-standard values under these two keys. |
| B9 | **The `atexit` hooks as `Core.Callable`s in Base itself** (`base/initdefs.jl`, the revert of 3a79f46749; C-181): FT-6's B3 again. | As FT-6's B3: G1, the hooks run in the same order with the same arguments, a hook's error prints as before; a `Type` pushed into the internal `Base.atexit_hooks` directly fails its conversion. | (a) plain results; gate n70 eight times (C-179); the ODE program trimmed (4 errors in FT-6's `ft6c`, from the hooks pooled with every `Callable`). Not modelled: a hook that calls `exit(n)`. |

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; `ulimit -c 0`.

| Script | What |
|---|---|
| `final.sh <label>` | the last round: build, n70, n88, the probes, the four programs, the controls, the gate suite with the library's tests |
| `probes.sh <label> [programs…]`, `trimprobe.jl` | FT-6's probe programs (`../ft6/prog/`) trimmed against a session: `logs/probe-<label>.log` |
| `controls.sh <label>` | (a) plain results against FT-6's `ft6e` (`logs/plain-base*.txt`), (b) the library's late load |
| `m-builds.sh <label> [apps…]`, `env_demo/` | the four demonstrators' programs trimmed |
| `gates_tests.sh <label>`, `staged_gates.sh <label>` | the gate suite and the library's tests; ft6b's staged gate n88 (`gates/`) |
| `csvdf.sh <label> [program]` | E-566's `csvdf` or `city_report` trimmed on the forks (for E-573; not run) |
| `n70repeat.sh <label> <mode> [N]` | gate n70 (`gate`), or one of its cases at 3 threads (`closures`, `barrier`: the argument hidden from inference, `constant`), N times (`n70repeat.jl`): `logs/n70-<label>.log`, each RESULT line and the passes |

## Results

### 2026-12-09: gate n70 (C-179), and the probe

| Build | gate n70, 8 runs | closures case at 3 threads, 8 runs | the probe, `W70(Base.inferencebarrier(1.0))`, 8 runs | Log |
|---|---|---|---|---|
| julia 3a79f46749 (FT-6's head: the hooks typed in the build's Base only) | 7 of 8 (run 1: closures, 3 threads, `RESULT true false 2`) | 8 of 8 | — | `logs/n70-base.log` |
| julia f1552a5d90 (the hooks as `Core.Callable`s in Base, no `declared.jl`; branch `ft6b-probe`) | 0 of 8 | 0 of 8, `RESULT true false 2` | 0 of 8, **`RESULT false false 2`** | `logs/n70-probe-f1552a5d90.log` |
| b1: julia 331059093d (the hooks back in Base, item 5) | 0 of 8 | 0 of 8, `RESULT true false 2` | 0 of 8, `RESULT false false 2` | `logs/n70-b1.log` |

Compute nodes csp14c01, csp14c02, QoS standby, load 14 to 21.

**The probe decides neither way.**
- With the argument hidden, the *first* task returns 2 too, and the hook is never called (`logs/` and the scratch runs:
  hook calls 0, at 1 thread as at 3, in a plain call as in a task). Inference infers `use70(::W70)` at the family
  `W70`, folds it to the constant 2 and deletes the call; `jl_member_note_use` notes only a concrete member type, so no
  member is noted and no check runs. **A hole of its own:** code that reaches a method at a set through a non-concrete
  type under a pattern's entry uses every member of the pattern with no check. Gate `gates/n88_member_family_check.jl`
  states it and fails (b1). Proposal at the rule (compiler §10.4): a call resolved to a method at a set at an argument
  whose type is not concrete, under a pattern's entry with members not all checked, is left to dispatch (which asks the
  hook per concrete type), as a call at a member whose check failed is. Its cost: code at a family type loses its fold
  until its members are checked. A new deviation row (C-190 proposed) for the main session.
- Not concrete evaluation: with `sz70` made non-foldable (it reads a `Ref`), the closures case still fails 4 of 4.

**The window, found by a trace** (`JULIA_MEMBER_TRACE`, a temporary commit, `logs/n70-trace-b1-login.log`, and the
scratch run whose code instances are printed): the second task does wait for the check in progress and looks its code
up again, twice. But the closure's code, inferred while the check ran, took `use70`'s constant 2 and kept worlds
40300:∞, while the failed check ended `use70`'s code in every world (40298:40297); the walk over backedges did not end
the closure's code, and the look-up after the wait returned it. **The fix** (53eb52b3ae), at §10.4's "looks the code
up again, or dispatches the call again where the check ended the code": code resting on code ended in every world (an
edge to a `CodeInstance` with empty worlds) is ended too where a task waited (the end of the outermost inference, the
constant-return entry, the first run of lazily emitted code). Its runs: b2.

### 2026-12-09: b1, julia 331059093d, TraitWorld 9296a7b

| Check | Result | Log |
|---|---|---|
| the library's `basetraits.jl` | all pass (L-69's test, `IntegerLike` with comparison, `*` and `oftype`, T-178's test) | `logs/basetraits-b1.log` |
| (b) the library's late load | **ends 0 of 121,399 plain instances** (FT-6's `ft6a`, the same operations declared by the library: 373) | `logs/controls-b1.log` |
| (a) plain results against the base (FT-6's `ft6e`) | 17 with another result, all `IO`'s operations at a receiver typed `IO` or `AbstractPipe`: `Any` became `Int64`, `Union{Int64, UInt64}`, `Nothing`, `Bool`, `Int8` (`write(::IO, ::Char)`, `read(::IO, ::Type{Bool})`, …); 29 new signatures (the kept forms' methods); with the library the same 17 | `logs/controls-b1.log` |
| FT-6's probes trimmed | `show_default` 19 errors, `atexit` 43, `errmsg` 65, `caught_typed` 94: a regression from C-180's first part (below) | `logs/probe-b1.log` |
| the ODE and table programs trimmed | 9 and 11 errors: the same cause | `logs/m-builds-b1.log` |
| staged gate n88 | fails, as expected (the hole above) | `logs/staged-gates-b1.log` |

**B8's flag was wrong about plain code.** Plain inference reads the contract's declared results at a receiver typed
`IO` (the split of compiler §7.5 is in force for plain code), so 17 plain results narrowed. G1: a package's stream whose
method returns another type now meets the split's assertion (`TypeError`) where plain code returned its value. For the
main session: a tension or a flag row's correction.

**C-180 on b1: the rule as built refuses Base's own printing.** The build's report on `show_default`
(`logs/probe-b1r-show_default.build.log`): 8 places not closed, among them the result of `IOContext(io::IO, …)` (its
family `IOContext{IO_t}`, compiled at `IO`), which reaches `stdout`'s place; so `IO` lists no members, every call at a
receiver typed `IO` is refused. Two causes, both of the implementation, not of the rule:
- **Openness judged on stale code.** The places not closed accumulate from round 0, where calls at `IO` are not split
  yet (no members): `IOContext`'s constructor runs at `IO` and returns its family, not followed. A place not closed
  lists no members, so `IO` is never split: a cycle. The fix (designed, not built): the rounds note openness without
  enforcing it, the open places are noted afresh each round, and once the rounds converge one more round refuses the
  sets and sites a place not closed in the last round's code reaches. The constructor is then split over `IO`'s
  members (compiler §7.6's static parameter bound by a value of a set) and returns concrete types.
- **Values that are types** (`Type{Int16}` in the terminfo reader, `Type{T}` from `typesplit`) were taken as not
  followed; their kinds are final (`DataType`, `UnionAll`, `Union`, `TypeofBottom`): count them as those.
The remaining places not closed in `show_default` (a value typed `Any` in `show(::IO, ::Type)` and in
`showerror_nostdio`, called from `__init__`) reach no set there. With both fixes, E-573 measures the rule.

### 2026-12-09: b2, julia ad568f0a97, TraitWorld 9296a7b (C-180 reverted; the n70 fix; C-177's typed data)

| Check | Result | Log |
|---|---|---|
| gate n70, 8 runs; its closures case, 8 runs | 0 of 8; 0 of 8, `RESULT true false 2`: the fix 53eb52b3ae does not close the window (above) | `logs/n70-b2.log`, `logs/n70-instances-b2.log` |
| FT-6's probes trimmed | `show_default` (a struct's `print(stdout, x)`, `string`, `repr`) **0 errors, the session's output** (C-178); `atexit` 0, the session's output (the hooks in Base, C-181); `sync` 0, the session's output; `errmsg` 80 errors (FT-6's `ft6c`: 80); `caught_typed` 110 (FT-6: 116): C-177's typed data alone moves little, the payloads wait for C-180 | `logs/probe-b2.log` |
| the four programs trimmed | `plot` 0 errors, output and PNG equal; `table`, `report`, `ode`: the sessions fail to load (`OwnershipError`: a trait module that declares `no_pirates`, TraitTables' `TableCore` and `ODECore`, adds its method of `Base._equation_value`, an owner-only function of Base); `report`'s object step crashed (exit 139), `ode` 2 counted "no method"s at `unwrap(::typeof(lorenz!))` | `logs/m-builds-b2.log` |
| (a) plain results | as b1: the same 17 | `logs/controls-b2.log` |

The `OwnershipError` is T-179's: the equation's protocol moved to Base and was not public. Fixed at fef069ab0f (Base
declares `_equation_value` and `NoEquation` `public`, the extension point of every trait). The gate suite on b2 was
stopped for it; b3 is the head's round.

### 2026-12-09: b3, the head, julia fef069ab0f, TraitWorld 9296a7b

| Check | Result | Log |
|---|---|---|
| FT-6's probes trimmed | as b2: `show_default`, `atexit`, `sync` 0 errors and the session's output; `errmsg` 80, `caught_typed` 110 | `logs/probe-b3.log` |
| the four programs trimmed | **table, report, plot, ode: 0 errors each, each binary's output (and PNG) the session's** (C-181's control: the ODE program with the hooks in Base) | `logs/m-builds-b3.log` |
| controls, the gate suite, the library's tests | running when this was written | `logs/controls-b3.log`, `logs/gates-b3.log`, `logs/libtests-b3.log` |

## Choices

Each a choice of mine while building; the main session records it.

1. **L-69: only a further argument declared `Self` is typed by the trait.** Lowering §2 says the forwarder's signature
   is the operation's declared signature. An argument whose declared type names a parameter (`push!(c, x::T)`) or the
   operation's own variables stays untyped, as lowering §2's earlier bullet says: typing it would bind the parameter
   through the box's instance (`Dynamic{<:Resizable{T}}`), which the subtyping of an intersection's box may not do, and
   would refuse a conversion the member's own method makes (`push!(::Vector{Float64}, 1)`). A further `Self` becomes
   the bare trait, as the receiver's `Dynamic{<:X}` is bare.
2. **T-179: the alias `HasLength` stays the library's.** `Base.HasLength` is `IteratorSize`'s value; Base cannot bind
   the name. BaseTraits defines `HasLength = HasTLength{L} where {L <: IntegerLike}` over Base's two traits.
3. **T-179: Base keeps the contract as data,** `svec(:trait_contract, mod, params, bounds, inputs, supers, ops,
   fields, equations, attribute, concrete)`; the library's `contract()` reads it into its `Contract` once per set. Base
   does not hold the library's types. The equation's protocol at the kept forms (`_equation_value`, `NoEquation`) moves
   to Base, since Base's `HasTLength` answers through it and a library's subtrait (`Indexable{T} <: HasTLength{Int}`) asks
   it; each `@trait` adds its method of Base's function at its own trait.
4. **T-179: Base's types' memberships are Base's** (`Signed`, `Unsigned` in `IntegerLike`; `AbstractArray`,
   `AbstractDict`, `AbstractSet` in `HasTLength{Int}`), declared raw as `Equatable`'s are, checked at first use by the
   library's hook. The library declaring them would be a membership of Base's type in Base's set by a third module.
5. **T-179: Base does not mark the operations open** (`jl_set_open_operation`): Base has no owner-only option, so the
   flag changes nothing there.
6. **C-178: the declared results are on the functions (`declared.jl`) and on `IO`'s contract (`iotrait.jl`).** The
   split at a receiver typed `IO` reads the contract's method's declared result; fully typed code at a set reads the
   function's declaration. `flush`, `lock`, `unlock`, `get`, `haskey` stay `Any`.
7. **C-180: argument sites count as closed in a build.** In a build with 0 verifier errors every call of an instance
   is an `invoke` the build notes, so the values at an instance's argument are what its callers pass. A value that
   reaches an instance by a path the build does not note (a call left to dispatch) is refused by the verifier anyway.
8. **C-180: a variable assigned (a slot) and a builtin's result are not followed** at a call's argument: such a call
   is not split by sites, and stays as before (dynamic, refused). So `showerror(io, e)` at the `e` of a `catch` is not
   split yet: the exception a `catch` reads is no place in this tree (W-191's 4ca6a3fb73 is not on `next`).
9. **C-180 kept off the head.** Its first part regressed every trimmed program of Base's printing (b1), so the head
   (`ft6b`) carries the revert (11cb8b18f1, 73a1005828) and the work stays on `ft6b-c180` for the fix above.

## The diagnosis scripts (`diag/`)

Run on the login node with the tree's julia, `--project=experiments/implementation` (the stub library), seconds each:
`diag.jl <barrier|const>` (one task: the hook is asked), `diag3.jl <call|async|task|spawn>` (the argument hidden: no
hook call in any), `diag4.jl` (the closures case with a non-foldable `sz70`: still fails), `diag5.jl` (the typed code
of the hidden-argument form: `use70` folded to 2), `gate_closures2.jl` (the gate's closures case, then the code
instances of both closures and of `use70`, with their worlds). `JULIA_MEMBER_TRACE=1` printed the queue's waits on
julia 331059093d to 1a7e203d7a (`logs/n70-trace-b1-*.log`); the trace is removed at ad568f0a97.
