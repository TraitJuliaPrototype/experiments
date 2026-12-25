# The architecture review: my suspects, before reading the main session's

Written after `CLAUDE.md`, `goals.md`, `design.md`, the dossier (E-991), the references' sections on sets, memberships, the split, the closed build and the member hook, the plan of the fully typed packages, the READMEs of `keep`, `mem`, `whole` and `drops`, and the code named below. Not yet read: the plan of 2026-12-24, the session notes, the findings list, `alternatives.md`, `lessons.md`.

Heads read: julia `next` f62ad2edb9 (`wt/ends-julia`), TraitWorld 1a8859d, plain v1.13.2 (`julia-vanilla`).

Each suspect: the part, why I doubt its shape, the fact that would settle it. "Code:" means I read it there.

## The one thought behind most of them

The prototype holds two generations of one idea.
- **Instantiate and see:** a thing is judged at the concrete types that reach it. The present package check (stand-ins, narrowing), the closed check's rounds, the member check at first use, verdicts at the instances a session compiled.
- **Declare and check at the bound:** a thing is judged once, at its declaration. Declared signatures, the bounds engine, the rule that holds a method to the declaration where it is defined.

The owner decided for the second ("fully typed is a property of the package", "the check at the bound stays"). Most of the lines, and most of the findings, are in the machinery of the first. Suspects 1 to 5 ask, part by part, what of the first generation the second makes unnecessary.

## The prototype

