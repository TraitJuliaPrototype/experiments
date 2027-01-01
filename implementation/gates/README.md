# The gates

A gate is a Julia script that asserts a rule of the references on a built tree: it prints `<name>: OK` and exits 0, or
asserts. One Julia process per gate, niced, 4 cores (`source env.sh` first).

## How to run

    experiments/implementation/gates/run_all.sh julia-next             # every gate in force, then every stage gate
    ALL=1 experiments/implementation/gates/run_all.sh julia-next       # the same, the long stage gates too (none now)
    experiments/implementation/gates/run_all.sh julia-next 'm[12]_*'   # the gates in force that match a pattern: '[nf]*', 'n20_*'
    LIB=TraitWorld-base experiments/implementation/gates/run_all.sh julia-unified   # another tree of the library

- One line per gate: `PASS name`, or `FAIL name (exit n)` with the last lines of its output. Then the tallies:
  `gates: …` for the gates in force and, without a pattern, `stage gates: …`. Exit status 1 if any failed.
- **"The gates pass"** means this command without a pattern: every gate in force and every stage gate
  (playbook §3, open issue 237).
- A pattern that matches no gate in force is looked up in `not-in-force/` and `retired/`, so that the scripts of
  earlier experiments that name such a file still run it.

## What is in force

- **The gates in force** are the files `*.jl` in this directory, but `util.jl` (shared probes): 111 files, `m1_*` and
  `m2_*` (the type system and dispatch, 30), `n*` (74) and `f*` (7). The list is below.
- **The project.** A gate runs with the stub library of `../src/Traits.jl` (`--project=experiments/implementation`:
  `@trait X`, `@implement X S`, `declare_membership`; no contract checks, no fields, no operations as entries). A gate
  whose header has the line `# project: TraitWorld` runs with the library's tree (`--project=TraitWorld`), since its
  rule is the library's: `n8_callable_box.jl`, `n26_callable_late_method.jl`, `n35_trusted_result.jl`, `n36_library_deep.jl`.
- **Expected failures inside a gate.** None. W-165 flipped the two that W-164 wrote (`n8_callable.jl`, the tie of two
  methods at `Callable` instances, compiler C-147; `n20_unmet_lookup.jl` (5), the unmet lookup's ambiguity at
  `Callable` and at a bare parametric set, C-148): each now asserts the rule, and fails on `next` a5bd871cce
  (`../w165/logs/gates-head-flipped.log`).
- **The stage gates** are the gates of each stage of the running iteration, kept in the stage's directory and
  listed in `stage_gates.txt`, one line each: the path relative to `experiments/implementation/`, the project
  (`none`, `stub`, `TraitWorld`) and flags (`verdict`: the script exits 0 either way and its last line must hold
  `: OK`; `long`: run only with `ALL=1`; `runs`: it asserts nothing, it prints what it measures and passes if it
  runs).

  | Stage gate | What it holds | Project |
  |---|---|---|
  | `w155/gate_deep.jl` | D-5: the G2 bit is the deep class (compiler §3.2; E-417) | none |
  | `w155b/gate_d11.jl` | D-11: a membership adds no type equality inside an invariant parameter (compiler §4.5; E-456) | TraitWorld, verdict |
  | `w160/check/new_fold.jl` | E-436: the fold at `new` records its edge, a non-member is still refused (compiler §4.8) | TraitWorld |
  | `w160/check/stores.jl` | E-441: whether a store into storage typed by the trait queries the membership when it runs | TraitWorld, runs |
  | `w160/check/kept_own.jl` | E-444: the walk replays a method at a bound the signature sets, at its own signature (compiler §5.5) | stub |
  | `w160/check/mistakes.jl` | E-440: E-401's mistakes, read at the box | TraitWorld, runs |
  | `w161/merge/delete_forwarder.jl` | E-496: code that decided a positive membership ends when the membership is taken back | TraitWorld |
  | `w161/d2/gate.jl` | E-500, D-2: `Callable` is a contract at the box (traits §9; compiler §7.4) | TraitWorld |
  | `w161/d4/op150.jl` | E-498, D-4: an operation is an entry, an untyped method serves it (traits §4.1; open issue 150) | TraitWorld |

  Not listed: `w161/d4/mistakes.sh` (E-498, fifteen processes and a table, no verdict) and the suites of
  `w161/suites.sh` (the library's, the ports', Julia's test files).
- **Retired gates** go to `retired/`, with a line here: which rule replaced the gate's and which gate holds it.
  None is retired: W-164 rewrote each of the four gates that asserted a replaced rule.
- **Not in force: `not-in-force/n6_attribute.jl`** (W-156, compiler C-112): W-111's gate of a trait argument's
  attribute (the five steps, the casts, `Core.attributed_call`, `keep`, the module options `dynamic` and `first_seen`).
  It only tests what is removed: Julia resolves no attribute at a call. `n33_compiled_as_julia.jl` holds the rule in
  force. It fails when run (`keep` and the casts are gone).
- **Not in force: `not-in-force/m3_*.jl`** (9). The earlier attempt's later stages (the facts policy and the record:
  run-time sites and effects, the record's kinds, the G2 bit and counts, fold records, an image round trip, the
  ambiguity report with dominance, the test bed `all`). They call the session marks `Compiler.mark_facts!` and
  `mark_concrete!`, which the module option and the method flag replaced, and need packages this project lacks;
  they fail when run. Each is re-judged at the stage that takes up its subject. `m3_ambiguity_dominance.jl` pins a
  rule the references do not have (a fixed-arity method at one set beating a `Vararg` at another; compiler §5.2
  leaves two unrelated sets unordered, and dispatch raises at the member). Their `include` names `../util.jl`.

## Results

