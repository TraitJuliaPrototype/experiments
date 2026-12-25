# price (E-993): the prompt as upstream built it, and what the facts rule costs plain code

Under `--compile-by-facts=all` the kept code of plain packages rests on facts only. The second architecture review (`writeup/reviews/2026-12-25-bigger-picture.md` §§5 to 8, 11) asks whether that rule could hold for all kept code. This stage measures the rule's price for plain, loosely typed code, after two faults of ours that hid it.

**Builds.**

| name | tree, branch | commit | what it is |
|---|---|---|---|
| base | `wt/drops-julia` | c6ebde54d0 | `next` when the stage began |
| base, final | `wt/join-julia` | 569d9b62df | `next` when it ended (stage `join`) |
| **stage** | `wt/price-julia`, `price` | 479cca0e76, then a6b536ed0e | part A alone; part A and the fold of `return_type` |
| **stage, final** | the same | **0b4faef7e2** | the merge of `next` 569d9b62df into it |
| plain | `julia-vanilla` | 45b6d15e34 | v1.13.2 |
| plain+ | `wt/price-plain`, `price-plain` | 7c559e3c36 | v1.13.2 with part A's commit |
| lab | `wt/price-lab`, `price-lab` | bc87a3f709, 3fc4d7d046, 99367e2427 | test builds, **never to be merged** |

TraitWorld 5df2936 and the ports as merged then; the final build with TraitWorld 4e093c2 and the ports of `writeup/state.md` §1. No library is changed. What ran on the final build: the gates and all oracles, the random programs, the costs, the thirteen programs, the target session. The first line of each log names its build. **Part A stands alone at 479cca0e76** and can be merged without the rest.

# What decides

Written before the runs on the final build.

1. **The prompt:** the target session takes about 0.6 s less of 3.4 s; plain v1.13.2 about 44 ms less per input whose value has a new type. The outputs are the same.
2. **985:** the thirteen programs of `../big/tails.jl` do not ask `return_type` at each call where plain Julia folds it. Answers are plain Julia's (gate n314).
3. **986:** located by a profile, repaired only if it is a fault of ours.
4. **The price. Candidate B is refuted if** more than 2 of the 13 programs take more than twice plain's time with the script's own functions owner-only, **or** if a step of the target session is more than 20 % slower under `all`.
5. **Skipping the validation (part D). Refuted if** one stale answer or one lost instance appears in a run without pirates, or if five loads save less than 0.2 s of 5.25 s.
6. Plain code: at most +1 % instructions. The random programs of stages `ends` and `drops`: 0 wrong. The full oracles: known failures only.

# What holds

| | wanted | base | stage | log |
|---|---|---|---|---|
| the target session, inputs after the start (product) | about 0.6 s less | 3.72 s | **2.90 s** (479cca0e76) | `logs/prompt-target.log` |
| instances it compiles | fewer | 176 | **116** | the same |
| eleven inputs on v1.13.2, without and with the commit | about 44 ms per new type less | 0.52 s | **0.20 s**; 45 ms per new type | `logs/prompt-inputs.log` |
| upstream's session on v1.13.2, without and with it | less | 38.98 s | 38.61 s, within the noise; 895 to 862 instances | `logs/prompt-upstream.log` |
| `print` under `all` (985) | plain's time | 85.9 ms | **8.3 ms** (product 8.6, plain 13.7) | `logs/tails-final.log` |
| gate n314, the fold's answers | all pass | c1, c2, c3 and the image rows fail | **all pass** | `../gates/n314_return_type_fold.jl`, `../oracle-runs/price/gates/` |
| above twice plain, of 13, `all` | | 4 | **3**: `shapes`, `tree`, `map_any` | `logs/tails-final.log` |
| the same, own functions owner-only | at most 2 | | **2**: `tree`, `map_any` | the same |
| the target session, `all` against product | no step more than 20 % slower | | 2.45 against 2.61 s; **missed at two steps**: `histogram` 22 against 15 ms, `load` 22 against 18 ms | `logs/sessions-target-final.log` |
| upstream's session, `all` against product | | | **20.8 against 38.1 s** (a6b536ed0e) | `logs/sessions-upstream-idle.log` |
| skipping the validation of deep code, five loads | at least 0.2 s saved | | 0.29 s of CPU of 3.37; instructions -10.3 % | `skip/logs/time.log` |
| the same, stale or lost | 0 | | random programs 0 of 28,800; the ports 0; upstream's packages 1, by a hole in the bit (996); **an extension: a wrong value** (998) | `skip/logs/` |
| plain's costs, instructions | at most +1 % | | loads, definitions, inference of Base: at most +0.6 %; **inference with the ports loaded +2.1 %, missed** (a measuring effect, below) | `logs/cost.log`, `logs/cost-inference.log` |
| the random programs of `ends` and `drops` | as before | | 0 wrong, 0 stale; `m510-review/fuzz` 6 of 200 as on `drops` | `tests/logs/` |
| the full oracles | known failures only | | yes | `../oracle-runs/price/verdicts.txt` |

