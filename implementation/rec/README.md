# rec: a nested call is no recursion, and a verdict depends on no order (E-981)

**Builds.** Needs both together: julia branch `rec` (on `next` 42bb66d562; two commits, `inference: …`) and TraitWorld branch `rec` (on `unified` b3ca75e). Findings 759, 733, 739. Every log's first line names its builds. The heads moved during the stage. Between julia 35d66f6044 on base 308e704cce and the final fcec20aeef on base 42bb66d562 only `base/declared.jl` differs. "Before" is the base julia with its `unified`.

**The registry's question (E-981).** In code by facts and in closed builds: do inferred types, and the verdict of `fully_typed`, depend on what was inferred before, and is `map(x -> map(g, x), xs)` taken for a recursion? Baseline: v1.13.2 and julia 308e704cce. What would change the design: that nested calls cannot be told from recursions without a list of functions, without changing plain code, or without inference that does not end.

# What was wrong

Two things, and the second hides the first.

1. **The key.** `map` calls the handed-over closure, which calls `map` again with another function. Inference sees `map` inside `map` with larger types, takes it for a recursion that may not end, and widens the call. The element type is lost. The key is upstream's: the method, not the function handed over.
2. **The cache.** Code between the recursion's frame and the widened call is not cached. But where the inner call was asked first, its code is there, inference does not go into it, and nothing is widened. So the answer depends on what was asked before (finding 733).

`total(vs) = sum(map(v -> sum(s(v)), vs))` of the plan: refused in a fresh session, passed after `fully_typed(center, …)`, refused after `code_typed` or a call of `center` (`logs/surf.log`, base).

# The rules

## Half 1: a call is a recursion of a frame only where it holds what the frame holds

`Compiler/src/abstractinterpretation.jl`, beside `edge_matches_sv`. A call that Julia would widen passes over a frame of its method, and is judged by the next one above, where all of this holds:

- **its types lack a definition that the frame's types are made of** (a `TypeName`, at any depth: a closure, a function, a wrapper, a struct). `map(g, x)` inside `map(x -> map(g, x), xs)` lacks the outer closure. `f(x -> g(x))` inside `f(g)` holds `g`; `f(Generator(b, itr))` inside `f(itr)` holds `itr`'s; a tuple that grows holds the shorter one's parts. These stay recursions.
- **the build is closed, or a frame between the two is by facts.** A recursion of plain frames alone is judged as v1.13.2 judges it.
- **the frames and the call are at concrete types** (`Type` and `DataType` count: a type handed over that Julia does not specialize on).
- **the method does not call itself.** A direct self-call is a recursion whatever it hands on.
- **it passed over fewer than three frames.**

Why it ends: a program has finitely many definitions. A chain without end repeats one, and there the call holds what an earlier frame holds. The bound of three is for time, not for termination: without it a function that hands itself on with k closures is inferred in each order of them.

No function is named in the rule.

## Half 2: a question is asked again from nothing where kept code hid a recursion from it

The library keeps one check between questions (`_CHECKS_KEPT`), and a build starts from nothing. The two answers differ only where kept code hid a call that inference would have widened below the question's own frames. After a question that used kept code, the library looks for exactly that (`_recursion_grows` in `src/fullytyped.jl`): a call in kept code whose nearest frame of the same method, by the compiler's own rule, is one the question made, and whose types that frame would have widened. Then the question is asked again in an empty check of its own. The kept check keeps what it had before, and nothing of that question.

- The compiler notes the frames that got no code of their own (`ClosedCheck.uncached`): those at a call's constants, and those below a widened call. Without them the test missed a case (gate n281).
- The frame that an inference began with is judged as no recursion by upstream's rule (it has no parent). In another question the same frame has one. The test counts it as the question's own.

**In a session, half 2 is not solved.** The session's own inference has one cache and v1.13.2's rules for it. Where types grow without a bound, the session's types still depend on the order, as in v1.13.2 (below).

## In the library, two small ones that follow

- The errors' printer (`src/build_errors.jl`, `_built_show`, `_built_type`) called itself at `IOContext{T}` from `T`: a recursion whose stream grows. It now starts with an `IOContext`.
- The report's walk of the session's records stopped at 400 records. On a recursion without end it followed the chain that far, at ever larger types. It now stops where a recursion grows, and says that it did.

# What holds, against each criterion