| Date | Build | What | Result |
|---|---|---|---|
| 2026-12-06 | `next` 7334021510, TraitWorld `unified` 209da1e; a compute node | `run_all.sh julia-next` (open issue 268, E-565): `n73_closed_final_negative`, `n74_programs_fully_typed` new; `n74` fails on `next` 7abef35434 at the ODE program with callbacks (`../e565/logs/n74_both.log`) | gates in force 111 of 111; stage gates 9 of 9 (`../w190/logs/gates-build31.log`) |
| 2026-12-05 | `next` cb2b43514a, TraitWorld `unified` ac5a949; a compute node | `run_all.sh julia-next` (W-179 to W-189): `n65_owner_only_public`, `n66_vararg_builtins`, `n67_strict_image_family` new; `n9`, `n32` widened | gates in force 104 of 104; stage gates 9 of 9 (`../w179/logs/gates-build3.log`) |
| 2026-11-18 | `w156` 4bf381040c (the attribute's machinery gone, the wrapper in Core: compiler C-112, C-113, C-114), TraitWorld `w156` 6ad7098; load 6 to 9 of 128 | `run_all.sh wt/w156-julia` (W-156, third part): `n6_attribute` not in force, `n33_compiled_as_julia` new; `n13`, `n14`, `n20`, `n21`, `n30`, `f2`, `m1_no_wrappers` rewritten to the rule in force; the stub imports no cast | gates in force 72 of 72; stage gates 9 of 9 (`../w156/logs/c-s3-gates.log`) |
| 2026-11-18 | `next` 02139b2168, TraitWorld `w156` ea72682 (the attribute's surface removed: traits T-126, T-127); load 17 to 19 of 128 | `run_all.sh julia-next` (W-156): `n8_callable_box`, `w161/d2/gate.jl` take the library's `compiled_for`; `w160/check/new_fold.jl`, `stores.jl`, `mistakes.jl` write `@trait_module` without `first_seen = false` | gates in force 72 of 72; stage gates 9 of 9; 124 s (`logs/w156b-julia-next.log`) |
| 2026-11-18 | `next` a5bd871cce (the binary reports `a5bd871cce*`), TraitWorld `unified` 51e3a86; load 4 to 13 of 128 | `run_all.sh julia-next` (W-164) | gates in force 72 of 72; stage gates 9 of 9; 120 s (`logs/w164-julia-next.log`) |
| 2026-11-18 | `unified` 8fccf1e182 (the tag `prototype-2026-11`), TraitWorld `unified` 3e64ede | `run_all.sh julia-unified` (W-164) | gates in force 67 of 72: `n8_callable`, `n20_unmet_lookup`, `n22_declared_assert` fail at the replaced rule's assertion, `n8_callable_box` and `n26_callable_late_method` because the library's head does not load there; stage gates 0 of 9 (the library's head does not load; `gate_deep` fails 5 checks, `kept_own` 4 of 4 callers ended: the rules of D-5 and E-444); 142 s (`logs/w164-julia-unified.log`) |
| 2026-11-18 | `unified` 8fccf1e182 with the tag's library (`LIB=TraitWorld-base`, e11c7cc) | the two gates run with the library | `n26_callable_late_method` fails at the replaced rule (`typeof(nf) <: Callable{Tuple{Int}, Int}` is false there); `n8_callable_box` cannot run (`TraitWorld.ByType` is missing) (`logs/w164-julia-unified-traitworld-base.log`) |
| 2026-11-18 | `next` a5bd871cce | `run_all.sh` with a pattern, as its callers run it: `'m1_*'`, a single name, a name not in force | 11 of 11; 1 of 1; `m3_g2_bit` found in `not-in-force/` and run (it fails); an unknown name runs nothing (`logs/w164-pattern-julia-next.log`) |
| 2026-11-18 | `next` a5bd871cce, TraitWorld 3e64ede | one wrong assertion per rewritten case, the replaced rule's answer (`logs/w164_mutants.sh`) | 9 of 9 fail on the head, as they should (`logs/w164-mutants-julia-next.log`) |
| 2026-11-18 | `w165` 02139b2168 (W-165; the binary reports `02139b2168*`), TraitWorld `unified` 3e64ede; load 3 to 5 of 128 | `run_all.sh wt/w165-julia`, with the two checks flipped | gates in force 72 of 72; stage gates 9 of 9 (`../w165/logs/gates-w165.log`); the two flipped gates fail on `next` a5bd871cce, as they should (`../w165/logs/gates-head-flipped.log`) |
| 2026-11-22 | `next` cf0f039f51 (`julia-next`), TraitWorld `w167` 57879c3 (`LIB=wt/w158g-tw`); load 3.2 to 3.4 of 128 | `run_all.sh julia-next` (W-167): `n36_library_deep` new | gates in force 75 of 75; stage gates 9 of 9 (`../w167/logs/gates-w167.log`); `n36` fails on the freeze's library `unified` 42d60e1, as it should (`../w167/logs/gates-n36-freeze.log`) |

## The gates in force

The M-number in a file name is the milestone or stage whose gate it is. A gate without an entry here says what it
gates in its header comment.

- `m1_late_implement.jl`  — late membership appears only in newer worlds
- `m1_compiled_isa.jl`    — code compiled before the membership answers both
  worlds (isa, subtype, tuple-parameter, typeassert forms; review H3)
- `m1_worlds_minworld.jl` — positive folds carry the entry's `min_world`
  (review M6)
- `m1_typevalue_isa.jl`   — a type value is a member only by an entry for
  `Type{S}`; an entry for `S` answers `S <: X`, never `S isa X` (compiler §4.10)
- `m1_parametric_set.jl`  — `@trait X{P}` and the bare-name membership (member
  of every instance); narrow declarations are narrow (open question 4)
- `m1_open_family_fold.jl` — B1: same-open-family parameter negatives must not
  fold to permanent `Const(false)`; compiled calls agree with runtime truth
- `m1_late_open_stale.jl`  — a set is open from its declaration; opening a
  published type is refused (compiler §4.1, the audit's A5)
- `m1_parametric_member.jl` — M1: parametric `@implement Mem{T} Set{T}` binds
  narrow (pattern/instance tvar sharing), not family-wide
- `m1_union_isa.jl`        — M3: type value `S isa Union{X, ...}` answers
  through union arms; isa ≡ dispatch
- `m1_no_wrappers.jl`      — Core has no attribute wrappers and no `Keyed`; the
  entry carries the receiver; a set's TypeName has a contract slot (C-20 retired)
- `m1_audit_probes.jl`     — the audit's probes P1, P3–P8 as assertions, one
  instance per member, the set's supertype, the world protocol (W-98)
- `m2_*.jl`                — dispatch at sets (W-98's second commit, W-99); among them
  `m2_ambiguity_report.jl` (one warning at the second membership; a set-in-set method
  on both sides suppresses it) and `m2_ambiguity_arity.jl` (the report asks at the
  methods' own arity and names the joint signature: the audit's A7, compiler §5.4),
  `m2_ambiguity_predates.jl` (only the ambiguities a membership creates, E-346) and
  `m2_ambiguity_declared_super.jl` (each method the membership makes applicable asked at the
  member: ties with a method at a closed declared supertype, at `Any`, a superset's, a joint
  method's; no finding through a set the member is not in; W-132, E-347)
- `n2_*.jl`                — intersections `All{X, Y}` (W-107, compiler §4.9), on `unified`
  8a9144928e: `n2_all_probe.jl` (subtyping and the normal form), `n2_all_form.jl` (the
  encoding where the runtime reads names, parameters and wrappers: the review of 2026-11-07, §6),
  `n2_all_dispatch.jl` (intersection, dispatch at an `All` bound), `n2_open_abstract.jl` (a set
  and an abstract type meet as `All{X, T}`: compiler §4.7, §5.3, C-33), `n2_all_rank.jl` (the rank
  of an intersection, §5.2), `n2_set_order_late.jl` (a later set-in-set membership orders two
  methods recorded as ambiguous, §5.2)
- `n3_image_memberships.jl` — memberships in package images (W-108, compiler §9): four packages on
  a fresh depot, both load orders, a call before and after a membership's load, an image built
  without the membership. TraitWorld's tests `override rule` and `module end` are W-108's other gates.
- W-109's gates are TraitWorld's tests `operation results`, `split`, `table`, `declared fields` and
  `classification` (TraitWorld `unified`, `test/core.jl`).
- `f1_facts_sites.jl`, `f2_policy_flags.jl`, `f3_policy_code.jl`, `f4_g2_bit.jl`, `f5_return_type.jl`, `f6_reach_policy.jl`, `f7_membership_edges.jl` — W-100 on branch `w100`: the facts
  inference and its run-time sites (compiler §1), the module and method flags (§2.1, §2.2), one
  CodeInstance per policy and calls between policies (§2.3, §2.4), G2's bit (§3.2), `return_type` (§1.4),
  the policy of the code that reaches a boundary by each way of calling, and a session under the test
  bed (§2.3–§2.5), the flag carried into keyword sorters and positional forwarders (C-43), positive
  memberships in the record and the code's worlds from their entries' (§3.1, §4.8)
- `util.jl`               — shared probes: a function's CodeInstances, the current world, the absence edges a
  CodeInstance holds
- `n33_compiled_as_julia.jl` — W-156 (stub; compiler §2.1, §6.2; traits §7.1, §7.5): an argument is compiled as Julia
  compiles it: a plain member at a static and at a dynamic call per type, the box once at the box, `@nospecialize` at
  the declared set and passed on as a run-time site, `@specialize` Julia's, a module compiled by facts per type; the
  options `dynamic` and `first_seen` refused; no `compiled_for`, `with_dynamic`, `attributed_call`, `keep` in Core, the
  names lowered as ordinary calls. *Catches:* an attribute resolved at a call. *Shown:* it fails on `next` 02139b2168
  (the argument passed on from code compiled once is compiled once there). It replaces `not-in-force/n6_attribute.jl`.
- `n34_closed_invoke_compiled.jl` — W-158, third part (stub; compiler §2.4, §7.6): a trimmed build's verifier takes
  an invoke as resolved only where the program can run it: the code instance it names compiled, or the instance's
  compiled code of the policy the call through `jl_invoke` asks (the trampoline's `jl_invoke_plain` or
  `jl_invoke_facts`, `mi_policy_facts_at`). The build's list is made by hand from a session's code. *Catches:* a
  verifier-clean binary that stops with `MissingCodeError` (the plot's program on 61277571fa). *Shown:* it fails on
  `next` 8b35e4b77c (code of the other policy only, accepted) and on `w158` 0b0924ef96 (code of the policy asked,
  refused: a JLL's `__init__` from its image).
- `n35_trusted_result.jl` — W-158, sixth part (TraitWorld; compiler §7.4, §7.1; traits §9, §7.9, §5.10): compiled
  code never takes a value that its call's type excludes. A function known only as `Callable{A, S}` (an element of a
  `Vector{Callable{A, S}}`) whose result is no `S`, passed on in 20 forms at `Main` (plain code) and in a trait
  module: a call left to dispatch (`all`, `filter`, `findfirst`, `map`, `sum`, a comprehension, a helper), a split's
  fallback and a split's case at a method that does not specialize, a constant and a `Union{}` result, a result two
  levels up, the function in a field, a tuple or a closure, a splat, `Core.invoke`, `@nospecialize`. Each is the
  box's check ("in Callable", its addition for `Nothing`) or the function's own result typed as it is; the box
  checks, the wrapper known only by the signature is checked as the function is, passed as itself it is its own; an
  operation's result at a further argument declared abstract, passed on to code compiled for the member, is
  `typeassert`'s check. *Catches:* a wrong answer (`all` true for `x -> 1`), an `Int`'s bits read as a `Float64`
  (`5.0e-324`), a call read as `Union{}` that returns into `unreachable`. *Shown:* it fails with the rule's checks
  taken out of the session's compiler on `w158` 42657e9dbd (`../w158/m-probes/mutant.jl`: 44 forms, then the stop
  at `unreachable`; `../w158/logs/m6-gate-n35-mutant-42657e9.log`); on `w158` f1d6e51efa the same forms were holes
  (`../w158/m-probes/forms.jl`, the README's sixth part).
- `n36_library_deep.jl` — W-167 (TraitWorld; compiler §3.2, facts §2.2; open issue 254): the library's own code is in
  the deep class, so that no unrelated load ends it. Every hook the runtime or Base calls (at a definition, a module's
  end, an image's load, a package's load: 11 instances) carries the G2 bit, and no instance of the library outside the
  class is on a hook's path, a macro's or a tool's, but `@trait`'s expansion (named, with its reason): the code that
  handles values of any type by its purpose is reached through a run-time site by intent (`_runtime_site`). It runs
  `../w167/lib_static.jl` (QUIET); the flags are read by `../w167/flags.jl`, which checks itself. *Shown:* it fails on
  the freeze's library (`unified` 42d60e1: 10 of 11 hooks outside; `../w167/logs/gates-n36-freeze.log`) and passes
  on `w167` 57879c3 (353 of 362 instances deep).
- `n7_guards.jl` — W-140: a membership invalidates as a method does. A call holds no guard and no cell;
  the membership invalidates the caller whose selection it changes, an older world keeps the old
  answer; a caller matched through the type's own supertypes stays valid; a method at a set defined
  later invalidates no caller at a non-member; the call's own result; the facts mode
- `n8_callable.jl` — W-113, rewritten by W-164 (stub): `Callable{A, S}`'s memberships are entries (compiler
  §4.3, §7.4 "Memberships"; traits §9): every `Function` a member of every instance, whatever its methods; a
  callable type that is no `Function` only by its declaration (`@implement Callable T`, lowering §9); a method's
  definition or deletion begins or ends no membership and ends no code compiled on the answer; the builtins' types
  never members (compiler §4.1); a method at `Callable` takes every function; E-267's question answered from the
  entries in either order. W-165 (compiler §4.6, §4.9, C-147): two methods that differ only in `A` or `S` tie at
  every function (`All{X{A}, X{B}}`, neither more specific, `isambiguous`, a call's `MethodError`, in compiled code
  too); a method at the intersection resolves it and ranks above each; a member of one instance only keeps its
  method; for a set `HP20{N, R}` with the input `N`: disjoint at one name and another `R`, meeting at two names, unmet
  until a member is at both, then the report at the membership, the tie and the earlier caller invalidated.
  *Catches:* membership by methods (`uppercase` no member at `Tuple{Int}`), a method definition that changes an
  answer. *Shown:* it fails on the tag's Julia (`logs/w164-julia-unified.log`), and its wrong assertions fail on
  the head (`logs/w164-mutants-julia-next.log`).
- `n8_callable_box.jl` — W-164 (TraitWorld), W-113's cases that the box holds today (traits §9; compiler §6.3,
  §7.4 "The check at the box"): a plain function boxed, the box refused at the call that passes a function with no
  method at `A`, also at `A` fixed by another argument; the result asserted to `S`, never converted, returned or
  used, the function a constant of the caller, `S` at the method's variable; a box's call outside `A` raises; a
  wrapper checked where it enters, its calls the function's own (GT-24). `w161/d2/gate.jl` holds the rest.
  *Catches:* a converted result, an unchecked box, a wrapper's call asserted to `A`. *Shown:* its wrong assertions
  fail on the head (`logs/w164-mutants-julia-next.log`); on the tag's Julia it cannot run (the tag's library has no
  `TraitWorld.ByType`, the library's head does not load).
- `n9_fully_typed.jl` — W-114: fully typed mode, by a method's meta and a module's option: compiled by
  facts; code with a run-time site (in it or a facts callee) or an abstract result starts with the check,
  fully typed code has none; warn once, enforce at every run, Julia's error without a hook
- `n20_unmet_lookup.jl` — E-331, E-334, C-82 (compiler §4.8, §4.9, §5.4): a match met only at an intersection no
  type is in is dropped from dispatch's lookup, its final cell on the caller; a membership that meets it returns the
  match and the ambiguity. Case (5), rewritten by W-164: a `Callable` component is a set as any, met only by a type
  declared in both (a call method makes no membership); W-165 (C-148): the lookup that drops the match reports no
  ambiguity, at `Callable`, its instance and a bare parametric set, the caller's call is static with the cell
  (`AbstractString`, `Callable`), and the declaration invalidates it. *Catches:* a call method
  that meets `All{AbstractString, Callable}`. *Shown:* it fails on the tag's Julia, and its wrong assertion fails
  on the head.
- `n22_declared_assert.jl` — open issue 171, rewritten by W-164 (stub; traits §4.1, §7.9; compiler §4.1, §6.8,
  §7.1): an operation is an entry of its set's contract (`jl_set_contract_operations`), no method at the set; the
  call at the set is inferred as the entry's declared result, asserted and never converted (a redefined serving
  method raises `TypeError`; the dynamic call returns the member's result); a method's declared result at the set,
  with no entry, declares nothing. The gate writes the entry as the library's `@trait` does. *Catches:* a declared
  result read from a method at the set, a converted result. *Shown:* it fails on the tag's Julia, and its wrong
  assertions fail on the head.
- `n25_image_before_set_method.jl` — W-140: code in a package image, compiled where its callee had no
  method at a trait, is invalidated by a later membership, whether the method came before the image's
  load or after (`../w140/image_then_method.jl`, with the packages `../w140/PlainF`, `PlainG`)
- `n26_callable_late_method.jl` — W-140, rewritten by W-164 (TraitWorld; compiler §7.4, §6.3; traits §9): a method
  defined after code that passes the function at `Callable{A, S}` begins no membership (the method at `Callable` is
  selected before and after; one at `Any` beside it is not taken); it changes the box's test, a fact with its edge
  to the function's dispatch at `A`: the code compiled while there was no method at `A` refuses the function and is
  ended by the method at `A`, not by one at another signature; also with `A` fixed by another argument, and with
  the function a value typed `Any`; a constructor with a bare `Callable` argument leaves another constructor's
  caller in the deep class. *Catches:* a function without the method sent to the method at `Any` (membership by
  methods), a box's test that does not follow a later method. *Shown:* it fails on the tag's Julia with the tag's
  library (`logs/w164-julia-unified-traitworld-base.log`), and its wrong assertions fail on the head.
- `n27_invariant_parameter.jl` — W-140: a membership replays no method that names the set only as an
  invariant parameter (`Vector{X}`); where the set bounds a variable (`Vector{<:X}`) it reaches the caller
- `n28_wide_caller.jl` — W-140: a membership adds no method: a caller at `Any` or at an abstract argument
  and the wide instance of another method stay valid; the caller and the instance at the member's own
  type, and a caller at a union of non-members, follow
- `n31_isa_narrows.jl` — compiler §4.8 (E-373): a test `x isa X` at a set narrows the true branch to the
  set and folds no negative; a result annotation at a trait is inferred as the trait; a membership
  declared later is followed
- `n94_ambiguity_loaded_together.jl` — W-192 FT-5, rule 17: two packages that know nothing of each other, loaded
  together, are reported at the second load: the review's P5 (a method at each one's trait, `Vector{Float64}` in both:
  the runtime's report at the membership's activation) and two methods of a third package's function (the library's
  report, one in a fully typed module); one package alone, and the program that defines the method, report nothing
- `n89_declared_disjoint.jl` — W-192, the review of 2026-12-11, item 1 (TraitWorld; compiler §7.5, §7.6): a closed build
  reads Base's declared signatures in plain code too; a stream whose `write` returns a `UInt` and reaches a place typed
  `IO` is refused by the build's check, named with its call, its result and `write(::IO, ::UInt8)::Int64`; a forwarding
  stream, only wider, is not; both run as plain Julia in the session
- `n90_member_irinterp.jl` — compiler §10.4 (the review's item 2 (a)): a call at a family's type, met as a member only by
  the IR interpreter at a constant, notes its use against the caller's code; the member's failed check ends it, and the
  call raises the check's error; a member whose check passes keeps its constant
- `n91_member_unfilled.jl` — compiler §10.4 (item 2 (b)): an ending of code not yet filled (the placeholder's worlds) is
  applied at its fill, and code ended between its fill and its update stays ended; the order forced with the runtime's
  entry points (`jl_new_codeinst_uninit`, `jl_member_note_use`, `jl_member_queue_drain`, `jl_fill_codeinst`)
- `n92_member_generator.jl` — compiler §10.4 (item 2 (c)): a generator's dispatch at an unchecked member, and code it
  compiles at another, are checked by a hook that reads the method table, after the expansion (whose inference holds its
  lock) and before the code runs; both pass and stay passed
- `n92b_member_generator_yield.jl` — compiler §10.4 (the review of FT-6c's choices, item 1): the hook runs where the task
  holds no runtime lock; a hook that switches tasks, reached in a generator's expansion and in a constant's evaluation,
  neither hangs the process (one thread) nor faults after a migration (two threads); a failed check raises and the
  generated code never runs. Each case in a child process with a timeout. On `next` 5698a45a0c the expansion's cases hang
  and fault; the constant case passes there too (`ft6d/logs/n92b-julia-next-3.log`)
- `n98_member_check_tasks.jl` — compiler §10.4 (a check in progress is the task's; TraitWorld): four tasks on four threads
- `n99_closed_build_names_members.jl` — compiler §7.6 (W-192 FT-S2; the Fable review of 2026-12-11, §4): a plain trimmed build names each member by use whose result it cannot show within an operation's declared result: a stream whose `write` is `Any` is asserted and named ("Trim verify asserted …"), one whose `write` returns a `UInt` is named as disjoint and not asserted (`../fts2/prog/`)
  reach the first use of the same 40 members together; each gets every answer, none reads another's check as a
  recursion. Fails on TraitWorld 2b4243b (3 of 4 tasks raise "reaches … again")
- `n125_base_members_checked.jl` — traits §10.4, §5.10, §4.5 (W-198, open issue 314; TraitWorld): a method at `Base.Equatable`
  called with Base's `Rational` and `Complex` returns plain Julia's result; `../w198/basemembers.jl` over every declared
  membership of Core's, Base's and BaseTraits' sets (read from the runtime) has 0 hook and 0 check failures and reaches every
  entry; a member whose `==` may be `missing` is refused through a trait `<: Base.Equatable`. Fails on `next` fe608c8e02 and on
  TraitWorld `w197` c5445ac (`../w198/logs/gates-next2.log`, `gates-w197b.log`)
- `n126_build_base_members.jl` — traits §10.4; compiler §7.6, §10.4 (W-198; TraitWorld): `../w197/prog/hookstate.jl` as a
  trimmed build, the library from its image: `Rational` members of `Equatable` noted for a check, 0 failed checks. Fails on
  `next` fe608c8e02 (no member checked) and on TraitWorld `w197` c5445ac (11 failed) (`../w198/logs/gates-{next,w197}.log`)
- `n130_box_member_session.jl` — traits §5.10, §7.7; compiler §7.1, §10.4 (stage w316, open issue 316; TraitWorld):
  `../w316/prog/ways.jl` in fresh processes: a member whose check fails raises its `ImplementError` at the first call and
  again where it reaches the operation through an explicit box, a field typed by the trait, a box made in a function of its
  own, a split, and a box made at a type the code does not know; the control, a box at a member whose check passes, returns
  `2` with the code `return 2`. Fails on `next` d5d6167518 (`1.5`, `TypeError`; `../w316/logs/gates-next.log`)
- `n131_box_member_build.jl` — traits §16, §7.7; compiler §7.6 (stage w316; TraitWorld): `../w316/prog/box.jl` as a trimmed
  build, the library from its image: refused, the member and its check's failure named; the control `goodbox.jl` builds and
  prints `2` and `3`. Fails on `next` d5d6167518 (built, the binary prints `1.5`)
- `n132_const_result_asserted.jl` — compiler §7.1 (stage w316; TraitWorld): a box made by `new` alone at a member whose `gsz`
  returns a `Float64`: the call typed within the declared `Int` and raising, where `next` d5d6167518 joined the member's
  const result (`Union{Float64, Int64}`, `1.5`); the control at a passing member, `return 2`
- `n97_rule10_check_signature.jl` — traits §6.8 (rule 10; the review of FT-6c's choices, item 2): a method judged at the
  check signature of its meeting with the declaration: `mapt` bound by `::Type{S}` defines in enforce mode; `conv` returning
  `1` under `::T`, `wrapv` returning `Any[1]` under `::Vector{T}` and a narrowed branch are disjoint; a fault at the kept
  forms reported once
- `n160_pruned_instances_layout.jl` — finding 384, traits §14.1 (stage m384; TraitWorld): where an image leaves out a
  method's instances at a stand-in, the list it keeps has the layout insertion relies on: `../m384`'s programs on small
  packages, each in a process of its own (the shapes of a list, the index's growth, a callee defined again, a list with no
  hashed instance, a second image, two fully typed packages), and the walk over every method. Fails on `next` 4d0484c6b0 in
  all seven (`../m384/logs/n160-next.log`): segmentation faults, wrong values, writing processes that hang (about 6 minutes)
- `n170_bounds_asks_noted.jl` — findings 410 to 414 and 423 (stage ne8b; TraitWorld): what a kept verdict rests on is noted
  where the bounds engine asks it. Reads `src/bounds.jl`: every place that asks the world outside the noting functions is
  named in `../ne8b/asks-allowed.txt`, with its count and its reason. It knows a question by its name. Three controls, each a
  question added to the source, are found in every run. (Seconds)
- `n185_bounds_notes_by_constants.jl` — findings 455, 481, 485 (stage ne9; TraitWorld): the order in which entries are checked changes
  no verdict, a caller's constants included, and a recursive call with a literal passes. Small modules, each checked in several
  orders, in a process with the engine compiled in. Fails at TraitWorld 9a289eb. (A minute, the library's compile)
- `n180_applied_bound_crash.jl` — finding 424, compiler §4.8 (stage m424; TraitWorld): `Foo{HT}` with `Foo{T<:Base.Equatable}`,
  compiled while `HT` is no member, after it implements the trait and after the membership has ended, `../m424/user.jl` in a
  process of its own. Fails on `next` 91711cfeda ("Unreachable reached", signal 4)
- `n181_applied_bound_variants.jl` — findings 424, 441, 443, compiler §4.8, §9 (stage m424; TraitWorld): `../m424`'s tables of
  conditions through "no member, a member, ended, a member again" and in the older world: the shapes of a bound and of an
  application, an `invoke` and a tuple's assertion outside a set, constants that hold a set, and a package image that
  folded a failed application. Fails on `next` 91711cfeda in all but one line (`../m424/logs/n181_applied_bound_variants-next.log`)
- `n182_bounds_bits.jl` — findings 465, 467, compiler §4.8 (stage m424; TraitWorld): the two bits a type keeps about its bounds
  (those of its fields too, since m440), against the declarations, for every reachable type; types named in their own supertype, applied through "no member, a member,
  ended, a member again" (`../m424/bits.jl`)
- `n183_evaluation_asked.jl` — findings 443, 468, compiler §4.8 (stage m424; TraitWorld): an evaluation at compile time that
  asked for a membership is not used: a set hidden in a deep constant, behind a `TypeName`, in a vector
- `n210_field_bound.jl` — finding 440, compiler §4.8 (stage m440; TraitWorld): what a field asks of an open set, the
  application asks, and the field's type rests on no membership: `../m440`'s conditions through "no member, a member, the
  older world, ended, a member again", the messages, the places that make a type with no application, tasks beside a
  declaration. Fails on `next` e3ca681860
- `n211_field_bound_images.jl` — finding 440 (stage m440; TraitWorld): the same with the types and the code in package images,
  the membership before, after, with them or in the session. Fails on `next` e3ca681860, with signal 11 where two images
  hold one type with two layouts
- `n212_field_bound_random.jl` — finding 440 (stage m440; TraitWorld): random declarations and memberships, the expected answer
  computed from them (`../m440/fuzz.jl`). Fails on `next` e3ca681860
- `n215_finalizer_type_state.jl` — finding 511, compiler §4.8 (review of m440): a finalizer that runs while a type's fields
  are made asks a bound as any other code (`../m440-review/fin.jl`). Fails on m440 1730ae0a5e
- `n216_given_equal_type.jl` — finding 512, compiler §4.8 (review of m440; TraitWorld): a parameter given is not asked,
  whichever object it is. Fails on m440 1730ae0a5e, with internal errors of inference
- `n217_declared_type_field.jl` — finding 513, compiler §4.8 (review of m440; TraitWorld): a field with no parameter that names
  the declared type is asked by the declaration. Fails on m440 1730ae0a5e and on `next` e3ca681860
- `n223_absence_through_bounds.jl` — findings 510, 501, 502, 526, 528, compiler §4.8, §5.5 (stage m510; TraitWorld): compiled
  code that rests on "no membership holds" ends with a membership that makes one hold through a family's bound; "it holds" ends
  with the element's membership. Fails on cbae4ae030
- `n224_absence_images.jl` — findings 510, 501, compiler §5.6 (stage m510; TraitWorld): the same with the callers, the family and
  the element's membership in package images, in 9 load orders (`../m510/images.jl`). Fails on cbae4ae030, with signal 4
- `n192_bound_by_parameter.jl` — finding 465, compiler §4.8 (review of m424; TraitWorld): a bound that is another parameter
  asks a set though the type names none; 12 cases, a process each. Fails on `next` 91711cfeda and on m424 751b8964a9
- `n193_shared_type_walk.jl` — finding 467 (review of m424): `Vector{T}` at a type of 2^26 paths, and inference given it, take
  well under a second. Fails on m424 751b8964a9
- `n194_several_bounds.jl` — finding 472, compiler §4.8 (review of m424; TraitWorld): an application with several bounds, one
  of them met without a membership (`D{Nothing,HT}`), follows the membership of the others; each case in a process. Fails on m424
  f428b3f1cd
- `n147_wide_entry_union_guard.jl` — finding 368, compiler §5.5 (stage m368; TraitWorld): a wide cache entry is guarded by every
  method a call under it could take: a set in a union, in a bound, nested, varargs, keywords, type values. Fails on `next` 89d9f2c4a3
- `n196_guard_serves.jl` — findings 368, 478 (stage m368; TraitWorld): a guard turns away no call of its own method; the method
  cache's lock is given back where the entry exists. Fails on `next` 89d9f2c4a3
- `n197_cover_can_end.jl` — findings 368, 479 (stage m368; TraitWorld): a cover that rests on a membership ends with it; a type
  keeps its identity, a fixed variable its value. Fails on `next` 89d9f2c4a3
- `n207_join_reorders.jl` — finding 495, compiler §5.5 (review of m368; TraitWorld): a set that joins a set reorders the methods
  made before. Fails on m368 8a48c036c7
- `n208_type_values_declared.jl` — finding 497, compiler §4.5, §4.9 (review of m368; TraitWorld): `Type`'s parameter and a variable
  fixed twice compare by the declared types. Fails on m368 8a48c036c7
- `n218_exit_waits_and_collects.jl` — finding 515 (review of m391): the exit by a signal waits for a held interrupt, and the
  program collects meanwhile. Fails on m391 c4733c5e97 (58 GB, killed)
- `n231_keywords_and_given_code_images.jl` — findings 452, 456, 483 (stage ne10; TraitWorld): a kept verdict that rests on a call by keyword, on a function given to `map`, on a `==` reached by a value's type: held with nothing changed, refused after a change behind each; a keyword method edited after its module's end (packages: `../ne10/pkgs`)
- `n232_ways_to_run_code.jl` — findings 452, 456, 483, 487, 489 (stage ne10; TraitWorld): the table of ways a frame comes to run code, one checked package per cell (`../ne10/ways.jl`): no cell passes that must be refused, none is refused that must pass
- `n225_wait_passes_errors_on.jl` — finding 531, compiler §10.4 (the merge of m391; its own trait): a task that waits for another's
  check passes on what `yield` throws. Hangs on `next` cbae4ae030
- `n220_world_moves_in_inference.jl` — finding 494, compiler §10.4 (stage m494; TraitWorld): a failing member used in blocks and
  functions while another task defines methods and globals; no use returns what the check refuses. Runs itself with four threads.
  Fails on `next` 0086605708
- `n239_a_verdict_says_whether_it_builds.jl` — finding 567 (move 5, stage 1; TraitWorld): an entry that passes says whether it builds
  ahead, in agreement with the closed check of the whole entry on 31 written ones; an open type is unbacked; `program_report`
  promises a build only where each reached entry passes and builds (`../b5s1/n239.jl`). Its other half, trimmed binaries, is
  n240 (`../b5s1/n240.sh`), run by hand
- `n226_order_as_written.jl` — findings 475 and 476, compiler §5.2 (stage s475; TraitWorld): the order of two methods reads the
  declared supertypes and the supertraits, no type's membership; no circle and no gap over a small universe. Fails on `next`
  2894fa5e8d
- `n227_one_order_everywhere.jl` — findings 477 and 496, compiler §5.2, §5.5 (stage s475; TraitWorld): one answer from dispatch,
  after an insertion and from compiled code. Fails on `next` 2894fa5e8d
- `n244_named_parts.jl` — finding 550, traits §6.3 (stage s550; TraitWorld): a closed type that a method's union names loses its
  calls to another method: said by the package's build, or by the load that brings it about, once; refused under strict mode
  (packages: `../s550/pkgs`). Fails on TraitWorld 0624bcd
- `n245_ties_by_images.jl` — finding 609, traits §12.2, rule 17 (stage s550; TraitWorld): a method that takes only calls that were
  ambiguous is no pirate, from an image, before or after the code compiled with the tie; a second one is said (packages:
  `../s550/pkgs`). Fails on TraitWorld 0624bcd
- `n241_compiler_asks_classed.jl` — findings 572, 573 (stage t561; no package): every place in Julia's compiler that asks whether two types
  meet, by the members of today, is named with a class and a reason in `../t561/asks-allowed.txt`. Fails on `next` 09a15b530a
- `n242_set_where_julia_takes_its_own.jl` — findings 572, 574, 623, compiler §4.8 (stage t561; TraitWorld): a value known by a set where
  Julia takes a type of its own; the types of a tuple, a vararg and a loop at a set, an intersection and a union of sets. Fails on `next` 09a15b530a
- `n243_two_facts_met.jl` — findings 573, 620, compiler §4.8 (stage t561; TraitWorld): two facts about one value met; a union of which one
  type may join an intersection with a set. Fails on `next` 09a15b530a
- `n181_applied_bound_variants.jl` also has, since stage t561, an application at one of two types (finding 627; plain v1.13.2 fails too). Fails on `next` 09a15b530a
- `n224_absence_images.jl` also runs, since stage t561, `../t561/absence.jl` (findings 579, 580), `../t561/review/held.jl` (621) and
  `../t561/review/vcall.jl` (625). Fails on `next` 09a15b530a and, by 621, on 4f9b7114ca
- `n250_functions_handed_on.jl` — findings 545, 630, 631 (stage chk1; TraitWorld; the engine on): a function given to Julia's code at open and at concrete types, to an own and to
  another package's `Callable` (`../chk1/handed.jl`): the right ones pass but for three it names, no wrong one but one it names. Fails on TraitWorld 5987069
- `n251_local_causes.jl` — findings 585, 632 to 634 (stage chk1; TraitWorld; the engine on): the other causes of false refusals and their twins (`../chk1/causes.jl`). Fails on TraitWorld 5987069
- `n252_read_code_images.jl` — finding 545 (stage chk1; TraitWorld; the engine on): Julia's code read at an open value, in packages with images: kept with nothing changed, ended by a later
  method of what was read and by nothing else (packages: `../chk1/pkgs`). Fails on TraitWorld 5987069
- `n253_assumptions.jl` — findings 641, 642 (stage chk1; TraitWorld): `@assume` in packages with images: listed, asserted, asked at the session's members; a later method of an assumed
  function ends nothing; one trimmed program. Fails on TraitWorld 5987069, which has no `@assume`
- `n255_check_ends_its_own_code.jl`: fails on a431829 with `drop_code!`'s condition undone
- `n257_nothing_unsaid.jl` — findings 636, 656, 658, 659 (stage chk1, after its review; TraitWorld; the engine on): a session's first trait is held to its declarations, and no module is
  blamed for another's fault; what undeclared code calls that the bound does not state is named, counted, and carried by the images; a declaration settles a call only where its owner's
  check passed; an assumed function comes in its box (`../chk1/n257.jl`, packages `../chk1/pkgs`). Fails on TraitWorld a431829 (3 of 16 checks right, and it stops at the marks, which that library does not have)
- `n259_number_operations.jl` — findings 666, 678, 690 to 694 (stage ops; TraitWorld; a part with the engine on, `../ops/n259.jl`): what the number sets state holds at Base's members; no operation is a method at a set, and a trait
  under one ends no plain code; a member gets what it lacks at its own type, by the method table, the same as `S` and as `S{V}`; an owner's method wins, and one after `@implement` is refused; nothing is written at a foreign type; an operation at the type in `@trait`; `Comparable`'s members; the plain idioms pass at a bound, `0.5 * x` and `exp` do not. Fails on julia 989ee30f56
- `n260_every_part_settled.jl` — findings 662, 674, 700 to 702 (stage chk2; TraitWorld; the engine on): every part of an argument's type is settled by the contract or by a method that covers it, code given to another
  package's function is read at the `Callable{A, S}` it states, a function known by an intersection with a `Callable` is called (chosen programs of `../chk2/parts.jl`, `given.jl`, `calls.jl`, each wrong one refused, each right one passing and run). Fails on TraitWorld 5e32228
- `n261_stable_verdict.jl` — findings 663, 664, 680, 703 (stage chk2; TraitWorld; the engine on): six later numbers and two collections end no kept verdict of `../chk2/pkgs/VStable` and change no answer of a second check; an entry of a module that passed runs at any
  type and warns nothing (finding 908); a method defined later is settled by its own check; a helper no entry reaches and a method's own mode raise; a module whose check failed warns; a number's owner calls `zero` at it. Fails on TraitWorld 5e32228
- `n263_composition.jl` — findings 711, 712, 716, 725 (stage chk3; TraitWorld; the engine on): fully typed packages that pass alone compose. A method of an operation at a member by a family's declaration is held to the contract where it is
  defined, in both load orders; a right one is no other package's matter; what a package's check named is settled at the types by the consumer's (chosen cases of `../chk3/mine.jl`, `settle.jl` and `../chk2-review/many2.jl`, a session each). Fails on TraitWorld 2c0ffdd
- `n264_a_table_carries_its_schema.jl` — E-972 (stage sch; TraitCSV and TraitTables in the demo environment): a table read by a struct has typed columns, rows and masks, `dropmissing` and `select` type their results from the schema, a program over it is fully typed, and a second schema adds no instance of a loop. Control: the same program without a schema is not fully typed
- `n268_effect.jl` — finding 740 (stage chk4; TraitWorld and julia a7f6a99b7a; `../chk4/effect.jl`): at `Callable{A, Nothing}` the result is dropped, in the box's call, at a `Compiled` value and at a signature a wrapper states, in a plain and in a trait module; at every other result type a wrong result raises; the compiler reads `nothing`. The same lines with and without the engine. Fails on TraitWorld 76fc0f6
- `n269_operation_at_the_type.jl` — finding 754 (stage chk4; TraitWorld; `../chk4/attype.jl`): an operation at the type states its result in the member's type (`tryparse(::Type{Self}, s)::Union{Nothing, Self}`), and every member is held to it: a wrong result refused at `@implement`, at a later method by the owner or another package, at a family's member at its first use; the trait, its box and a union raise; plain code keeps its inference. The same lines with and without the engine. Fails on TraitWorld 76fc0f6
- `n270_a_program_to_give_away.jl` — E-975, finding 741 (stage bin; TraitWorld; `../w135/env_jll` for Libiconv_jll): a bundle of a program that calls a JLL package's library runs after a move, with an empty environment and with a depot and a library path that lead elsewhere; each library it maps is its own or the C library's; no LLVM, no code generator. Control: without `bundle` the program stops where the depot is not found, and the build says what it needs in one line. Fails on TraitWorld 76fc0f6, which has no `bundle`
- `n275_a_struct_without_text.jl` — E-980, finding 758 (stage sc2; TraitWorld; at a real prompt): a build holds a struct as the session does, made by a macro, by `eval` or typed, and made again; what it cannot replay is refused by name. Fails on TraitWorld a36cf95
- `n276_two_prompts_at_once.jl` — E-980, finding 761 (stage sc2; TraitWorld; two real prompts on one history file): each builds its own `main`; an edited line that was not run is not built; uncertain inputs are said or refused. Fails on TraitWorld a36cf95
- `n277_a_verdict_wherever_it_prints.jl` — E-980, finding 799 (stage sc2; TraitWorld): `fully_typed`, `make_library` and `make_executable` give one verdict with the streams files, pipes, a terminal and a type of the session's own. Fails on TraitWorld 22cef41
- `n278_a_call_that_can_only_raise.jl` — E-980, finding 752 (stage sc2; TraitWorld): a call that raises at its types and constants, and could return at others, is refused with what it raises; raises on purpose stay. Fails on TraitWorld 22cef41
- `n279_nested_handed_over.jl` — E-981, finding 759 (stage rec; `../rec/`): by facts a function of Base called in a function handed to the same function is no recursion: twelve nested calls (`map`, `mapreduce`, `filter`, `sum`, `any`, broadcast, `foldl`, `accumulate`, `findall`, a wrapper of one's own, three deep) keep their types, whichever call is inferred first; plain code gives v1.13.2's `Vector`. Fails on julia 308e704cce
- `n280_chains_end.jl` — E-981, finding 759 (stage rec): inference by facts ends in seconds and in few instances on ten chains of growing functions and types and on three trees of them, where taking every other definition for no recursion takes k! inferences
- `n281_verdict_by_order.jl` — E-981, findings 733, 739, 759 (stage rec; TraitWorld): `fully_typed` gives one verdict whatever was asked before, for functions handed over inside functions handed over and for a recursion whose types grow. Fails on julia 308e704cce with TraitWorld 22cef41
- `n282_plain_recursion.jl` — E-981 (stage rec; facts §2): six recursions of plain code have the types v1.13.2 gives them; passes on v1.13.2
- `n283_kept_across_sessions.jl` — E-984, finding 796 (stage keep; TraitWorld; `../kept/cases.jl`): a session's first check loads what an earlier session's checks left for every program; its verdict, after an edit of a package, a method, a membership, a member's method or a method of Base between the two sessions, is the verdict of a check with nothing kept. Fails with the validation of the image's code taken out (`BREAK=edges`)
- `n284_kept_for_every_program.jl` — E-984, finding 796 (stage keep; TraitWorld): two programs with other members, by turns, and an edit between two checks of one session. Fails where reading the program is not noted (`BREAK=reads`, `members`) and where sets of members are compared by their number (`count`)
- `n285_kept_and_replaced.jl` — E-984, finding 796 (stage keep; TraitWorld): a method the build lays over the session's after code was kept, and a session's method more specific than one, end the code they change. Fails with `BREAK=replaced` and with `missing`
- `n286_kept_leaks_nothing.jl` — E-984, finding 796 (stage keep; TraitWorld): no code of the session's names a check's or kept code; no kept code names other code, or is of a function that read the members. Fails with `BREAK=reads`
- `n287_kept_says_the_same.jl` — E-984, findings 796 and 752, 860, 907 (stage keep; TraitWorld): a verdict that rests on kept code has the texts, lines and raising calls of a check from nothing; what hid a recursion whose types grow ends, and is kept for none; a kept verdict that rests on the package being checked waits. Fails with `BREAK=records` and `hidden`
- `n288_conversions.jl` — E-985, finding 776 (stage decl; TraitWorld): `convert` and `Float64(x)` at a number set's bound pass and give the right value; a conversion between two known types that nothing states is refused, a container's by its items, and the message says what to write. Fails on TraitWorld 8a2a157
- `n289_numbers_beside_floats.jl` — E-985 (stage decl; TraitWorld): arithmetic of a `T <: FloatLike` beside a `Float64` gives the wider of the two, at each of Base's floats and at a number of one's own. Fails on TraitWorld 8a2a157
- `n290_containers_and_text.jl` — E-985 (stage decl; TraitWorld): reads of an abstract container give what its contract states; `string`, `isempty`, `length` of a text, `copy`. Fails on TraitWorld 8a2a157
- `n291_io_properties.jl` — E-985, findings 811, 819 (stage decl; TraitWorld): `get(io, :compact, false)` and `haskey(io, :k)` at an `IO` by Base's declaration; a property of another type raises. Fails on TraitWorld 8a2a157
- `n292_own_method_beside_a_declaration.jl` — E-985, finding 883 (stage decl; TraitWorld): a package adds a method at its own type to a function that Julia declares a part of. Fails on TraitWorld 8a2a157
- `n293_compositions.jl` — E-985, findings 886 to 893 (stage decl; TraitWorld): package A is checked over an open type, B adds a type or a method, U calls A at B's type; a wrong program is refused at A or B, in either order, and a right one passes, runs and builds. The review's programs (`../decl-review`). Fails on TraitWorld 5757180
- `n294_the_check_a_module_names.jl` — E-986, findings 902, 908 (stage whole; TraitWorld): a wrong module in `@enforce_fully_typed` is refused; one that passed is settled: it asks nothing when its code runs, in a session and from its image; a method defined in it later that no check reads asks
- `n295_a_parameter_in_no_field.jl` — E-986, finding 903 (stage whole; TraitWorld): a struct's parameter that no field mentions may be `Any` in a declared type (`Table{Any}`); one a field mentions may not. Fails on TraitWorld b3ca75e
- `n296_a_type_printed_while_an_image_is_written.jl` — E-986, finding 904 (stage whole; TraitWorld): `string(typeof(x))` in a checked package is not refused while its image, or a dependent's, is written; a package's own code below Julia's printing still is. Fails on TraitWorld b3ca75e
- `n297_the_ports_are_whole.jl` — E-986 (stage whole; TraitWorld and the ports of the root): `TableCore`, `CSVCore`, `PlotCore` and `Backend` pass the bounds check whole; the 24 assumptions hold. Fails on the ports before the stage; since stage join also TraitArrayTools, 13 of 13, and ODECore with exactly one entry left
- `n302_no_ends_with_a_relation.jl` — E-988, finding 750 (stage ends; `../ends/`; TraitWorld): a call that no method matched, or that the fallback answered, ends once a membership makes a method apply that relates two arguments by a variable (`convert(::Type{T}, ::T)`): the user's `Vector{Dose}` stored in a `Vector{Col}`, eight forms of the user's own, the set in the call's type alone, a method defined twice; what the membership does not touch stays. Fails on julia fcec20aeef
- `n303_no_ends_across_images.jl` — E-988, finding 750 (stage ends; TraitWorld): n302's case where the caller, the membership or both are in package images, in four orders. Fails on julia fcec20aeef
- `n304_failed_check_passes.jl` — E-988, finding 338 (stage ends; TraitWorld): a member whose check failed is checked again once a method is defined or corrected; a failure that nothing mends stays. Fails on TraitWorld f665c26
- `n308_trimmed_members_by_place.jl` — E-989, findings 943 to 948, 955, 970 (stage mem; `../mem/`; TraitWorld): 89 small programs in one trimmed binary, each with a member that only one kind of code makes (a dead store, a constant's depth, a raised value, an atomic store, a global, a task's function, a callback, a tuple in a container); and 259 generated ones, an object made at a type that is not concrete that leaves its frame in one of 37 ways and is read in one of 7 (`../mem/escape.jl`). Each prints what its session prints. Fails on julia 580bb7066a
- `n309_members_not_listed.jl` — E-989, findings 948, 955, 971 (stage mem; `../mem/`; TraitWorld): where a build cannot list a set's members it refuses, in one line that names the set and the place; a member that it missed ends the binary with an error that names the set and says whose fault it is; a program that needs a finished task is refused, and so is every program with a call that no answer resolves, whatever runs its code (8 programs); the check's answer lists the lines that evaluate code as assumptions. Fails on julia 580bb7066a
- `n310_storing_builtins.jl` — E-989, finding 946 (stage mem; plain): each of Julia's builtins is called with a marked value, and one that puts it somewhere has a row in the compiler's table; one in neither list fails. Fails on julia 580bb7066a
- `n311_images_keep_code.jl` — E-990, findings 941, 942 (stage drops; `../drops/`; TraitWorld): code in a package's image that rests on a method its lookup dropped holds at its own load and after packages whose memberships name other types, and answers as new code does once a package brings the method back: 21 forms, five orders of loading. Fails on julia f62ad2edb9 (11 checks)
- `n312_drops_brought_back.jl` — E-990, findings 941, 965, 966 (stage drops; TraitWorld): the same 21 forms in one session: a membership of another type ends nothing, the one that brings the method back is answered. Fails on julia f62ad2edb9 (2 wrong answers, 5 ends for nothing)
- `n313_what_a_drop_records.jl` — E-990, finding 941 (stage drops; TraitWorld): what a lookup records of what it drops, one row for each condition of the rule, where it holds and where it fails. Fails on julia f62ad2edb9 (10 rows)
- `n318_a_prompt_leaves_its_checks.jl` — E-994, finding 980 (stage join; `../join/`; base/sessionstore.jl, TraitWorld): a session at a prompt leaves what its checks compiled, the next prompt and a script take it, and a package without an image costs only itself. Fails on julia c6ebde54d0 (no image left)
- `n319_a_table_laid_over.jl` — E-994, findings 981, 990 (stage join; src/gf.c): a method laid over in a table of its own ends no code of Julia's own table, and still ends code compiled for its table. Fails on julia c6ebde54d0 (2 rows)
- `n322_code_without_a_dispatch.jl` — E-996, finding 1009 (stage edge; `../edge/`; TraitWorld): a caller that takes a branch of an operation's split without a dispatch answers as new code does after a more specific method, a tie, a method replaced or deleted, a membership declared or taken back; one row for each way the code is taken. Fails on julia 569d9b62df (24 of 42 rows)
- `n323_code_without_a_dispatch_in_an_image.jl` — E-996, finding 1009 (stage edge; TraitWorld): the same rows across package images, in both orders of loading. Fails on julia 569d9b62df (25 of 42 rows)
- `n324_a_check_after_an_edit.jl` — E-996, finding 1009 (stage edge; TraitWorld): a program's closed check after an edit is the check of the same program defined at once. Fails on julia 569d9b62df (2 of 16 rows)
- `n325_a_check_rests_on_its_lookups.jl` — E-996 (stage edge; TraitWorld): a program's kept check records every lookup its closed splits were found by, with the member that no method takes. Fails on julia 569d9b62df (7 of 12 rows)
- `n337_load_ends_no_compiler.jl` — E-1003, finding 1015 (stage cycle; `../cycle/`): methods a package writes for arrays of its own end next to none of the compiler's own code (at most 60 pieces of about 7,100), and `return_type_tfunc` holds no more boxes than in v1.13.2. Fails on julia fb7cd8f45d (515 pieces)
- `n338_cycle_by_code.jl` — E-1003, finding 1002 (stage cycle): the members of an inference cycle name each other by their code, so the cycle's code by facts holds where a member's plain code ends, and ends with a member's own code by facts. Fails on julia fb7cd8f45d (2 rows)
- `n339_recursion_not_deep.jl` — E-1003, finding 996 (stage cycle): plain code whose recursion is looked up at no fact does not rest on facts, though the lookup names the match by its method alone. Fails on julia fb7cd8f45d (1 row)
- `n340_cycle_ends_together.jl` — E-1003, finding 1042 (stage cycle): code that used the result of a member of its own inference cycle ends when that member's code ends, in a session and across images. Fails on julia fb7cd8f45d (3 rows) and on v1.13.2 (2 rows)
- `n341_build_from_facts_session.jl` — E-1003, finding 1039 (stage cycle; TraitWorld): a trimmed build from a session under `--compile-by-facts=all`, on a new depot, with a package that calls LAPACK while it loads. Fails on TraitWorld 4e093c2 (signal 11)
- `n342_members_in_constants.jl` — finding 1050 (review of stage mem; `../mem/REVIEW.md`; TraitWorld): what a constant holds is counted wherever the program gets the constant from: a φ-node, a statement's result, a call's constant answer, a task's result. Fails on julia e846fe6e54 (14 of 18)
- `n343_members_of_types_made_at_run_time.jl` — finding 1051 (review of stage mem; TraitWorld): a closure or object made at a type known only when the program runs is a member, or the build refuses. Fails on julia e846fe6e54 (14 of 19)
- `n344_a_missed_member_ends_the_process.jl` — E-1006, findings 1050, 1052, 1054, 1057 (stage memr; TraitWorld): a member that a build missed ends the process with the build's message and the exit code 1, at a set's split, at a `Callable`'s and where a task starts: no handler catches it, no exit hook runs. What an opaque closure captures is counted. Each kind of expression is known to the reading, and an unknown one stops the build with its name. Fails on julia c45688476e.
- `n345_check_and_build_agree_on_made_types.jl` — E-1006, findings 1051, 1053, 1055, 1085, 1087 (stage memr, part B; TraitWorld): the check and the build count the types of an object made at a type known only when the program runs by one rule: both accept (a closure or task for each element, plain loops over `enumerate` and `zip`), or both refuse with the object's type. The image's value of a global counts, also where an `__init__` assigns it. A call that can only raise at a member the code can make does raise where that member comes. Code that a round alone makes, before the members have settled, spoils no set (`settled`, corpus row CF20). Fails on julia 52cd2771f3 (stage sites): 13 of 16 in its first set.
- `n346_load_of_an_interpreter.jl` — E-1004, finding 1044 (stage sites; `../sites/`): REPL's load ends next to none of the compiler's code; inference of `typeinf` at a package's own interpreter reaches the compiler it runs, as REPL's and JET's images rely on; such an interpreter works. Fails on julia c45688476e (1,166 pieces end) and on v1.13.2 (423)
- `n347_site_holds_entries.jl` — E-1004, finding 1048 (stage sites): a call site answers the calls of an entry for `Any`, `Type`, `Function`, `Type{X}` and a tail `Vararg{Any}`, and follows definitions and deletions. Fails on julia c45688476e (the site answers none of them)
- `n363_no_of_an_insertion_ends.jl` — E-1007, finding 1018 (stage late; `../late/`): a method for `Vector{H}` that is defined before `H` joins the set takes the calls that kept code knew by the open set: the set inside a type, a tuple, a union, a `Type{…}`, two levels deep, two sets in a signature, in part covered before; in a session, and over images in every order of loading; both settings. Fails on julia 52cd2771f3 (68 rows; under `all` 4)
- `n364_a_dynamic_call_is_as_v1132s.jl` — E-1007, finding 1060 (stage late): the instructions of a dynamic call that its site answers, over 600 sites, near v1.13.2's; and the ways out of that path answer right: a site whose code ended, an older world, a module that changes its option, the profiler. Fails on julia 52cd2771f3 (316 instructions; v1.13.2 275, bound 292)
- `n373_a_known_type_asks_the_builds_question.jl` — E-1011, findings 1115, 1120 (stage sole; `../sole/`; TraitWorld): at known types a package's check asks what a build asks: `config` and `wide`, which no program can build from, are refused at their own end. Fails on TraitWorld bf7c70a (stage turn)
- `n375_a_result_that_names_a_variable_at_a_member.jl` — E-1011, finding 1117 (stage sole; TraitWorld): `box(x::T)::Box{T} where {T<:Equatable}` at a member with a parameter of its own passes, runs and builds. Fails on TraitWorld bf7c70a
- `n377_a_recursion_meets_itself.jl` — E-1011, finding 1090 (stage sole; TraitWorld): a recursion that passes on a value of an abstract type is read in a few frames, whatever the images hold; two values of one abstract type stay two. Does not end on TraitWorld bf7c70a
- `n379_option_in_base.jl` — E-1013 (stage opt; `../opt/`): `Base.Option{T}`, a value that may be missing, as one type: what it holds, how it compares, sorts and prints, and what it refuses with which words
- `n380_plain_code_is_known_as_before.jl` — E-1013 (stage opt): `==`, `!=`, `isequal` and `ismissing` beside an `Any` are known as before `Option`: it is compared by the fallbacks, with no method of its own beside any other value
- `n381_option_in_typed_code.jl` — E-1013 (stage opt; TraitWorld): fully typed code takes a value out of an `Option`, makes one, compares and orders them, at a known type and where `T` is open; one that forgets the missing value is refused at its own end
- `n382_a_family_joins_equatable.jl` — E-1013, finding 1150 (stage opt; TraitWorld): `@implement Base.Equatable S{T} where {T <: Base.Equatable}`. Overflowed the stack on TraitWorld 4a29fc0
- `n383_a_family_is_final_elsewhere.jl` — E-1013, finding 1155 (stage opt; TraitWorld): a family in one set by its parameter's bound is a final non-member of every other set, so a test for that set folds, with an edge. Fails on julia 6ae09a5637
- `n395_julias_code_is_no_contract.jl` — E-1016, finding 1160 (stage noread; `../noread/`; TraitWorld): a package's check answers a call of Julia's function at an open value by a declaration, a builtin's meaning or the module's own code; another is refused at its line with one thing to write, and passes with it; an `@assume` is asked at run time. In place of `n93`, `n95` and `n376`, whose subject (a pass that rests on Julia's code, and a later package's change of it) is gone. Fails on TraitWorld 4a29fc0
- `n396_what_base_makes_of_items.jl` — E-1016 (stage noread; TraitWorld, and Base's rows): what Base's functions make of a container's items is stated: `collect`, `map`, `sort`, `sum` and others pass and return the type said, at four types each
- `n397_a_passed_package_is_not_the_one_that_raises.jl` — E-1016, findings 1080, 1090 to 1093 (stage noread; TraitWorld): the reviewer's packages (`../engrev/cases/`): the wrong ones are refused at the line at fault, the right ones pass and run. Fails on TraitWorld 4a29fc0
- `n398_a_row_holds_every_method.jl` — E-1016 (stage noread; TraitWorld, and Base's rows): another package's `maximum` or `max` is held to Base's row, the order is asked whoever has a method, and a refusal names the bound that states the call. Fails on julia 6ae09a5637