# A. The prompt

The commit is upstream's (JuliaLang/julia PR 64004, merged there as 9f398be944): the prompt hands an input's value over in a `Ref{Any}`. It applied to `next` and to v1.13.2 without a change: six lines of `stdlib/REPL/src/REPL.jl`. Before it, each input whose value has a new type compiled the REPL's hand-over again, and each function definition is such an input: 48 to 53 ms before, 1 to 5 after.

- `require_stdlib` takes the image bundled with a standard library without asking whether its source changed. The first run of plain+ therefore showed no gain. `plain-images.sh` writes the bundled images again; a normal build does so by itself.

# B. The two findings

**985: `return_type` at run time.** The cause is a known deviation, C-47: code compiled by facts left `return_type` to run time wherever facts gave no concrete answer. In `escape_string` that makes the type of an iterator unknown, and every character is then dispatched.
- One run-time call costs 645 to 727 ns on ours, 504 to 530 on v1.13.2. Plain Julia asks again at every run-time call too; it only reaches one less often, because inference folds it.
- The repair is the reference's step 2, which was not built: the call folds to plain inference's answer where that answer rests on facts only. Each code it rests on must be deep; those codes become edges. So a kept answer is ended by the same events as any fact.
- No memo at run time: it would need an invalidation of its own, and plain Julia has none.
- It stays at run time where plain inference speculates below, and in a closed build. That is the rest of C-47.

**986: a closure's call is not slow.** The finding's sentence is wrong. A closure's call costs 17 to 18 ns under `all`, 16 in the product setting. The 700 ns are **reads of a tuple whose element's type is not known**.
- `for x in v`, `map`, `collect` and `sum` over a `Vector{Any}` hold the element and the state in a `Tuple{Any, Int}`. Reading it is a call of `getindex` or `indexed_iterate`. At this type it is no fact signature, because a package may define `getindex(::Tuple{Mine, Int}, ::Int)`.
- So the read is dispatched, and the state becomes `Any`. Then `iterate(v, state)` is dispatched too, and so on (`sites.jl` lists the sites).
- Such a dispatch is itself dear: 150 to 190 ns for `getindex(::Tuple, ::Int)`, against 12 to 17 ns for an ordinary one. Its method is compiled once for all tuples, and the call site's cache does not keep such an instance. **v1.13.2 has the same cost (153 ns)**; it is recorded, not repaired.
- `tree` has the same cause: `sum(f, values(x); init)` over containers of `Any`.
- This is the rule's own price, not a fault. Nothing was repaired.

# C. The price

`logs/tails-final.log`, 0b4faef7e2, csp14c06 at load 51 of 128, three processes per arm by turns, the least of nine calls. Milliseconds. (`logs/tails.log`, a6b536ed0e, another node: the same picture.)

| program | plain | product | `all` | `all`, owner-only | `all` / plain |
|---|---|---|---|---|---|
| typed_kernel, strings, sort_by, collect_generic | | | | | 0.85 to 1.02 |
| small_union | below 0.001 | | | | – |
| print | 13.7 | 8.65 | 8.29 | 8.61 | 0.60 |
| dict_any | 13.1 | 14.5 | 15.4 | 15.2 | 1.17 |
| abstract_field | 5.82 | 6.68 | 7.57 | 7.40 | 1.30 |
| any_sum | 2.64 | 3.09 | 3.52 | 3.50 | 1.33 |
| show | 996 | 1084 | 1381 | 1380 | 1.39 |
| **tree** | 0.64 | 0.84 | 15.1 | 13.3 | **24** |
| **map_any** | 5.04 | 5.55 | 142 | 140 | **28** |
| **shapes** | 0.27 | 0.53 | 7.12 | **0.33** | **26** |