| | Criterion | Result | Log |
|---|---|---|---|
| a | One verdict for `total` in each order | **Holds.** Passes in all four sessions (nothing before; `fully_typed`, `code_typed` or a call of `center` before). Before: refused in three of the four | `surf.log` |
| a | Random orders, 30 of them, over 400 entries of the ports and 30 of comp | **Holds for types and verdicts**: 0 of 10,561 instances in the session and 0 of 12,041 in the check have another type by order. One instance of the ports' session differs in one effect bit, before and after (below). comp: 0 (before: 20, in one effect bit) | `orders-many.log` |
| a | Five functions whose types grow, 27 queries, each first and after each other | **Verdicts hold**: 0 of 27 depend on the order. **A session's types do not**: 6 of 27 depend on it, as before. Plain v1.13.2: 2 | `grows.log` |
| b | 36 nested calls: `map`, `mapreduce`, `filter`, `sum`, `any`, broadcast, `findall`, `accumulate`, `sort` … up to four deep | **Holds.** 0 wide, 0 by order, for types and for verdicts. Before: 12 wide and 11 by order in types, 5 and 3 in verdicts | `hof.log` |
| c | Plain code | **Holds.** 0 types differ between base and stage: 58,217 plain instances of Base's image, 103,907 with the standard library, 75,341 with comp, 87,619 with the ports. comp: 20 instances of `print`, `show`, `string` have one effect bit better (below). The twin of each random program, all plain: 0 of 4332 types differ from the base, 0 of 3944 from v1.13.2, and as many depend on the order | `plain.log`, `rand.log` |
| d | Inference time over the ports | **Holds.** Inference is within the noise; a question of `fully_typed` costs about 6 ms more (2 to 3 % over the ports, 7 % over comp) | `time.log`, `fresh.log` |
| e | Chains end | **Holds** for every chain tried. In a build's check, six of them did not end in 120 s before; the slowest now takes 14 s | `chains.log`, `chains-verdict.log` |

In `plain.log` one row counts as "compiler TYPE differs". It is a closure of the compiler whose number moved, not a type.

## Mixed programs: 64 of 4425 types differ from the base

`rand.log`, by `randkind.jl`: 271 random programs of functions by facts, plain ones and `:facts_boundary` ones that call each other. No wrong and no stale value in either arm.

- **56 are narrower** on the stage, in 14 programs. This is the rule's aim: a call that was widened is not. 26 of the 56 are plain functions: they call functions by facts whose types are now known.
- **8 are wider**, in two programs (4 and 253): four by facts, four plain. Program 4 is traced (253, two types, is not). There the base limits a call at Base's `foldl_impl`, taken for a recursion. That cut the call graph before it reached the program's own mutual recursion on growing tuples. The stage goes on, reaches it, and Julia's own limit falls there, on `Any`. The recursion is real; the base's answer was luck.
- **More types depend on the order**: 252 of about 8,100 instances, before 142. Fewer in 6 programs, more in 10. The likely cause: more of the program is inferred, so more of its real recursions are met, and in a session those depend on the order as in v1.13.2.
- No variant of the rule tried removes the wider ones (table below).

## The time

By turns against the base, nothing else in the job, on a node that others load fully (load 99). `time.log`, `fresh.log`.

| What | Before | Stage | |
|---|---|---|---|
| Inference of the ports' instances, by facts in a session (three runs) | 4.27, 4.14, 3.94 s | 4.30, 4.34, 4.19 s | +4 % of the mean, the spread of one arm is 8 % |
| The same in a build's check | 6.55, 6.61, 6.37 s | 6.24, 6.40, 6.14 s | −4 % |
| `fully_typed` at 100 entries of the ports, an empty check for each | 23.4, 23.0, 22.7 s | 23.1, 22.0, 22.5 s | −2 % |
| The same with the kept check, order 1 | 11.4, 12.3, 12.0 s | 12.6, 12.6, 11.8 s | +3 % |
| The same, order 2 | 12.7, 13.3, 12.7 s | 13.3, 13.5, 12.9 s | +2 % |
| comp, 30 entries, kept, both orders | 1.87 to 2.08 s | 2.02 to 2.34 s | +7 % (5 ms a question) |
| ODECore's first package check in a session (two runs) | 17.8, 17.6 s | 17.5, 17.4 s | none; `first-ode-*.log` |

- **The cost that is left is the test after a question,** `_recursion_grows`: the median question takes 50 ms against 44 ms. It is repeated work, not the rule's: it reads the edges of the kept code again at each question. An index of the kept code's calls, kept with the code, would remove most of it. Not built.
- No question of these was asked again from nothing. No report with the kept check differs from the empty check's, in either arm.
- The test's own code took 0.35 s to compile at a session's first question with kept code. It is now in the library's image: such a first question takes 0.04 s in both arms.
- An earlier form of half 2 took 15.8 to 16.8 s for the 100 entries, against 9 to 13 s: it was too coarse and asked questions again without need.

# The variants tried

Tried on the stage's sources in a session's compiler (`patch.jl`), before the final build. Their logs' first lines name the heads.

| Variant | What it showed | Log |
|---|---|---|
| The key as the plan wrote it: the function handed over is part of the key | A chain of continuations (`f(x -> g(x))`) is new at each step, so it does not end by the rule; a wrapper or a struct of one's own is missed | `chains-key1.log`, `hof-key1.log` |
| At most 0, 1, 2, 3 frames passed over | 3 is the least that gives "four deep, map" its type. In the compiler's own check, trees of held functions took 39 s at four branches with an earlier form of the rule, 6.2 s with 0 | `hof-pass0.log` to `hof-pass3.log`, `closed-1.log` |
| A direct self-call may pass over frames too | No case of `hof` or of the ports needs it, and it is what made held trees slow | `closed-1.log`, `closed-S.log`, `hof-patchS.log`, `orders-limS.log` |
| Frames at any types, not only concrete ones | One chain through a helper took 29 s, against 9 s; with a second relaxation another took 67 s, against 7 s | `closed-R.log`, `closed-R2.log`, `closed-final.log` |
| Any of these on the mixed random programs | None removes the wider types of program 4 | `rand-F.log`, `rand-P1.log`, `rand-S.log` |

