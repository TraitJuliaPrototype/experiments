# ne8-locate: three open points of the bounds check's engine located (355, the first check's cost, 363)

An investigation beside stage ne8. Nothing here is merged. The trial changes are on TraitWorld's branch `ne8-locate`, behind `FTA2_TRIAL`.

- **julia** `ne5-review` d6bdd51ceb (`wt/ne5r-julia`, read only).
- **TraitWorld** `ne8-locate` (`wt/ne8l-tw`, off `unified` fcf25c3). `wt/ne8l-tw2` is a second checkout of it, with the code fixes of question 2; its commit is cherry-picked on the branch. Each log's header names its commit, node and load.
- **The setting:** `common.sh` (as `../ne7/common.sh`). Compute nodes, QoS standby, 4 cores a job.
- **The samples** (`*.samples`, 178 MB) are not kept; `classify.py`'s tables of them are in the logs.

## The answers

1. **355: one cause for both cases.** At an obligation (another owner's call at concrete types) the engine takes Julia's result **at the call's types**. The constant the caller knows (a field's name, an index) is dropped. So `t.names` is typed as `getproperty(::Table, ::Symbol)`: the union of the struct's fields.
   - The dropped constant also hides a raise. `r.n = "one"` on a struct with an `Int` and a `String` field raises at every run, and the engine and the present check both **accept** it (finding 380).
   - Keeping the constants fixes both, and no row that must be refused becomes accepted.
2. **The cost, `ODECore`.** With the check, the precompile takes about 8.7 s more: the check itself 5.9 s, printing the report 2.0 s, the rest about 0.8 s (not located).
   - Of the check, 47 % is Julia compiling engine code that the image lacks, 19 % is Julia's inference on the engine's behalf, 35 % is the engine's pass.
   - ne7's extra time is its rule at each split, all of it.
   - With the trials below the 8.7 s become 4.5 s.
3. **363: a check defines nothing.** The world advanced because the probe assigned each result to a new global of `Main`. One thing does define methods: the first check of a **session** reads the build's replacements of Base (finding 385).

**Found on the way: a crash (finding 384),** with the library as users get it: the image of a package that was checked while it was written holds instance lists that a later inference corrupts.

## Question 1: finding 355

### The place

`src/bounds.jl`, `abstract_call_gf_by_type`, the obligation's last lines: `rt, exct = julia_rtx(st, atype, max_methods)`. `atype` is the call's type. `julia_rtx` infers the method at that type and keeps the result by the signature. Only a call whose **every** argument is a constant goes to Julia's own rule (ne4, b5c71f1); in `t.names` the receiver is none. `split_raise_rule!` and `other_owner_open_call` read `julia_rtx` the same way. At an open value, Base's default `getproperty` has a rule of its own (ne5, 260ac45), so there the field was read right.

### Why it is there, and what it guards

- An obligation is a signature and its caller, and the callee is never read by the check. Typing by signature follows from that and makes the result shareable. No document gives a reason for dropping the constants (the design and the stage READMEs, searched).
- It guards nothing by rule. **By accident it refuses some real faults:** row K1 (`r.n = "one"; return r.n`) is refused today only because `r.n` is read too wide afterwards. A fix that keeps the constants only where the result at the types is not concrete (`constprop`), or only for `getproperty` (`getprop`), turns K1 and K3 into **wrong acceptances**. The constants must be kept at every obligation.

### The trials (E-730, E-731, E-732)

Reduced cases: `q1.jl`, `logs/q1-*-r2.log` (P1 is `addcolumn!`, P3 is `nlstage!`). Rows in the corpus's format: `rows/`, `logs/rows-new-*-r2.log` (`getprop`: `-r1`, before K6 to K8 and J7 were written).

| arm | what | the new rows | the corpus (206) |
|---|---|---|---|
| none | as merged | K6, K7 accepted (and K5, see the limits); J1, J3 to J7 refused | ne7's: 198 pass |
| `getprop` | the default `getproperty` at a constant name is a field read | K1, K3 become accepted | the same in every row |
| `constprop` | Julia's constant propagation where the result at the types is not concrete | K1, K3 become accepted | the same in every row |
| **`constall`** | the constants at every obligation, at each split, and at an open value (of the arguments that hold no stand-in) | **15 of 15 right** | the same, and E6B2 refused for its own reason, no longer "not yet"; tripwire 0 |