**Which way back applies** (`ways.sh`, `ways-trait.jl`; `logs/ways.log`, `logs/ways-trait.log`; time under `all` over v1.13.2's time of the same variant; the concrete type of `tree` in ms):

| program | cause | owner-only | a declared result | a concrete type | other |
|---|---|---|---|---|---|
| shapes | the rule: a stranger may add a method to `area` | **1.0** | no help: 25; asserted at the call: 13 | – | **a trait's operation: 1.0 to 1.3** (0.28 to 0.35 ms) |
| tree | the rule: a tuple with an `Any` is read | no help | no help: 19 | **faster than plain** (0.20 ms) | a plain loop, results asserted: 1.4 |
| map_any | the same | no help | no help: 34 | `Vector{Union{Int,Float64}}`: **1.1** | a loop over the indices: 2.9 |

**The answer.** By the letter of the test, candidate B passes its first half at the limit and fails its second. With the scripts' own functions owner-only, 2 of 13 programs take more than twice plain's time, which is the most the test allows. Two steps of the target session are more than 20 % slower under `all`: `histogram` by 7 ms (47 %) and `load` by 4 ms (22 %), because the session compiles three and one small instances more. The session as a whole takes 6 % less time, and upstream's session 45 % less, because loads end far less of its code. What the rule costs is not spread over plain code: after the repair of 985 none of the ten other programs is above 1.4 times plain, and seven are below 1.2. It sits in two places. A call of the script's own open function at an abstract type is dispatched (`shapes`, 26 times); owner-only functions or a trait give all of it back. And a tuple that holds a value of unknown type is read by dispatch (`tree`, `map_any`, 24 and 28 times); there owner-only functions and declared results do not help, and only a concrete element type does. This second place is every generic loop over a container of `Any`, so a user meets it without writing a tuple. It is the one that the decision should look at.

**The sessions.** Upstream's session (CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5; five of each by turns on an idle node, csp14c13) takes 20.8 s under `all` and 38.1 in the product setting; v1.13.2 takes 39.0 (`logs/prompt-upstream.log`, another node). The product setting compiles code of images again that later loads ended (lines `# recompile` in its trace: 183 against 27 instances, 8.7 against 0.6 s). All compiling in one session: 23.3 against 12.2 s. `using` takes 8.2 against 15.0 s, the first load of a file 1.0 against 3.8. Steps slower under `all`: `plot again` 106 against 64 ms, `the second file` 621 against 514, `solve again` 123 against 112.

The target session (nine of each by turns, an idle node) takes 2.45 against 2.61 s; on a6b536ed0e, before stage `join`, 2.39 against 2.74 (`logs/sessions-target-idle.log`).
- The start, which is not a step, takes 460 against 356 ms: ten instances of Base's display code are compiled that the image does not hold at these types.
- `histogram` compiles three small instances of `in` and `get` for an `IdDict{Any, …}` more (9.7 ms of compiling), `load` one, `Ref{Any}(::Table)` (3.7 ms).
- The steps of 2 to 5 ms differ by one millisecond, which is the log's last digit; they decide nothing.
- An earlier run on a node that my other jobs loaded gave 2.92 against 4.00 s (`logs/sessions-target.log`). Its product arm is disturbed: `using` took between 1.1 and 2.2 s.

**What a rule for tuples would change** (`tuples.sh`, test build 3fc4d7d046; `logs/tuples.log`). The proxy treats a read of a tuple (`getindex`, `indexed_iterate`) as a fact at any element types. `tree` falls from 20.9 to 2.5 times plain, `map_any` from 27.7 to 2.2, both still above twice. A loop over `enumerate(anys)` stays at 974 ns a step against 0.3, over `zip` at 321.
- *Not modelled:* the switch is set in the running session, so the system image's own code is compiled without it. And nothing refuses the methods the rule would forbid.
- *Who would break it:* of 69,892 methods of upstream packages 28 extend a function of Julia at a tuple that holds only the definer's types, and **none of them extends a function that reads a tuple** (`census-tuples.sh`, `logs/census-tuples.log`). In the library and the ports (13,065 methods): none of either.
- It is a proposal for the user, not built (finding 995).

# D. Skipping the validation of code that rests on facts

Experiment 1f of the review, in a test build (`wt/price-lab`, not merged): at a load, code instances that carry the bit "rests on facts" are not validated (`ReinferUtils.SKIP_DEEP`). `on` skips, `off` is the same build with the validation.

**It is refuted, by a wrong value of the rule itself.**
- `extprobe/run2.jl`: package `EP` uses `EB`, package `EQ` uses `EC`, and `EB` has an extension for `EC` that adds `f(::EC.T) = 2`. `EP`'s own extension for `EQ` calls `f(EC.T())`. While that image is written, `EB` and `EC` are loaded and `EB`'s extension is not: Julia loads for an extension only those whose triggers are a strict subset of its own (`base/loading.jl`, `loadable_exts`). So the image keeps `f(EC.T()) = 1`.
- In the session `EB`'s extension is loaded first. With the validation `h(Q())` is 2. **With it skipped it is 1** (`skip/logs/extension.log`). `EB` owns `f`, so nobody is a pirate, and the signature is a fact.
- A package that is no extension is safe here: it is compiled with every extension loaded whose triggers are. A dependency's extension for the package itself (`extprobe/run.jl`) is safe too: it loads after the package's image, and its method then ends the code by the ordinary way.

**What else was found, by comparing all code that holds with and without the validation** (`skip/held.sh`):

| packages | setting | code that holds | holds only with the validation skipped, build 3fc4d7d046 | the same, the hole closed (99367e2427) |
|---|---|---|---|---|
| the ports, two orders | product | 98,812 | 0, 0 | not run again |
| `comp`'s packages without `Numerics` and `Lab` | product | 89,339 | not run (1001) | 0 |
| upstream's (CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5) | product | 344,609 | at least **1** (`isdir(::Any)`; the list broke off after 88,880) | **0** |
| the same | `all` | 356,957 | 230, none of them stale | 230, none of them stale |

- `isdir(::Any)` is stale. It comes from a hole in the bit, not from the rule: finding 996. The second build judges such a call at its own signature.
- **The 230 under `all` are the opposite: right code that the validation ends for nothing** (finding 1002). The validation's own log (`skip/why.jl`, `skip/logs/why.log`) leads nearly all of them to code of an inference cycle in the system image, `show_datatype(::IO, …)` and what it calls. `FilePathsBase` adds `write(::FileBuffer, ::String)`. That ends the plain code of a member of the cycle, and with it the code by facts, although every call of that code finds what it found (`skip/cycle.jl`, `skip/logs/cycle.log`).
- `skip/roots.jl` asks every recorded call of every deep instance again: in upstream's packages none finds another method (it does not judge memberships and calls without a list; 284,466 deep instances in the product setting, 351,258 under `all`, `skip/logs/roots.log`). On the probe above it finds the one.
- The first comparisons of upstream's packages in the product setting broke off where Julia could not print a `NamedTuple` type (`skip/logs/held.log`, `held-rule-up.log`); the row's last column is of the repaired script (`held-rule-up2.log`).
- The random programs in images: 0 stale of 28,800 with and without the validation, 1,066 and 1,069 codes lost (`skip/logs/randimg-*.log`). They hold no extension, so they cannot see the wrong value.
- `lost.sh`: the same codes are lost and ended in both arms (`skip/logs/lost-*.log`).

**What it would save.** `using` of the five ports, 25 of each by turns: 5.47 to 4.91 G instructions, 0.674 to 0.616 s of CPU, 704 to 628 ms of wall time. For five loads 0.29 s of CPU, above the 0.2 s that the test asks for.

**The three questions by reading.**
1. *Is every unit able to name all triggers of an extension compiled with that extension loaded?* No, as above. Two repairs are possible: compile an extension with every extension loaded whose triggers are loaded (Julia avoids it because it can make a cycle), or validate the code of extensions and of images loaded after one that the writer did not see.
2. *Do binding edges of such code need validation?* Only where something evaluates into a closed module after its image was written (an `__init__` that evaluates, Requires.jl's way). Otherwise the build key pins the binding. `verify_method` compares the partition's first world with the image's.
3. *Does `@implement` give a type the supertraits of a trait or only the trait?* The supertraits too (traits §4.5; finding 999).

# Findings

| ID | finding |
|---|---|
| 985 | **Closed by the fold, C-47's step 2.** `print` under `all` 86 to 8.3 ms. Left: a closed build, and answers that do not rest on facts. |
| 986 | **The statement is corrected:** a closure's call costs 17 ns. The cost is the read of a tuple with an element of unknown type. It is the rule's price. `tree` has the same cause. |
| 993 | A dispatched call whose method is compiled once for all tuples (`getindex(::Tuple, ::Int)`) costs 150 to 190 ns, an ordinary one 12 to 17: the call site's cache does not keep such an instance. v1.13.2 too (153 ns). Recorded. |
| 994 | `require_stdlib` takes the bundled image of a changed standard library without a check. v1.13.2 too. Recorded; it matters to who patches a standard library without a build. |
| 995 | **A proposal for the user: reading a tuple is Julia's own.** `getindex`, `indexed_iterate` and `iterate` at a `Tuple` take no methods from packages, as Rust's orphan rule never counts a tuple as local. Measured by the proxy: 21 and 28 times plain become 2.5 and 2.2. No package of the census defines such a method. It touches what plain code may define, so it is flagged and not built. |
| 996 | **The bit that says "rests on facts" has a hole.** A method that calls its own function at its own instance's signature (`isdir(path...) = isdir(stat(path...))`, at `Any`) records the recursion by its `Method`. `edges_satisfy_g2` reads the callees' signatures and passes over a `Method`, so the call at `isdir(::Any)` is never judged. The code counts as resting on facts and does not. Found by part D (`skip/logs/held.log`). |
| 997 | Its other half is Julia's own: the session's invalidation passes over the same edge, so such an instance holds with a too narrow type after a method is added. v1.13.2 too (`selfedge.jl`, `logs/selfedge.log`). No wrong value was found: its callers are ended by their own edges. Recorded. |
| 998 | The addendum's claim that a unit which can name every trigger of an extension is compiled with that extension loaded **is false** for units that are extensions themselves (part D; `extprobe/`). With the validation skipped this gives a wrong value without a pirate. |
| 999 | `@implement T X` makes `X` a member of `T`'s supertraits too (traits §4.5). The review's third rule for candidate B says the opposite; it needs the supertraits' owners or a new sentence. |
| 1000 | Under `all`, `Ref{Any}(x)` at the prompt is a run-time site, since a package may add a method to `Ref{Any}`. Each new type of value compiles 3 to 4 ms again. It is 4 ms of the 45 that part A saves. |
| 1001 | `comp`'s typed package `Numerics` does not precompile in the environment that `../drops/lost.sh` uses, on the base as on the stage (`NotFullyTypedError` at `quantile`). So the rows `comp-1` and `comp-2` of `lost.sh` hold without `Numerics` and `Lab`, here and in `drops`' README. |
| 1002 | **Code that rests on facts is ended for nothing through an inference cycle.** A member of a cycle names another by its instance, not by its code. When the instance's plain code ends, the code by facts of the same instance ends too, and all that rests on it: 230 instances in upstream's session under `all`. `name_callee_code` leaves a cycle's members out because they are not cached yet. Recorded; the repair is to name the members' code when the cycle is finished. |

# Rule choices

| | choice | why |
|---|---|---|
| 1 | `return_type` folds to plain inference's answer only where every code it rests on is deep | the reference's step 2 (C-47); an answer that rests on more could be ended by a stranger's method |
| 2 | its splits follow Julia's cost of union splitting, not "at most four" as the reference's sentence says | one cost for a call and for the question about it. The sentence in the reference needs the change at the catch-up |
| 3 | no memo of `return_type` at run time | plain Julia has none; a memo needs an invalidation of its own |
| 4 | nothing is built for tuples | it narrows what plain code may define: the user's decision (995) |
| 5 | 996 is recorded and not repaired on `price`; the lab build closes it to test part D | it is neither 985 nor 986 |

# What was missed

- **The test of candidate B, second half:** `histogram` and `load` of the target session are 47 % and 22 % slower under `all` (7 and 4 ms).
- **+1 % on inference with the ports loaded:** +2.1 % on the final build (74.9 to 76.5 G), +1.7 % on a6b536ed0e (74.46 to 75.76). There a second round of the same inference in the same process costs 4.30 G against 4.42. So the difference is made once: the ports' load ends code of the compiler as seen from the session, the test calls the compiler from the session, and one closure more is compiled there (`logs/cost-inference.log`). Inference as Julia runs it uses the system image's code.
- `m510-review/fuzz`: 6 of 200 seeds wrong, the same count as on `drops`.
- **The record oracle has two rows that `join` does not have**, both the same closure of `return_type_tfunc`, of a class that is known (an invoke of an instance with no code).
- The suites oracle failed once: the ODE port's `Manifest.toml`, which is not in git, lacked the entry for its new extension in my workspace. With `tools/oracles/env/tde/Manifest.toml` it passes.
- `tuples.sh` was stopped after 27 seconds by a cancel from this account that I did not send (job 4162319). It ran again whole.

# What is left

- The user's decision on candidate B, and on tuples (995).
- 996: judge a call that names a match by its `Method` at the call's own signature. The lab commit 99367e2427 holds it in 15 lines; it needs the full oracles.
- 1002: name a cycle's members by their code.
- C-47's rest: a closed build.
- At the catch-up: the reference's sentence on the splits of `return_type` (rule choice 2), and C-47's row.
- The +29 % of `start` under `all` (104 ms): ten instances of Base's display code that the image under `all` does not hold.
