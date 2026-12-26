**May the engine be the only check: yes, after repairs 1 and 2 below (findings 1115 and 1116).** The other findings do not hold the deletion back.

Stage `engrev` (E-1010), 2026-12-26. Heads: Julia a15ed941b3, TraitWorld bf7c70a, experiments 2486b4366. Logs are in `logs/`; how to run each program is at the end. "Confirmed" means I ran it and the log shows it. "Read" means I only read the code. "Present check" is the check with the stand-ins, today's default.

## 1. The rule, and its premises

1. Each method of a package is checked once, at its declared types, with each type variable standing for one unknown type under its bound.
2. A call in it is settled if one method covers every type the call can have.
3. A call of a declared function has the declared result.
4. A call at an open value of a function of Julia's that is not declared is answered by reading Julia's code at the bound. The result must be sayable in the variable's terms.
5. A call at known types is settled as soon as one method covers it. Its result is what Julia infers.
6. A type that lacks a method is noted (`lacks`), and is not a refusal.
7. At another checked package's method, the engine reads that method again at the call's types and looks for calls that no method takes.
8. The verdict is kept in the package's image, with the questions it rests on. They are asked again when a later package could change an answer.

Premises that I found written nowhere:

- **P1.** A call at known types that one method covers does not dispatch further inside. False: 1115.
- **P2.** An undeclared function of Julia's behaves at every later type as it was inferred at the bound. False: 1116.
- **P3.** A type variable stands for one concrete type. `traits.md` §14.2 also admits a union of up to four as a declared type. False together: 1118.
- **P4.** A declared membership holds wherever a value of the type is used. False: 1117.

## 2. What shows it wrong, by weight

**1115. A package passes alone, and nothing that uses it builds.** Confirmed. The engine only; the present check refuses the package.

- The program: a `Dict{Symbol,Any}` of settings, `push!(ws, SETTINGS[:width])`, `isequal(true, SETTINGS[:verbose])`. No type variable, one package. The check passes it, and `fully_typed(main)` is false. The trimmed build has 6 errors (`three-config-on.log`; refused in `three-config-off.log`).
- The report says "fully typed" with no note (`probe-anyrep-on.log`).
- Size: of 44 calls of Base at known types, the engine passes 19 that are not typed and do not build (`probe-concrete-on.log`). The present check passes 9 of these too (`probe-concrete-off.log`).
- The same premise across packages: B adds an undeclared result to `Base.count`. A, B and C pass, and the build has 4 errors. The present check refuses C by rule 19 (`three-wide-on.log`, `three-wide-off.log`).
- This is finding 567. It was closed by `builds_ahead(M)`, which only answers when asked in a session. The check itself still says yes.
- **Repair 1: the check refuses an entry where `builds_ahead` says `:fails`.** It says so for both programs (`probe-ahead-on.log`).
  - Of 191 generated programs whose typed caller passes and does not build, it names 181 (`tabulate.txt`).
  - It raised no false alarm: not on the 19 programs there that run right, nor on three user packages and their callers (`probe-ahead2-on.log`, 0.1 to 2.5 s a package).
  - To test first: `builds_ahead` runs in a session today. I did not test it while an image is written.

**1116. A checked package's method of an undeclared function of Base breaks another checked package.** Confirmed. Two programs of one shape; B's method returns something else than Base's functions of that name do:

- `Base.any(f, ::Vector{Cond})::Cond` in B: A, B and C pass, `fully_typed` is true, the build has 0 errors, **and the binary raises** `TypeError: non-boolean (Cond) used in boolean context` (`three-cond2-on.log`). The present check refuses A. `builds_ahead` says "builds".
- `Base.allunique(::Vector{Cond})::Cond` in B: the pass of A no longer holds, and C is refused for it (`three-uniq-on.log`). This is the case the promise excludes: a fully typed package changed another's standing. The fault is B's; the message says that A's pass no longer holds.
- **Repair 2: refuse B.** The typed surface declares the results of Base's predicates (`any`, `all`, `allunique`, `in`, `isempty` and the like: `Bool`), as it already does for 32 functions. The mechanism is there: the same mistake in `isempty`, `isless`, `==` or `hash` is refused in B, with "isempty: result: returns Cond, outside the declared Bool". For `in`, `any` and `allunique` it passes (`probe-declared-on.log`). Until a function is declared, `settled_at!` should also ask whether a branch still gets a `Bool`.
- To test first: which packages of the ports return something else from these functions.