- **The corpus has no row for K1, K3, K6 or K7,** so it did not see the two narrow fixes go wrong. The rows should join it.
- `constall` was run on the corpus twice, without and with question 2's code fixes (`logs/rows-constall-r1.log`, `rows-final-constall-r1.log`): the same verdict and class in every row.

The two cores (`logs/cores-none-r2.log`, `cores-constall-r2.log`):

| | none | `constall` |
|---|---|---|
| `TableCore`: pass / refused / not yet | 10 / 4 / 7 | **12 / 3 / 6** (`addcolumn!`, `nrow` pass) |
| `ODECore`: pass / refused / not yet | 66 / 2 / 60 | **69 / 2 / 57** (`terminate!`, `step_terminate!`, `step_dt_reset!`) |
| `ODECore`'s faults: dispatch, no method, branch | 1,249, 378, 118 | 635, 211, 33 |
| `ODECore`'s obligations | 5,730 | 3,312 |
| splits read, both cores | 2,763 | 162 |
| `ODECore` warm | 1,151 ms | 970 ms |

`nlstage!`'s two faults on `1:maxiters` are gone; it stays "not yet" for other reasons. I did not review by hand that the five entries that now pass are right.

### The proposed fix

`constall` without the other arms: `julia_const`, `const_result`, `split_args`, `gen_args`, about 60 lines in `bounds.jl`. Julia's own constant propagation, by the native interpreter, where one method takes the call.