For half 2, three earlier forms were too coarse. They dropped the kept check wherever kept code held a limited call, or any call of a method in a cycle. They asked 11 of 100 questions again, and cost twice the base's time. The form kept follows the compiler's nearest-frame rule.

# What the rules do not cover

- **A session's types where types grow without a bound** depend on the order, by facts as in plain code (`grows.log`). There the call is a real recursion of the same definitions. `fully_typed` and builds do not depend on it.
- **A frame at types that are not concrete** is judged by Julia's rule. In the ports' check that leaves 42 limited calls of the library and the ports: `getproperty` (31, there the two types differ only in how they are written) and `setproperty!` (8) of a trait's value, and `DualJacobian` (3) (`limits-ports.log`).
- **Five and more nested calls of one function** in one another may be widened: the bound is three frames.
- **Trees through a helper** (`thru`, `chains.jl`) take longer in a build's check: 9.1 s against 6.2 s at six branches, of which 5.9 s is the session's start (`closed-final.log`). By `fully_typed`: 6.8 s against 3.4 s at six, 1.1 s against 2.8 s at four (`chains-verdict.log`).
- **Half 2 is the library's**, for the programs' check. A package's check begins at the package's entries and keeps no other question's code.

# For stage `keep`

- After a question that used code kept from another session, call `_recursion_grows(keep, held, world)`, with that code counted as `held`. Where it says yes, ask again in a check that reads no kept code.
- Do not keep the code of a question that was asked again.
- Keep the edges of the frames without code (`ClosedCheck.uncached`, `_FRAMES_KEPT`) with the kept code. Without them the test misses a hidden recursion.

# Choices, marked mine

1. The definitions of all types count, not only functions: a wrapper or struct of one's own is told apart too, and the rule needs no list.
2. At most three frames are passed over.
3. Only at concrete types, with `Type` and the kinds (`DataType`, `UnionAll` …) counted as concrete.
4. A method that calls itself is a recursion at any types.
5. Half 2 asks again from nothing instead of dropping kept code, and only where the compiler's rule says that a recursion was hidden.
6. The report's walk of the session's records stops at a growing recursion.

# Findings met

- **845** `fully_typed` of a chain without end took over 120 s in six of the chains: the walk of the session's records followed it. Fixed (`chains-verdict.log`).
- **846** The errors' printer called itself at a growing stream type. Fixed. The check itself takes this class for a recursion, rightly.
- **847** An internal error in the check's hook shows as "not fully typed", with the function's name and no word of the error. Open.
- **848** The same `print` of a value inside another's `print` was taken for a recursion, so its effects were one bit worse (20 plain instances of comp, 20 of 4,698 by order). Gone on the stage. It touches 762.
- **849** One effect bit of a function around `replace!` of Base (class of 685) depends on the order, in both arms. Open.
- **850** Calls of the constructor `DualJacobian` at types that are not concrete are still limited (`limits-ports.log`). Open.

# The checks

| Check | Result | Log |
|---|---|---|
| Gates n279 to n282 (this stage), n293 (stage decl, packages in both orders) | pass | `../oracle-runs/rec/` |
| comp's five packages | as on stage decl's build; only the order of rows, names and times differ | `comp/` against `../decl/logs/comp/` |
| The Compiler's own tests | the same three failures as the base (`invalidation.jl` 108, 211, 273) | `ctests.log` |
| The oracles | **Nothing unexpected.** Gates 279 of 281 (n75 and n130 known); suites, base, scan, record, lib, corpus: known failures only; the four programs build with 0 errors and equal output. `gates` and `record` ran again after the two repairs below; the other six ran on the same julia and library | `../oracle-runs/rec/` |

Two repairs in the experiments came out of the oracles:

- **Gate n113** needed a target without code, and had one only because `print(::IOContext, ::Int64)` inside `print` was taken for a recursion. On the stage it gets code. The gate now has a real recursion whose types grow, and passes on the base too.
- **The record's oracle** showed 10 rows not in its list, all in the library's own `_empty_program_check`: a known fault of the record (308, a `@nospecialize` constructor that converts by dispatch) seen one frame further up. One line in `known.txt`.

# How to run

`envs.sh base stage` first, then `hof.sh`, `surf.sh`, `grows.sh`, `chains.sh`, `closed.sh`, `orders.sh`, `plain.sh`, `rand.sh`, `time.sh`, `fresh.sh`, `ctests.sh`. Each file's head says what it does and with how many cores.