**1117. A trait's membership fails at a type with a parameter, because another package has a function bounded by the trait.** Confirmed, both checks. The fault is in `declared.jl`, not in the engine.

- A: `box(x::T)::Box{T} where {T<:Base.Equatable}`. B: `@implement Base.Equatable Tagged{E} where {E}`. C calls `box(Tagged(1, 2.5))`. All pass; every run raises `ImplementError`; the build has 8 errors (`three-member-on.log`, `three-member-off.log`).
- One such function in a session breaks every function bounded by `Equatable` at that type, in packages that never mention A (`probe-member2-on.log`, D5 to D9).
- The cause: `_declared_set_problems` (`declared.jl:1260`) compares the inferred `Box{Tagged{Float64}}` with the declared `Box{T}` while `T` is still free. It says the same of `Int` (`probe-member3-on.log`).
- The repair is that line: bind `T` to the member, as `_member_for_set` does for the arguments. Done in one process only, the calls run right (same log, last part).
- `builds_ahead` says "passes and builds" of C here, against the build. So repair 1 does not cover it.
- Open question, from reading: why does the check of `Equatable` ask the functions of unrelated packages at all? Its contract could be Base's own signatures only.

**1118. A column with missing values.** Confirmed, both checks. `Vector{Union{Missing,Float64}}` given to a passed function of `Vector{T}`: "fully typed: true", the build has 0 errors, and the run raises `convert(Float64, ::Missing)` (`three-cell3-on.log`, `three-cell3-off.log`). In the random programs, results are wrong at `Union{Int,String}` and nowhere else outside 1117 (`gen-on/`, 922 groups). It needs a decision: either a variable is never a union, or the check also asks at the union. It matters for the CSV session.

**1119. A forgotten bound is a note, and an untyped program finds out at run time.** Confirmed.

- `best(v::Vector{T}) where {T}` that sorts passes, with "1 call lacks a method at some type".
- A typed caller at a type without `isless` is refused, and well: "`best` calls `isless(::Player, ::Player)`" (`three-rank-on.log`).
- An untyped program gets "fully typed: true", a build with 0 errors, and a `MethodError` (`three-rank2-on.log`). The present check refuses A, for an unrelated reason.
- The note lists 17 calls, and does not say "write `T <: Comparable`" (`probe-lacks-on.log`).
- Repair: `fully_typed` and the build ask the `lacks` of each entry at the program's types.

**1120. The same missing method gets two verdicts.** Confirmed, both checks. `sort([Q(1), Q(2)])` written directly passes and raises. Through another package's function it is refused (`probe-direct-on.log`, D1 to D3). Of 17 direct calls, 14 pass and raise (`probe-vecless-on.log`). Findings 362 and 729 decided this for direct calls; `settled_at!` contradicts them. I would ask Julia's methods the same question.

**1121. An undefined name passes** as an argument of `push!(v, zz)` with `T` open. Confirmed, both checks (`probe-undef-on.log`, U2). Where the engine does refuse, it says "left to dispatch: convert(Int, Any)" and does not name `zz`.

No hole found in edits and in answers across packages: deleted, added again and more specific methods, refused edits, changed structs and constants, packages that extend each other (`probe-edits-on.log`, `probe-edits2-on.log`). The code of the kept verdict fails closed where I read it.

## 3. Too coarse?

- **Three user packages** (a heap, a parser, fixed-point numbers with intervals): the engine refuses all three at first. After one round of edits (4, 1 and 5 edits) all pass and run right. The present check passes none, before or after (`probe-user2-on.log`, `probe-user2-off.log`).
- **427 one-line bodies** (`tabulate.txt`): the engine passes 313, and none runs wrong except 13 at a union (1118). It refuses 114, of which 108 run right. The present check passes 256 and refuses 171, of which 163 run right.
- **What a user meets first** is `x < y`, `<=`, `min` and `max` at `T <: Comparable`. The message is "not yet: Julia's undeclared typeof(<) at an open value, its result at the bound Any". It should say "write `isless(x, y)`"; better, the surface declares `<` at `Comparable` (**1122**).
- One cause can give 40 lines (`something(findnext(…), n)`).

## 4. What is lost with the present check