**S1. The member check at first use** (the hook, its queue, waits and leases, reach bits, the flag `MEMBER_ENDED`; about 2,300 lines in Julia by the dossier's count; 47 findings).
- Why: a member of a family or of an abstract type is checked per concrete type when it is first used, as C++ instantiates a template. Rust checks `impl<T: B> Tr for S<T>` once, at the bound. The mechanism runs Julia code from the edge of inference, so it needs a queue, a bound on that queue, waiting threads, ended code in every world, and a lookup at each dispatch miss before the lookup that serves the call (code: `gf.c`:11050, 10497; `abstractinterpretation.jl`:81, 2104).
- What I think it buys: an `ImplementError` at first use instead of a `TypeError` or `MethodError` at the operation. Soundness seems not to rest on it: an operation's result is asserted where it returns, and what is not checked is marked `trusted` (code: `abstractinterpretation.jl`:1960 to 1997, 2366 to 2374).
- Settles it: (a) the gates and the library's tests with the hook set to a function that passes: which fail other than those that expect the error at first use? (b) how many families and abstract members of BaseTraits and the ports pass a check at their bound by the engine as it is.

**S2. The closed build's rounds** (2,125 lines; `closed_build_reinfer!`, `closed_invalidate_callers!`).
- Why: when any set gains a member, every instance that met an operation's call at any set ends, with its callers, and is inferred again (code: `abstractinterpretation.jl`:1830 to 1846; `typeinfer.jl`:2519 to 2543). Yet the type of such a call is the declared result, whatever the members are (code: `abstractinterpretation.jl`:1995 to 1998). Only the split's code depends on the members.
- So the count of members could be a worklist that only grows, with the split laid once at the end, as Rust's collector adds a vtable at each coercion and never visits a caller again.
- Settles it: of the instances noted for a round, how many were noted at a call with a declared result, and how many at a call whose result is the join of the branches (`closed_member_split`). And what a branch inlined in the caller gains over a branch laid late.

**S3. Two engines for one question in the library** (the present check with stand-ins, 6,127 lines; the bounds engine, 6,689 lines, off by default).
- Why: both exist, the engine is right where they differ (T-203 to T-215), and the stand-ins are again "instantiate and see" with made-up types.
- Settles it: the list of what the engine still lacks before it can be the only one; whether any rule needs the present check for good.

**S4. Five readers of "is this fully typed"**: the verifier over the code, the effect bits `nortsite` and `nodyncall`, the G2 bit, the record of calls (1,885 lines, status Planned, read by no verdict, compared in a shadow log), the package's verdict.
- Why: one fact with five computations can disagree five ways. The record is written in every check and decides nothing.
- Settles it: the shadow log's count of disagreements over the corpus. If none: one of the two goes.

**S5. The check, then the build, in two processes; the build checks the packages again** (37.7 of 63.4 s for 16 modules).
- Why: a verdict kept in an image is computed again by the process that loads the image.
- Settles it: what the build's process needs that the session's check did not leave behind.

**S6. Two records for one negative** (the absence edge; the walk that replays methods at the member).
- Why: the reference says both "a call's selection records the absences of what its lookup dropped" and "a call's selection needs no absence edge" (compiler §5.6). The walk is the largest function added (406 lines) and has a case for each shape a set can stand in. In `drops`' random test memberships end 69,593 codes whose lookup is unchanged against 2,459 whose lookup changed, and 35 answers stay stale: it is too coarse and has holes at once.
- And the rule "a negative is recorded, or it is not folded" is kept by each caller in inference, one by one (seven forms).
- Settles it: the random test with the walk's invalidation off (`jl_set_membership_walk_invalidates(0)`): do the absence edges alone leave stale answers, and how many? And the reverse. If one alone is complete, the other is weight.

**S7. Sets in subtyping in every shape** (sets 3,535 + memberships 3,960 + order and invalidation 3,139 + absences 1,401 lines: 43 % of the diff, 102 findings).
- Why: a set may stand as an invariant parameter, a lower bound, in `All{…}`, as a member of a set; a member may be a family, an abstract type, a set, `Type{S}`. Each shape has its case in the walk, the absences and the final cells. Rust and Swift admit a trait only as a bound or as an explicit existential.
- Settles it: a census of the library and the ports: memberships by the member's shape, and method signatures by where a set stands. If a few shapes carry nearly all, a rule that admits only those would delete the cases of the rest.

**S8. A membership is an entry, a method of `Core.implements`, a row of two indices and a pair in the image.** "Memberships put in force" is 0.13 s of a session's 0.82 s image load, as much as all methods.
- Settles it: how many memberships a load of the five packages activates, how many walks run, and where the 0.13 s is.

**S9. One code instance per policy, and one cache per owner.** Plain, facts, `:plain_rt`, a check's owner, the build's Base: one method instance can be inferred in five dialects. For fully typed code "inference by facts is plain inference" (design §2.3), and still it is two instances.
- Settles it: in the target session, the instances that hold code of both policies, and how many of those pairs have equal results and edges.

**S10. Two shapes of a split.** A session splits over the first four candidates and then a table; a build splits over all, with no table. A session's split infers the call once per candidate.
- Why: with S2's late split a build could fill the session's table ahead: one mechanism.
- Settles it: E-443's 5.56 ns against 9.14 ns is the whole gain of the four branches; what they cost in inference per call site is not measured.

**S11. What an image holds.** The session compiles 23 or 24 instances of the packages' code though they are precompiled, and "being fully typed does not by itself save a user any compilation" (`whole`).
- Settles it: the cause of each of the 24.

## Julia proper

**J1. The prompt's display is compiled per type of result.** `__repl_entry_display(val)`, `display(d, x)`, `display(d, mime, x)`, `show_limited`, `show_repl` each specialize on the value (code: `stdlib/REPL/src/REPL.jl`:537 to 606, vanilla). An input that only defines a function costs 0.05 s on both arms; a second definition of the same function 0.003 s (`D/logs/session-next.log`). About 17 of the session's 24 inputs show a new type.
- Settles it: `--trace-compile` of one such input on vanilla; the same with the chain marked `@nospecialize`.

**J2. About 10 ms of LLVM per compiled instance, small ones too** (1.84 s for 183 instances on the prototype).
- Settles it: N trivial functions compiled one at a time against one batch, on vanilla. If the cost is per compile request and not per line of code, batching is the lever.

**J3. The 0.88 s of LLVM in the first check.** The dossier infers that it is the check's own code. No list exists.
- Settles it: `--trace-compile` over `dossier/check.jl`.

**J4. The compiler is compiled per interpreter type.** The engine's `BoundsInterp`, like every external interpreter, compiles its own copy of what it uses of inference.
- Settles it: how much of the engine's precompile time and image is inference's code at `BoundsInterp`.

**J5. An answer of inference depends on the frames above the question** (`LimitedAccuracy`; issue 45388). `keep` builds an index to find it afterwards.
- Why: a limit that depends only on the method and the call's types would make every answer cacheable, and the index unnecessary.
- Settles it: whether the prototype's rule "recursion by definitions" (164 lines) removes upstream's 63516, and what a limit by the type's size alone would cost in frames.

**J6. A load validates every edge again in every session.** 61 to 65 % of a load is restore, validation and putting methods in force, on both arms.
- Why: I expect that this was looked at; I list it to read the alternatives against it.

## What I do not suspect

- The facts rule and the argument of `design.md` §2.1 to §2.3. It is small in code (1,579 lines) and carries G-1.
- Declared results at operations. They are what makes S2 possible.
- The absence edge as a lookup of `implements` with no match: it reuses the method table's own invalidation.
