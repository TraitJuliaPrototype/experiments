# FT-S3: the profile of the package check by owner, `TraitBase`, the option `surface`, the check that stops at a declaration (W-192 item (2b))

Stage FT-S3 of W-192, item (2b), its first part: the baseline profile of the package check of `TableCore` and `ODECore` by
the owner of each inferred frame (E-581), and why the image grows with the check; `TraitBase` (traits §10.5); the option
`@trait_module surface = TraitBase` (traits §13); the check that stops at a declaration (traits §14.3; the design note,
rule 26); the measurement after (E-582). By one Opus agent, no further agent. **Status:** reviewed ([the Opus review of FT-S3](../../../writeup/reviews/2026-12-12-fts3.md): merge after changes), the main
session's decisions applied (§ "After the review" below), merged. The sections after it describe the stage as first
built and reviewed; where they differ, "After the review" holds.

| Repository | Branch | Head | Worktree |
|---|---|---|---|
| julia | `fts3` (base `next` 60bfafe97e), merged into `next` e968151ac8 | db73dcb128 | `wt/fts3-julia` |
| TraitWorld | `fts3` (base `unified` 3e28b1c), merged into `unified` fcb56af | d29f6f1 | `wt/fts3-tw` |
| experiments | `fts3` (base `main` 6f1bd86), merged into `main` | this commit | `wt/fts3-root/experiments` (a root of its own for `run_all.sh`) |
| writeup | `fts3-writeup`, merged into `main` | | `wt/fts3-writeup` |
| TraitDifferentialEquations | `fts3`, unchanged but for its manifest (the library at `wt/fts3-tw`, not committed) | 21a5aa5 | `wt/fts3-tde` |

## After the review

[The review](../../../writeup/reviews/2026-12-12-fts3.md) found five holes the stop opens (V1 to V4; V5 older), corrected
the cost diagnosis (E-581 profiled a cold first run), and endorsed T-194 with changes. The main session decided
(2026-12-12); each is built on the stage's branches:

| Decision | Built | Where | Rows, gates |
|---|---|---|---|
| V1: no stop where an argument carries the module's code | in the compiler: `carries_module_code` (a function or closure of the module, a type of the module as a value, a callable of the module, at any depth), against `ClosedCheck.root`; a singleton function of another module takes the stop; in the walk: `_declaration_settles(tt, root)` | `Compiler/src/abstractinterpretation.jl`, `types.jl`; `TraitWorld/src/standin.jl` | Z5, Z5b, Z6 |
| V2: narrow by Julia's cache only at a dispatch tuple | `isdispatchtuple(atype)` before the cache is read | `closed_modular_result` | Z7, Z7n; open issue 280 |
| V3: trust per checked function | the mark is the list of declared functions the passed check read (`_checked_declared`); a module's `@declare`d functions are entries (`_declared_by`) | `package.jl`; `declared_entries_trusted` | Z8, Z8b |
| V4: the walk's stops carry residuals | wherever the walk does not follow a fully typed dependency's method (its stop, its generic path): `_WalkResult.settled`, carried in `_walk_and_narrow!`; and the obligation's discharge reads the callee's code (the stop off in its check; the kept closed check keyed by it) | `standin.jl`, `package.jl`, `fullytyped.jl` | Z10 (needed both) |
| V5: a deviation row | traits T-195 | | Z9, its expected failure |
| choice 5 | `getglobal`, `getfield` of Julia's module with a constant name: a qualified name | `traitbase.jl` | |
| choice 4 | traits T-196 (the lowering's `convert` in the surface, not settled) | | |
| proposal 3 | `surface_calls(M)`: each frame of Julia's code the closed check inferred, entered from the module's code; reported at the module's end, not refused (a call within an exported trait's operation at a member would be refused too; refusing waits for that) | `package.jl`, `traitbase.jl` | n101 |
| §5's first cut | built and measured, then taken out. Written first with the roots the review named (the check's keyword call, `surface_uses`), which gate n36 refused (W-167: the library's image holds fully typed code or code behind a run-time site); then as `precompile` of the module-end hook's run-time-site targets only. Measured (m3, the same node, `fts3` with it against `fts3nw` without, TraitWorld 02fab7e): `ODECore`'s precompile with the check 76.1, 76.2 s against 68.4, 68.5 s; its warm check 62.9, 65.4 s against 53.4, 54.6 s; `TableCore` 9.9, 10.0 s against 9.5 s, warm 2.27, 2.25 s against 2.19, 2.13 s. It makes the check slower, cold and warm; why was not profiled. The block is removed; the first cut goes to GT-39 as a step that needs n36's rule to admit the check's machinery | `TraitWorld.jl` (removed) | n36 |
| T-194 (1) to (3) | (1) every code instance at a stand-in left in Julia's caches is ended and taken out at the check's end (`_drop_standin_code!`): the reader that leaked was not the box check, and the drop covers any reader; (2) the module end's checks wholly inside `_outside_the_image` (reentrant), their compilation included; (3) gate n85 restores a checked package's image file and counts: no code instance at a stand-in, none of the check's machinery | `package.jl`, `implement.jl`, `surface.jl`; gate n85 | n85 |
| the walk's growth (§5) | tested: warm, the walk takes 24 to 26 s in every setting (both stops on; the compiler's off, the walk's on; both off; `diag_walk.jl`, `logs/diag-walk-d1.txt`), and the check with both stops on is the fastest (53.4, 58.2 s against 63.9 s with both off). The cold growth E-582 saw was compilation inside the walk's instances; the review's hypothesis is not the cause. Recorded, no fix. | | |

### The cost after the review (E-582 again, `measure2.sh m4`)

julia `fts3` db73dcb128, TraitWorld `fts3` d29f6f1 against the heads (julia `next` 60bfafe97e, TraitWorld `unified` 3e28b1c), one
job on csp14c01, load 92 to 95 of 128, 4 cores. Cold: `gt39.jl`, the package precompiled twice without and twice with the check.
Warm: `timed.jl`, the check three times in one session (the review's probe W); run 1 is a first run in its process.

| | `TableCore` heads | `TableCore` stage | `ODECore` heads | `ODECore` stage |
|---|---|---|---|---|
| precompile without the check | 3.5, 3.5 s | 3.3, 3.3 s | 6.2, 6.3 s | 10.5 (a first), 6.5 s |
| precompile with the check | 11.3, 11.4 s | 10.4, 10.4 s | 78.8, 78.9 s | 69.7, 69.2 s |
| the image with the check (`.so`) | 2.30 MB | 1.55 MB | 7.23 MB | 5.87 MB |
| the image without the check | 1.72 MB | 1.29 MB | 3.84 MB | 3.80 MB |
| the check warm, run 1 | 11.7 s | 11.9 s | 94.5 s | 90.2 s |
| the check warm, runs 2 and 3 | 2.30, 2.23 s | 2.19, 2.15 s | 53.0, 54.3 s | 54.4, 55.7 s |

- **Cold, the stop cuts 8 % (`TableCore`) and 12 % (`ODECore`) of the precompile with the check; warm, nothing.** Warm, the
  check is Base's code inferred at the module's calls (48 % and 41 %, the review's profile), and today's declarations do not
  cover the calls that cost (`convert`, `sortperm`, `string`): the surface's first tier is where the warm cost moves.
- **The image:** `ODECore`'s 155 external code instances are gone (the module end's and a later definition's checks outside the
  image); `TableCore`'s 4 code instances at a stand-in are gone (the drop at the hook's end). `ODECore`'s image keeps 10 code
  instances at a stand-in, compiled (`inspect-fts3-n6.txt`, `inspect1-odecore-fts3-q1.txt`): `diag_drop.sh` (a trace patched
  into the drop for the run, not committed) shows the module end's drop taking out 17,213 code instances and none left in the
  methods' tables at the process's exit, and no walk after it (t1, t2); how the image writer reaches them is not found.
  Recorded under T-194. The 596 method instances without code stay (T-194).
- **The first cut** (the check's run-time-site targets compiled into the library's image) measured slower, cold and warm (m3,
  the row above) and is taken out; GT-39's step (f).
- **GT-39's next steps, not built:** (d) one cache shared by an entry's levels of narrowing (level 2 and 3's closed checks are 97 %
  and 93 % Base, E-581); (e) a memo for the boundary hook (15 % and 18 % of the check warm).

### The runs after the review (julia `fts3` db73dcb128, TraitWorld `fts3` d29f6f1)

| What | Log | Result |
|---|---|---|
| the must-refuse corpus | `logs/check-c11.log` | 60 of 63 rows pass; X14, Y6, Z9 the expected failures of T-193, C-184, T-195; the review's Z5, Z5b, Z6, Z7, Z7n, Z8, Z8b, Z10 pass |
| the library's files | `logs/check-c12.log` | 26 of 26 pass |
| the gates | `logs/gates-all5.log` | 137 of 137 in force and 9 of 9 stage gates pass |
| the ODE port's suite | `logs/tde-s6.log` | passes |
| `forks/scripts/check_session.sh` | `logs/forks-s6.log` | passes: digests equal at 26 steps, 20 of 20 marks |
| the four demonstrators' programs trimmed | `logs/m-builds-s6.log` | each 0 errors, its output equal to the session's, the PNGs equal |
| gate n92b | `logs/n92b-repeat-r1.log`, `n92b-diag-d1.log`, `gates-g86.log` | failed 2 of 4 full runs on the stage (0 of 4 on the heads) on a node at load 90; its failing child alone 16 of 16 on both, and the gate passed in g86 and all5. It runs with the stub library: the stage and the heads differ only in Julia. Read as timing under load |


## 1. The baseline profile by owner (E-581)

On the heads (julia `next` 60bfafe97e, TraitWorld `unified` 3e28b1c), node csp14c01, load 97 to 106 of 128, 4 cores;
`profile.sh r2 heads`, `r3` (`logs/profile-*-heads-r2.txt`, `-r3.txt`). r1 put each sample at its outermost phase, so a
narrowed branch's closed check (which runs inside its parent's walk) counted as the walk, and summed recorded times past
the sampled ones; its accounting is replaced, its log kept. The check is `check_fully_typed(M; own = true)` in a session,
as the FT-S1 review's profile; its time is the sampled time inside the check (each run's wall time is larger: 14.6, 18.6 s
and 138.5, 141.2 s).