- **Bodies the present check passes and the engine refuses: 25.** All run right, so the engine is wrong in all 25: `string(x)::String`, `something(u, x)`, `maximum(v)`, `only([x])`, `v == v` at `Equatable` and the like (**1123**). Declarations in the surface repair most.
- **Bodies the engine passes and the present check refuses: 82.** All run right, but for 3 at a union. The engine is right.
- **The real loss is 1115 and 1116.** I replaced inferred answers of Base by other methods in 1,371 finished rows (`compare.txt`): 498 programs are wrong or do not build while their typed caller passes the engine.
  - For 155 of these the present check refuses the caller; for 213 it refuses A.
  - The rest it passes too, or it has no matching row.
  - Where repair 1 was asked (about 500 rows), it names all but 10 of 191 that do not build, and 168 of 284 that raise. The other 116 raise at run time: 50 a `TypeError` (repair 2's kind), 66 a `MethodError` (1120's kind).
  - These methods are adversarial. The counts compare the two checks; they are no rate for real packages.

## 5. Where check, build and `--compile-by-facts=all` disagree on "settled"

- The check passes and the build refuses: 1115, 1117.
- The check and the build pass and the run raises: 1116, 1118, 1119.
- In the 44 calls of `probe-concrete-on.log`, `fully_typed` and the build's question agree on every one. So one question asked in both places closes the first gap.
- I did not run my programs under `all`.

## 6. Simplifications (proposed, not built)

1. **A different shape: open calls are answered by declarations only; calls at known types by the build's own question.** The engine then does not read Julia's code at open values.
   - Takes about 1,000 to 1,300 lines (3881 to 4740, and parts of 2422 to 2900).
   - Loses today 136 of 313 passes (`table-on-noread/`). They name 54 functions, `getindex`, `sort`, `==`, `T[…]`, `get`, `first`, `pop!` among them.
   - It makes P2 a stated rule, and moves the work to the typed surface, which is planned anyway.
   - Test first: declare the 20 most frequent, run the table and one port again. It is worth it if fewer than about 20 passes stay lost.
2. **Keep the verdict as Julia keeps code:** one code instance per entry whose edges are the questions (as in 1012), so that Julia invalidates it. Takes most of 6083 to 6860, about 700 lines. Test first: `probe-edits` and `probe-edits2`.
3. **One question at a call of known types** in place of `settled_at!`, `none_takes!` and `lacks`: the closed check, which already knows dispatch and missing methods. It follows from repair 1. Test first: 1119's and 1120's programs.
4. **Drop `read_again!`** (about 110 lines): check the entry again instead. Test first: the load time of 1026's case.
5. **The tripwire as a control in the gates,** not in every check (about 170 lines, and its marks).

## 7. 1083 and 1080

- **1083 is no fault.** `trip_holds` infers `Any`. Julia narrows the value to `Bool` after the branch, because a branch raises on anything else (`probe-f1083-on.log`). Repair: declare `trip_holds(…)::Bool`.
- **1080:** `check_fully_typed(M)` should show, per entry: the verdict, each fault in the method's own words, what it rests on, which bound would remove a `lacks`, the assumptions, and what `builds_ahead` says. After a refused and withdrawn edit, `check_bounds(M)` still counts the withdrawn method ("refused 1 of 3 methods") while `passed(M)` is true (`probe-edits2-on.log`) (**1124**).

## 8. Proposed gates

- **n373:** `config` and `wide` are refused by the check.
- **n374:** `cond2` and `uniq`: B is refused, A and C are not.
- **n375:** `member` runs and builds.
- **n376:** `rank2` is not called fully typed.

## 9. What I did not look at

- The ports and the library's own packages under the engine; load and check time.
- `--compile-by-facts=all` on my programs; 1055 (stage `memr`).
- Keyword and generated methods; extension modules, except as edits in a session.
- The table of builtins (5067 to 5640), and most of 3480 to 5067: read in part only.
- Whether repair 1 works while an image is written.
- The replacement experiment is not complete: I stopped the present check's side (2,530 rows) and the `builds_ahead` side (about 500 rows) before their ends.

## Running

- `cases/`: real packages; `[ENGINE=off] bash one.sh <case>`. `probes/`: sessions; `[ENGINES=on] probes/run.sh <name>`.
- `gen.jl` with `run.sh`: random groups. `table.sh`: the 427 bodies. `override.sh`: the replaced answers of Base.
- `python3 tabulate.py` and `python3 compare.py` make `tabulate.txt` and `compare.txt`.
- `VARIANT=noread` replaces `read_call` in the process only; the library is unchanged.