- **Limits:** a call that several methods take keeps the result at the types, so a raise there stays unseen (not probed). A field that is not there (`r.nofield`, K5; the review of ne6's V5) is refused, as "not yet".
- **Risk with ne8:**
  - ne8 changes one line of the same function; the text conflict is small.
  - A verdict **kept in an image** must also rest on what the result at the constants rests on. `r.n = "one"` is refused because no `convert(Int, ::String)` exists, and the result at the types does not name that lookup. The trial keeps its results per world only and records no such edge.

## Question 2: the cost of the first check

### Where a precompile's time goes (E-733)

`logs/pre-times-*-r1.log`, three rounds; the profile `logs/pre-profile-odecore-r1.log` (7,929 samples), the compiled methods `logs/pre-trace-odecore-r1.log` (`trace.py`). The sampler at 1 ms tripled the run's time (19.5 s for 6.2 s); compile time kept its share of it (65 % against 63 %). The tables use shares only.

| part of `ODECore`'s check | share | what |
|---|---|---|
| **compiling code the image lacks** | **47 %** | 452 methods, 3.1 s |
| … `setindex!(::Dict{Any,Nothing}, …, ::Type{X})`, once per type `X` | 16 % | `_open_places` (`standin.jl`) puts types in a `Set{Any}`; 145 methods, 1.23 s |
| … `Iterators.product` per number of arguments | about 6 % | `settled`, `_splits_of`; about 0.5 s |
| … a fault's parts as a tuple | about 3 % | `Msg`, its `==` |
| … Julia's inference code at the engine's interpreter | about 5 % | `abstract_call_builtin`, `abstract_call_unknown`, `finish_cycle`: not in the image (open issue 322's class) |
| **Julia's inference asked for** | **19 %** | an obligation's or declared result 12 %, the splits 7 % |
| **the engine's pass** | **35 %** | lookups 16 %, the rules and inference's steps 14 % |

`TableCore`'s check (1.3 s): compiling 59 %, Julia's inference 36 %, the engine's pass 5 % (`logs/pre-profile-tables-r1.log`).

**The report's message: 2.0 to 2.1 s, outside the check's own time.** `sprint(showerror, …)` prints every fault with its types, and 94 % of its samples are in Julia's `make_typealias`, which walks the loaded modules' names for each type shown (read from the profile's samples at the time; **no log of that share is kept**, the 2.0 s are in the logs).

**Warm** (E-734, `logs/warm-ne8l-tw-none-r2.log`: 1.15 s, no compiling): the pass 99 %; lookups 36 %, of which the engine's `findall` is 28 % of the check; by C code, the type system 43 % and run-time dispatch 23 %. With the engine's own tables emptied too: 2.2 s, lookups 54 %.

### ne7's extra second (E-735)

`logs/arms-odecore-r2.log`, three rounds in turn on one node:

| | the check | the precompile |
|---|---|---|
| ne6 (6243555) | 5.17 s | 13.9 s |
| ne7 (fcf25c3) | 5.78 s | 14.8 s |
| this branch, the rule at each split off (`nosplit`) | 5.20 s | 13.9 s |
| this branch, `none` | 5.78 s | 14.7 s |

- **On one node the extra is 0.6 s in the check and about 0.85 s in the precompile;** switching the rule off gives ne6's time back. The rest of the recorded second was the difference between the two days' nodes (an inference from these runs; the old runs were not repeated).
- By the profile: Julia's inference of the splits is 7 % of the check (about 0.4 s), compiling `_splits_of`'s product about 2.5 % (0.15 s). The message is 0.3 s longer, for more faults.
- Most of those splits exist only because of 355: with the constants kept, 162 remain of 2,763.

### What can be saved

`logs/arms-odecore-r1.log`, `arms-tables-r1.log`: three rounds in turn; medians.

| arm | `ODECore`: check | message | precompile | `TableCore`: check | precompile |
|---|---|---|---|---|---|
| no check | | | 6.4 s | | 2.7 s |
| as merged | 5.9 s | 2.0 s | 15.1 s | 1.38 s | 4.4 s |
| the constants kept (`constall`) | 5.1 s | 1.1 s | 13.4 s | 1.17 s | 4.3 s |
| the engine's code compiled once | 4.45 s | 2.1 s | 13.7 s | 0.99 s | 4.0 s |
| both | 3.7 s | 1.1 s | 11.9 s | 0.99 s | 3.9 s |
| both, three faults a method printed (`msg3`) | 3.7 s | 0.1 s | **10.9 s** | 0.97 s | 3.9 s |

For each large part, whether a rule lets the engine do less:

- **Compiling the engine's code** (measured: 1.45 s of `ODECore`'s check): no rule is involved. `_open_places`' set by identity, a fault's parts a vector, the splits without `Iterators.product`: about 35 lines.
- **Julia's inference and the engine's pass** (measured: about 0.8 s): the constants kept, question 1's fix. Fewer unions, so fewer splits, arms and obligations.
- **The message** (measured: 1.0 s after the constants are kept, 2.0 s before): three faults a method and a count. `check_bounds(M)` still returns all. It changes what users see.
- **What still compiles** (estimate: at most 0.9 s; 213 methods, `logs/pre-trace-odecore-r2.log`): the library's workload could reach Julia's functions at the engine's interpreter. Whether they survive the library's load is open issue 322, not tested here.
- **The lookups** (not tried, no estimate): the warm check repeats `findall` for the module's own functions at open values.

## Question 3: finding 363 (E-739)

`q3.jl`, `logs/q3-r2.log` (`logs/q3-r1.log` for the list of methods).

- **The cause is the probe.** `../ne7-review/worlds.jl` runs `es = …`, `cs = …`, `s2 = …`, `r = …` at top level. Each first assignment defines a global of `Main`, which advances the world by one. The control assigns `g1 = 1` and `g2 = 2` and advances it the same way. The second `r = …` defines nothing and advances nothing. `p356.jl` and `p356c.jl` assign their results the same way.
- **In a function, every step leaves the world as it is:** `package_entries`, `check_signature`, `_served_check_signature`, and two packages' checks, all at 41165.
- **A module's end defines nothing either:** a module in `@enforce_fully_typed` advances the world by as much as the same module in no mode (5), with no extra name.
- **Finding 356 is real (386).** With the globals out of the way the two checks share a world. The engine before ne7 then **passes** P's faulty entry after Q's check; ne7 refuses it. ne7's fix is needed, not merely harmless.
- **What does define (385):** `TW._build_base()`, once per session, at the first check of either engine. It advances the world by 69 and adds 18 methods to Julia's own table, 13 of them in Base: on new functions (`Base.unwrap_val`, `Base.show_typeish`, `Base.invokelatest_trimmed`, …) or on the keyword bodies of the overlaid methods. The other 5 are in `Main.BuildBase`. It ends about 29 of Julia's compiled instances (the log has 59 entries, two for an instance; the first 40 are printed, 20 instances): `sprint`'s keyword body and the array printing above it, so the next display of a `Vector` compiles again. While an image is written it does nothing.
  - It cannot change a call users make, since the functions are new; it adds names to Base. Which definition ends `sprint`'s instance is not located.
  - **Proposal:** make the added functions in a module of the library's own, and read the files while the library's image is written. An estimate of 30 to 50 lines in `buildbase.jl`; not tried.

## Finding 384: the crash

**What happens.** An image leaves out a method's instances at stand-ins (traits §14.1): julia `src/staticdata.c`, `jl_prune_idset`, called by `jl_prune_method_specializations`.
- The pruned list is written exactly full, and every instance goes into its index. Julia's list (`src/gf.c`, `jl_specializations_get_linfo_`) needs an empty place between the instances with a hash, at the front and indexed, and those at types with free variables (hash 0), at the back and not indexed.
- On a full list the next instance of hash 0 finds no empty place. The list grows with **all** its instances moved to the back, while the index still names the front.
- When the index next grows it reads `nothing` as an instance: a segmentation fault in `speccache_hash`. Before that, a lookup misses an instance that exists and makes it twice (reasoned).

**Evidence.**
- `logs/crash-gdb.log`: the fault, index 9, the place holding `nothing`. `warm.jl` crashed at the same place in each run while `ODECore`'s image was one a check had written.
- `holes.jl`: `ODECore` loaded, then one instance made at each of its methods' own signatures. Methods whose index then names an empty place:

| `ODECore`'s image | the engine (`logs/holes-r2.log`) | the library as users get it (`logs/holes-r2off.log`) |
|---|---|---|
| written with no check | 0 | 0 |
| written by a process that checked it | **11** | **16** |

- The crash itself was seen with the engine compiled in; for the library as users get it, the corrupted lists were seen, not a crash. My other loops (`crash.sh`, `crash2.sh`, `logs/crash-*.log`) did not crash; I did not record which image each used.

**The fix, not built or tested:** in `jl_prune_idset`, for a method's instances only, keep Julia's layout: the hashed at the front and indexed, two empty places, the rest at the back and not indexed. About 15 lines of C; it needs a rebuild of the runtime and `holes.jl` as its gate. Upstream uses the same function under `--trim`.

## Findings

| ID | finding | state |
|---|---|---|
| 355 | one cause for both cases: an obligation typed at its types, its constants dropped | located; fix tried (`constall`) |
| 363 | the probe's own new globals advance the world; a check defines nothing | closed, no defect |
| 380 | a field written at a type it cannot take, `r.n = "one"`, on a struct whose fields have two types: a `MethodError` at every run, accepted at concrete types (K6, K7). The present check too: T-215 | a wrong acceptance; fixed by `constall` in the trial |
| 381 | 355 is wider than fields: a tuple's index, a destructuring `a, b = t`, a pair in a loop over a `Dict` (J3, J4, J6) are refused, and the present check accepts them | false refusals; fixed by `constall` |
| 382 | the report's message costs up to 2.1 s of a package's precompile | fix tried (`msg3`) |
| 383 | the engine's helpers compile once per type or per number of arguments: 1.45 s of `ODECore`'s check | fix tried |
| 384 | an image written after a check holds instance lists that a later inference corrupts: a segmentation fault | open; a crash on users' code |
| 385 | the first check of a session adds methods to Base and ends about 29 of Julia's instances | open |
| 386 | 356 reproduced on the engine before ne7 | closed by ne7 |
| T-215 | the present check accepts 380's rows K1, K3, K6, K7 | recorded |

## The order I would take the fixes in

1. **384**, in julia: a crash, and it reaches users' packages today.
2. **380 and 355 together** (`constall`), with the rows of `rows/` in the corpus. After ne8's merge, with the kept verdict's edges for the constants.
3. **383**: small, and no rule changes.
4. **382**: small, but it changes what users see.
5. **385**.

## How to run

Each script names its command at its top: `q1.sh`, `cores.sh`, `rows.sh`, `newrows.sh`, `pre.sh`, `arms.sh`, `warm.sh`, `q3.sh`, `holes.sh`, `crash*.sh`.