**How a sample is put to an owner.** Each sample is put to its innermost phase: the boundary hook, the verifier, a walked
instance, the closed check (its inference and optimizer), the walk's driver, the bookkeeping. The closed check's time is
split by each code instance's recorded self-time (inference and optimization of that frame, read before `closed_drop!`),
by the module of its method, less the boundary hook's time run inside that frame (timed apart); a walked instance's time by
its own timing. The recorded times are wall times that include pauses and constant propagation's frames; only their
proportions are used.

| Owner | `TableCore` r2 | r3 | `ODECore` r2 | r3 |
|---|---|---|---|---|
| the module itself | 19.8 % | 19.2 % | 29.3 % | 29.5 % |
| **Base and Core** (with the compiler) | **19.7 %** | **19.4 %** | **31.9 %** | **30.4 %** |
| the standard libraries | 0.0 % | 0.0 % | 2.4 % | 2.1 % |
| the library (TraitWorld, BaseTraits) | 0.2 % | 0.2 % | 0.2 % | 0.2 % |
| other packages | 0 | 0 | 0.1 % | 0.1 % |
| the machinery: the boundary hook (`_boundary!`) | 16.3 % | 17.4 % | 19.0 % | 20.2 % |
| the machinery: the walk's driver (narrowing, `_open_places`, check signatures) | 18.5 % | 18.4 % | 10.8 % | 11.0 % |
| the machinery: bookkeeping (`_check_methods`' own body, `_runtime_site`, `propose_declaration`) | 25.4 % | 25.2 % | 5.3 % | 5.6 % |
| the machinery: the verifier | 0.2 % | 0.1 % | 1.0 % | 0.9 % |
| the check, sampled | 11.4 s | 13.7 s | 95.6 s | 100.6 s |

- **Base, Core and the standard libraries: 19 to 20 % of `TableCore`'s check, 32 to 34 % of `ODECore`'s.** By the
  registered criterion (Base under 30 %: the modular check is not where the cost is), `TableCore` is under it and
  `ODECore` just over. The closed check's own inference of Julia's code is 13 % and 17 %; the rest of Base's share is the
  walk reading Base's frames at the stand-ins (8,242 of `ODECore`'s 9,510 walked instances, a third of the walk's time).
- **The narrowed branches re-infer Base.** `ODECore`'s closed checks by level (recorded): level 1 7.9 s (74 % the module),
  level 2 12.7 s (97 % Base), level 3 14.5 s (93 % Base). Each level's closed check has a cache of its own, so a branch
  infers again Base's frames its parent inferred at the same types; only frames that hold the narrowed stand-in differ.
- **Which of Base costs** (Base's recorded time by the function the code outside Base called into, `ODECore` r2): `convert`
  37 % (33,902 instances, from the module's code), `range` 14 % and `view` 13 % (from LinearAlgebra and the standard
  libraries), `string` 5.6 %, `StepRangeLen` 3.5 %, `push!` 3.4 %, `append!` 3.2 %, `Array` 2.1 %. `TableCore`: `sortperm`
  38 %, `string` 33 %, `push!` 16 %. **None of these is a declared function today** (`convert`: open issue 274; `string`:
  Open in traits §10.4). So the check that stops at today's declarations cuts little; it cuts where a declaration settles
  `convert` and the printing below `string` (`print`, `show` are declared, and the stop applies inside Base's code too).
- **The machinery is half of `TableCore`'s check and a third of `ODECore`'s**: the boundary hook (`_boundary!`, run at each
  call at an open value inside inference) alone 16 to 20 %.

**Corrected after the review (the flag "Base is not where the cost is" is withdrawn):** the profile above is of the check's first run in a session, after the script redefined three of the library's functions, so much of "the machinery" was the library's own code being compiled (83 % of `TableCore`'s first run and 45 % of `ODECore`'s is compile time, paid once per process; the review's probe W). Run warm, **Base, Core and the standard libraries are the largest owner: 48 % of `TableCore`'s check and 41 % of `ODECore`'s** (the review's warm profile); the module 30 % and 24 %; the boundary hook 15 % and 18 %; the bookkeeping 2 % and 0.4 %. So the modular check is where the steady cost is, as rule 26 expects, and it cuts what the surface's tiers declare: `convert` first. What a precompile pays is in between (a first run in its process).

## 2. Why the image grows with the check (E-581)

`image.sh i1 heads`, `inspect.sh n1` to `n4`, `diag_leak.sh d1` (`logs/image-*`, `logs/inspect-heads-n*.txt`,
`logs/diag-leak-d1.txt`). `ODECore`'s image: 3.84 MB without the check, 7.23 MB with it; `TableCore` 1.72, 2.30 MB. The
`.so`'s data sections grow (sysdata 2.02 to 4.46 MB, isbits data 0.85 to 1.28 MB, the relocation list 0.17 to 0.43 MB);
the machine code little (about 0.2 MB).

What the image with the check holds that the one without does not (`ODECore`; `TableCore` in brackets):
- **596 instances of the package's own methods** (40 without) [42, 5]: method instances the check makes at its check
  signatures and narrowed signatures (`_core_jacobian(::Any, ::V2, ::Vector{V100139}) where …`), without code, each with
  its types; in a session the package's instances go from 297 to 2,368 after the walk and 3,458 after the whole check.
- **10 code instances at stand-in types** [4], compiled to machine code: the package's own methods at `Opaque` types
  (`rhs_function(::ODEProblem{Opaque{100123}, …})`, `cell(::Dynamic{Column{Opaque{2}}}, ::Int)`), and [4] external ones,
  `Base._SplitTarget` at stand-in boxes. **This is a deviation of traits §14.1** ("an image keeps no instance at a
  stand-in"; "the check leaves nothing in the world"): proposed row T-194 below. Its source (`diag_leak.jl`): after the
  closed check alone 0; after the walk 12 code instances of the facts policy at stand-ins in Julia's global cache: the
  walk's bounded check at the box (`check_at_box`, traits §7.3) reads through a facts-policy `NativeInterpreter`, which
  infers into the global cache; the image writer then enqueues every specialization of the package's new methods that has
  code and compiles it.
- **155 external code instances** [82] (Base 131, TraitWorld 21, Core 3), with machine code: the check's own machinery
  and Base's code it runs (`check_signature`, `MethodCheck`, `SurfaceFault`, `_build_base`, `Sort._sort!`,
  `print_to_string`, `show_type_name`), and the callees of the compiled instances above. The check itself runs with
  `newly_inferred` off (`_outside_the_image`); these are compiled where that wrapper does not reach: the hook's own
  functions, compiled when `_runtime_site` calls them, and the image writer's compilation of the instances above.
- **The residuals** (`__tw_residuals__`, rule 19's second net, which the design keeps): 227 entries [111], about 60 KB
  serialized without the methods they name.
- No back-edge of the package's instances points at the check's dropped code (checked).

The serialized sizes of the types alone are small (kilobytes); which of the four categories holds the 2.4 MB of data needs
the image writer's own accounting, or the fix as an ablation. **The principled fix** is the rule the image already states:
the check leaves nothing in the world. (1) The box check's readings infer into a cache the check drops (a facts-policy
interpreter with a cache of its own, as the walk's `DefinitionCheckInterpreter`); (2) the module-end hook runs inside
`_outside_the_image`, its own compilation included; (3) the image writer skips an instance at a stand-in; (4) the method
instances the check makes are the open part: Julia has no way to take an instance back, so the check would make them in a
world it drops, or the writer would skip instances no code holds. Not built in this stage.


## 3. What each rule now does

### `TraitBase` (traits §10.5; rule 26)

- **A submodule of the library, `TraitWorld.TraitBase`, exported by name** (`TraitWorld/src/traitbase.jl`): after
  `using TraitWorld`, `surface = TraitBase` names it. It holds 55 names, each the same object as in Base or BaseTraits:
  - Base's functions that have declared signatures, read from each function's TypeName (`base/declared.jl`'s entries)
    when the library is compiled: `!`, `&`, `==`, `displaysize`, `eltype`, `hash`, `isequal`, `isless`, `ndims`, `print`,
    `println`, `read`, `repr`, `show`, `showerror`, `sprint`, `unsafe_read`, `unsafe_write`, `write`, `|` (the run's list
    is in gate n101's output); a declaration Base breaks would be held out (`_SURFACE_HELD_OUT`, empty: gate n86 finds no
    disjoint method of Julia's own);
  - Base's traits (`Equatable`, `BoolLike`, `IntegerLike`, `HasTLength`) and BaseTraits' (`HasLength`, `Iterable`,
    `Indexable`, `MutableIndexable`, `Resizable`, `Keyed`, `HasProperty`, `BoundedText`, with `lengthtype`, `textbound`,
    `asvector`, `retain!`);
  - the operations of those traits (`iterate`, `length`, `getindex`, `firstindex`, `setindex!`, `push!`, `resize!`,
    `haskey`, `get`, `keytype`, `valtype`, `eltype`; `IntegerLike`'s `+`, `-`, `*`, `isless`, `<=`, `one`, `zero`,
    `oftype`).
- **It defines no method** (gate n101); its list of declared names is read by a function of the library outside it.
- **`TraitBase.LinearAlgebra`:** `Solvable`, `LinearOp`, `apply!`, `ldiv!`, `size`.

### The option `surface` (traits §13)

- `@trait_module surface = TraitBase` (`scope.jl`): the macro records the surface for the module
  (`_set_surface!`); at the module's end (`implement.jl`'s end hook, before the package check) `surface_uses(M, S)`
  reads every method the module defines (its submodules' included; not the library's machinery) from its lowered code:
  - a name used (`sum`), resolved to its binding's owner: Julia's own (Base, Core with the compiler, a standard
    library) and not in the surface is a use;
  - a qualified name (`Base.similar`, the lowering's `getproperty(Base, :similar)`);
  - a call the lowering of a syntax makes (`Base.getindex` for `a[i]`, `Base.iterate` for `for`, `Base.string` for
    interpolation, `Base.getproperty` for `x.f`, `Base.materialize!` for dot syntax), named with its form;
  - a type of Julia's called (a constructor), and a method the module adds to Julia's function outside the surface.
  - The language itself is no use: builtins, intrinsics, `Core.kwcall`, the kept forms, `TypeVar` and `UnionAll`, a
    closure's capture, the keyword sorter's own body, a trait's equation.
- One report, each use at its line: "`Base.similar` is not in the fully typed surface (file.jl:7)". `SurfaceError` in
  `@enforce_fully_typed`, a warning otherwise.
- `surface_forms(M)` ranks the uses by form and name.

### The check that stops at a declaration (traits §14.3; rule 26)

- **In the compiler** (julia `fts3`, `Compiler/src/abstractinterpretation.jl`, `declared_call_result`,
  `closed_modular_result`; `types.jl`, `ClosedCheck.modular`, `ClosedCheck.settled`): in a package's check, a call with no
  open argument whose types lie within a declared signature is settled by it where
  - the function's declared signatures are trusted: Base's and Core's (held to them by Base's gate), or a module's whose
    package check passed (`declared_entries_trusted`, which reads the module's mark);
  - a method covers the call (`findsup`); else the call is inferred and its "no method" found (rule 15; row Z3);
  - its result: the declared result narrowed by the callee's result where Julia's own cache holds one valid in the
    check's world (a constant kept); with none, a concrete declared result; else the callee is inferred. A cached result
    disjoint from the declaration: inferred (the method breaks it).
  - The callee is not inferred; the settled calls are recorded (`settled`). The stop applies at every frame the check
    infers, inside Base's code too. A call at an open value was settled by its declaration before; that is unchanged.
- **In the library:**
  - the walk does not follow a declared function's call within a trusted declared signature (`_declaration_settles`,
    `standin.jl`); "a declared call at an open value needs a method at the stand-in" (FT-S2, U2) stays before it;
  - a module whose package check passes is marked (`__tw_check_passed__ = Ref(true)`, kept in its image, which Julia
    loads only with the dependency versions it was written with: so "the same versions of its dependencies" is Julia's
    cache validation); a later edit whose check fails and that stays clears the mark;
  - a call settled at a checked package's entry carries the entry's residuals up to the caller's entry ("rests on …
    (through A.f)", and the second net's list); where the call's types settle it, the obligation is discharged in the
    caller's own check: the entry is checked at the call's types (`fully_typed_by_type(…; package = true)`), a fault the
    caller's (row Z2);
  - `_MODULAR[] = false` turns both the compiler's stop and the walk's off: the control of gate n101 and of E-582.

## 4. What the surface lacks: the syntax forms and names of the ports' cores (item 3)

`forms.sh f2` (`logs/forms-*-f2.txt`; julia `fts3` f12d47db46, TraitWorld `fts3` 6bf33de; the check reads lowered code,
so later builds give the same counts). Each use is one name at one line.

| Outside `TraitBase` | `ODECore` (146 of its methods) | `TableCore` (17) |
|---|---|---|
| **field access `x.f`** (`Base.getproperty`) | **202** | **15** |
| **field assignment `x.f = v`** (`Base.setproperty!`) | **39** | 0 |
| arithmetic and comparison by name (`/`, `<`, `>`, `!=`, `>=`, `^`, `max`, `min`, `abs`, `sqrt`, `evalpoly`) | 74 | 9 |
| containers and ranges by name (`eachindex`, `isempty`, `:`, `copy`, `copyto!`, `zeros`, `sum`, `collect`, `sizehint!`, `sortperm`, `findfirst`, `in`) and comprehensions | 84 | 19 |
| string interpolation (`Base.string`), `string`, `join` | 5 | 7 |
| destructuring (`indexed_iterate`), `end` in indexing | 4 | 0 |
| constructors of Julia's types (`Generator`, `IteratorSize`, `LinearIndices`, …) and methods added to Julia's functions | 17 | 2 |
| in all | 446 | 55 |

- **The first tier the forms ask is field access and assignment**, which no declaration covers: `getproperty(x, f)` at a
  struct the module owns is `getfield`, settled by the type; at a value known by its trait it is `HasProperty`'s
  operation (traits §10.1). Proposal: field access and assignment at a type whose `getproperty` and `setproperty!` are
  Julia's defaults, and at a `HasProperty` value, are in the surface as syntax (the language's `getfield`), with no
  declaration needed; a type with its own `getproperty` is a use of it.
- Then the numeric trait (`/`, comparison, `sqrt`, `abs`, `max`: traits §10.4, "a numeric trait the design defines"),
  then the containers (`eachindex`, `isempty`, ranges, `copy`, `similar`, `zeros`), then `string` and interpolation.
- The lowering's `convert` at a typed place is covered (a choice, §5): 47 uses in `ODECore`, 2 in `TableCore`.

## 5. The choices, each mine, each waiting for the review

1. **`TraitBase` is a submodule of the library, `TraitWorld.TraitBase`, exported by name**, not a package of its own.
   `surface = TraitBase` names it after `using TraitWorld`. The reference's example `using TraitWorld, TraitBase` does not
   load a submodule in Julia; it would need a package `TraitBase` in the library's repository (proposal 1).
2. **Its declared functions are read from Base's TypeNames** when the library is compiled, not listed: the surface follows
   `base/declared.jl`. A held-out list (`_SURFACE_HELD_OUT`) is empty: gate n86 finds no disjoint method of Julia's own.
3. **A trait's operations enter with the trait** (`IntegerLike`'s `+`, `-`, `*`, `<=`, …), so the name check admits `+` at
   any type; whether a call at a type that is no member is settled is the package check's question (it is not: an
   operation is no declared function for the stop). The rule is name-level as written; a call-level surface is proposal 3.
4. **The lowering's `convert` at a typed place (a declared result, a typed local or field) is covered**: rule 5 asks every
   public result declared, so without it no fully typed module could be restricted to the surface. `convert` written by
   name is a use.
5. **The language is no use:** builtins, intrinsics, `Core.kwcall`, the kept forms, `TypeVar`, `UnionAll`, a closure's
   capture, the keyword sorter's body, a trait's equation method.
6. **The surface check runs at the module's end, before the package check**; `SurfaceError` in enforce mode (the package
   check then does not run), a warning otherwise; the option needs no fully typed mode.
7. **The stop's result** (the rule says "takes the declared result"): the declared result narrowed by Julia's own cached
   result for the callee where one exists; with none, only a concrete declared result settles the call; a call with an
   argument known beyond its type (a constant, a partial struct, a condition), or whose cached result is a condition, is
   inferred; a cached result disjoint from the declaration is inferred. Why: a declaration settles a call's target and
   type, not what inference knows beyond them. Settled literally, `!(::Bool)` (declared `BoolLike`) and `==` at constant
   arguments made dead branches live in Base's code; on build b3 four of `TableCore`'s entries became not fully typed
   (`join`'s annotated path below an error message) and gates n83, n84, n85 failed; on build b4 none. Proposal 2.
8. **The stop applies at every frame the check infers**, Base's code included, not only in the module's own code: the rule
   says "a call", and Base's printing below `string` is where the declarations settle most.
9. **A covering method is required** (`findsup`): a declared call no method covers is inferred, so rule 15's "no method"
   is found (row Z3).
10. **Julia's own entries are trusted by the module chain** (a function of Base, Core or their submodules); a package's
    by a mark the library sets in the module when its package check passes, in any mode (`__tw_check_passed__`, a
    `Ref{Bool}` kept in the image). "The same versions of its dependencies" is Julia's cache validation: an image loads
    only with the dependency versions it was written with.
11. **A failing re-check clears the mark** where the edit stays (a pirate's edit, warn mode); an owner's edit refused in
    enforce mode goes, and the mark stays.
12. **The obligation of a carried residual is discharged in the caller's check** where the call's types settle it (the
    entry checked at those types by `fully_typed_by_type(…; package = true)`); else it is listed for the second net. The
    second net runs only while a package precompiles; without this, a session's check of a caller missed it (row Z2,
    which failed before this choice).
13. **The walk stops at a declared function's call within a trusted declaration**; trait operations keep their reading.
14. **`_MODULAR[]`** turns the stop off in the compiler and the walk, for controls.

## 6. Proposals (rules beyond what the design note says; not decided)

1. **`TraitBase` as a package in the library's repository** (`TraitWorld/lib/TraitBase`), so that `using TraitBase`
   works as traits §10.5's example writes it; or the example becomes `using TraitWorld` with `surface = TraitBase`.
2. **Rule 26's stop, refined:** "settled by that signature: the check takes the declared result, narrowed by what Julia
   already knows of the callee at those types, and does not infer the callee; a call whose arguments the code knows beyond
   their types, or whose declared result types nothing the code after it can use (a set, `Type`) and of which Julia knows
   nothing, is inferred". Without it the literal rule loses constants and conditions (choice 7).
3. **A call-level surface:** a call is in the surface where it lies within a declared signature or a trait's operation at a
   member, not where its name is exported (choice 3). The name check stays as the cheap first report.
4. **Field access as syntax in the surface** (§4).
5. **One cache per package check for frames that hold no narrowed stand-in**, shared by the levels of narrowing: Base's
   frames are 93 to 97 % of levels 2 and 3 (E-581). It is no rule of the design, a cost cut the profile locates (GT-39).
6. **The check leaves nothing in the world** (proposed deviation T-194, §2): the box check's readings in a dropped cache,
   the module-end hook wholly inside `_outside_the_image`, the image writer skipping instances at a stand-in.
7. **The boundary hook** is 16 to 20 % of the check (E-581): a memo per call signature across a package check's levels, as
   the walk's readings are memoized.

## 7. A proposed tier order, from the profile and the forms

1. **`convert`**, declared (`convert(::Type{T}, x)::T where T`, rule 22; open issue 274): 37 % of Base's time in
   `ODECore`'s check, and the lowering's conversion at every typed place.
2. **Field access and assignment** as syntax (proposal 4): 241 of `ODECore`'s 446 uses outside the surface.
3. **`string` and interpolation, with printing**: 33 % of Base's time in `TableCore`; `print`, `show` are declared, so the
   stop already cuts below `string` once `string` is declared.
4. **Containers and sorting** (`push!`, `append!`, `sortperm`, `similar`, `eachindex`, ranges): 16 to 38 % of Base's time.
5. **The numeric trait** (comparison, `/`, `sqrt`, `abs`): 74 uses in `ODECore`, little Base time.
6. **LinearAlgebra's and the standard libraries' calls into Base** (`range`, `view`, `StepRangeLen`): 27 % of Base's time in
   `ODECore`, reached from LinearAlgebra's code; a `TraitBase.LinearAlgebra` with declared signatures settles them.
- Iteration with typed state (T-193), the tier the design note puts first, costs little in either profile (`iterate` 1.5 %
  of Base's time); it comes first for soundness (row X14), not for cost.

**Ranked again on a warm profile** (the main session's decision on the review: `convert` first, field access as a rule of
the syntax, the rest by warm runs). `PROFILE_WARM=1 profile.sh w1 fts3` (the check once before, unprofiled; julia `fts3`
db73dcb128, TraitWorld `fts3` d29f6f1, csp14c03; `logs/profile-*-fts3-w1.txt`). By owner: Base, Core and the standard
libraries 42.7 % of `TableCore`'s check and 35.5 % of `ODECore`'s; the module 26.8 % and 23.9 %; the boundary hook 19.1 % and
21.5 %; the walk's driver 4.6 % and 15.0 %; bookkeeping 6.8 % and 2.4 %. Base's time by the function called into:
`TableCore` `sortperm` 61.9 %, `push!` 17.0 %, `string` 9.8 %, `sizehint!` 3.8 %, `Set` 2.6 %; `ODECore` `convert` 36.6 %,
`range` (from the standard libraries) 15.8 %, `append!` 6.2 %, `push!` 5.5 %, `StepRangeLen` 5.1 %, `getindex` 2.7 %, `iterate`
2.6 %, `+` (from the standard libraries) 2.6 %, `string` 1.7 %, `view` 2.8 %. The order after the first two:

3. **Containers and sorting** (`sortperm`, `push!`, `append!`, `sizehint!`, `Set`, `getindex`): 87 % of Base's time in
   `TableCore`, 15 % in `ODECore`.
4. **The standard libraries' calls into Base** (`range`, `StepRangeLen`, `view`, `+`): 26 % in `ODECore`.
5. **`string` and printing**: 10 % in `TableCore`, 2 % in `ODECore`.
6. **The numeric trait**: little Base time warm.
- Iteration with typed state stays where soundness puts it (row X14; `iterate` 2.6 %).

## 8. Deviations proposed

- **T-194** (traits §14.1): the package check leaves code at stand-in types in Julia's global cache (the walk's box check,
  a facts-policy interpreter), and method instances of the package's methods at its check signatures; the image keeps
  them (`ODECore`: 10 code instances at stand-ins, 556 instances). Tool: `inspect.jl`, `diag_leak.jl`.
- The check that stops at a declaration (traits §14.3, Planned): built as choices 7 to 13; its status line would read
  Implemented but for proposal 2's refinement.

## 9. Results (build b4: julia `fts3` 48533642e9, TraitWorld `fts3` 6bf33de)

Compute nodes, QoS standby. Builds: b1 898 s, b2, b3, b4 about 900 s each (`logs/build-b*.out`).

| Run | Build | What | Result | Log |
|---|---|---|---|---|
| c1, c2 | b1 | n101, the corpus, the library | n101 failed (the gate compared BaseTraits' `HasLength` with Base's; then `TraitBase` defined a helper of its own); corpus 51, then 52 of 54 (Z2 failed until choice 12) | `logs/check-c1.log`, `-c2.log` |
| c3 | b2 | the same | n101 failed: the stop never fired (`parentmodule(Base)` is `Main`: the trust predicate missed Base) | `logs/check-c3.log` |
| c4, g1 | b3 (the predicate fixed) | the same; n101 alone | n101 passes; corpus 52 of 54; library 26 of 26 | `logs/check-c4.log`, `logs/n101-g1.log` |
| all2, m1 | b3 | every gate (stopped at 135); E-582 | n72 (its environment, copied in), n83, n84, n85, n92b failed; `TableCore` 7 of 21 entries not fully typed against 3 (`join`'s annotated path: choice 7's refinement) | `logs/gates-all2.log`, `logs/gt39-*-m1.txt`, `logs/diag-join-d1.txt` |
| c5 | **b4** | n101, n72, n83, n84, n85, n92b, the corpus, the library | **all pass; corpus 52 of 54 (X14 T-193, Y6 C-184 the expected failures; Z1 to Z4 pass); 26 of 26** | `logs/check-c5.log` |
| all3 | **b4** | every gate | **137 of 137, stage gates 9 of 9** | `logs/gates-all3.log` |
| s3 | **b4** | the ODE port's suite; the forks' session check; the four programs trimmed | **pass; pass; 0 errors each, each output (and PNG) the session's**; 4.6, 7.2, 6.8, 6.5 MB | `logs/suites-s3.log` |
| m2 | **b4** | E-582 (below) | | `logs/profile-*-m2[ab].txt`, `logs/gt39-*-m2.txt` |
| w1 | b4 | the walk's instances by method, both settings | below | `logs/walkdump-odecore-*-w1.txt` |

**Gate n101** (`logs/n101-g1.log`): `TraitBase` 55 names, its declared functions `! & == displaysize eltype hash isequal
isless ndims print println read repr show showerror sprint unsafe_read unsafe_write write |`; the module in the surface is
checked with 12 code instances (4 calls settled at a declaration, none of Base's printing) against 816 with the stop off;
the module outside it is named at each use (`Base.similar`, `Base.broadcasted`, `Base.materialize!`, `Base.string`, `sum`)
and refused in enforce mode; `PkgB101`'s check reads none of `PkgA101`'s code (3 instances with the stop off) and carries
its residual ("rests on Base's `something` … (through Main.PkgA101.unsome)").

## 10. The cost after (E-582)

Both settings in one job, alternating, node csp14c03, load 72 to 77 of 128, 4 cores, two runs each (`measure.sh m2`).
The heads (julia `next` 60bfafe97e, TraitWorld `unified` 3e28b1c) are the regression control.

| | `TableCore` heads | FT-S3 | `ODECore` heads | FT-S3 |
|---|---|---|---|---|
| precompile with the check | 11.8, 11.7 s | **11.3, 11.2 s** | 82.6, 82.6 s | **79.9, 78.4 s** |
| precompile without | 3.6, 3.5 s | 3.6, 3.6 s | 6.5, 6.4 s | 6.5, 6.5 s |
| the check at precompile | 7.3, 7.2 s | 6.6, 6.5 s | 71.6, 71.6 s | 69.3, 67.8 s |
| entries not fully typed (warn mode); narrowed | 3 of 21; 6 | **3 of 21; 6** | 55 of 128; 152 | **55 of 128; 152** |
| image with the check | 2.30 MB | 2.30 MB | 7.22 MB | 7.19 MB |
| the closed check's code instances (session) | 8,931 | **6,500 (−27 %)** | 90,970 | **56,316 (−38 %)** |
| the closed check's sampled time (session) | 1.8 s | 1.5 s (−17 %) | 20.7 s | 14.8 s (−28 %) |
| Base, Core and the standard libraries, share of the check | 20.3, 19.4 % | 16.4, 16.6 % | 33.4, 34.0 % | 32.1, 31.4 % |
| the walk's instances, share (sampled) | 23.9, 24.3 % | 24.4, 24.3 % | 41.8, 42.0 % | 48.3, 48.4 % |

- **The verdicts do not change**: the same entries, the same faults, the same narrowed branches.
- **The stop does what the baseline predicted, little:** the precompile with the check 4 % shorter in both packages, the
  check 4 to 9 %. The closed check itself infers 27 to 38 % fewer instances and takes 17 to 28 % less time, but in
  `ODECore` the walk's time grows by about as much: the same instances (9,904 against 9,511 walked; the readings apart 562
  against 566) take longer, chiefly `ODECore.adapt_callbacks` (89 instances, 6.8 to 10.4 s timed) and Base's
  `TwicePrecision` `Number` and `convert` (12 instances, 2.9 to 8.6 s) (`walkdiff.sh w1`). **Not explained in this stage**:
  an open question for the review, with the tool and the instances. The image is unchanged (T-194 is not addressed).
- GT-39's factor: ×3.1 (`TableCore`, 11.25 / 3.6) and ×12.2 (`ODECore`, 79.2 / 6.5) against ×3.3 and ×12.8 on the control
  on the same node.

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`; `ulimit -c 0`. The scripts resolve the
root as `wt/fts3-root`, which links every directory of the workspace (and `wt`) but `experiments`; each setting has a depot
of its own (`wt/fts3-depot-<setting>`).

| Script | What |
|---|---|
| `profile.sh <tag> [heads\|fts3]`, `profile.jl` | E-581, E-582: the package check of `TableCore` and `ODECore` in a session, a sampling profile at 5 ms with each sample at its innermost phase; each code instance of the closed check put to the owner of its method by its recorded self-time (read before `closed_drop!`, redefined in the script with its own body and a record first), each walked instance timed (a more specific `_walk_instance` that `invoke`s the original), the boundary hook timed apart and taken out of the frame it ran in; each sampled phase split by those proportions; Base's time by the function of Base the code outside Base called into, and the costliest calls into it |
| `image.sh <tag> [heads\|fts3]`, `image.jl`, `inspect.jl`, `inspect.sh` | E-581: the package's image with and without the check (precompiled twice, kept apart in `wt/fts3-images/`), each restored with `completeinfo` in a process of its own: its sections, its external code instances by owner and method, its own methods' instances (at a stand-in or not, with code or not), its back-edges, its residuals, relative sizes |
| `diag_leak.jl`, `diag_leak.sh` | which phase of the check leaves code at stand-ins in Julia's global cache |
| `forms.sh <tag>`, `forms.jl` | item 3: the uses of TableCore and ODECore outside the surface `TraitBase`, by kind, syntax form and name |
| `build.sh <label>` | build `wt/fts3-julia` |
| `check.sh <label> [corpus] [lib] [gate patterns…]` | the corpus (`-v`), the library's 26 files, the given gates, on the stage's trees |
| `gates.sh <label> [pattern…]` | every gate (no pattern) with the stage's gates |
| `suites.sh <label> [tde forks mbuilds]`, `m-builds.sh` | the ODE port's suite (`wt/fts3-tde`), the forks' session check (`env-forks`), the four programs trimmed (`env-demo`) |
| `gt39.sh <tag> [heads\|fts3…]`, `gt39.jl` | E-582: the precompile with and without the check, `TableCore` and `ODECore`, against the heads |
| `measure.sh <tag>` | E-582 in one job: two profiles on the stage's trees, then `gt39.sh` for both settings |
