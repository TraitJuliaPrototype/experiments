# E-548: the compiler compiled by facts, profiled

The registry row: [`writeup/record/experiments.md`](../../../writeup/record/experiments.md), E-548 (work item W-173). It follows [E-547](../e547/README.md).

The question: where does the compiler compiled by facts spend the time it takes beyond the plain compiler's? And which changes does the profile support? Every decision here rests on a profile, not on overall timings.

## The tools

- **`profile.jl`**: a sampling profile of E-547's workload (batches b1 and b2 after a warm-up).
  - It drives the runtime's sampler directly (`jl_profile_*`), so no package is loaded. The `Profile` library cannot be loaded in the compiler-by-facts session: precompiling it there stalls.
  - Every address is looked up in the same process: C frames, Julia frames with their method instances, inlined frames expanded.
  - Each sample is classed by its innermost frame: dispatch, alloc, gc, typesys, codegen, otherC, compiler, base, workload. It is also classed by the innermost phase frame on its stack: codegen, optimize, inference.
  - Writes `<out>.summary` and `<out>.folded` (flame-graph stacks, compressed here).
- **The dispatch profiler with cycles** (julia `e547` 02ebb7c6c2, `JULIA_DISPATCH_PROFILE=1`). Beside the counts, it sums the CPU cycles each lookup takes (`jl_lookup_generic_`, timed in `apply_generic_reach`), by callee method and by call site. The workload resets the counts before b1 (`logs/dpc-*.log`).
- **`dispatch_split.py`**: the dispatch samples of a profile, by innermost C function and by the frames below the dispatch entry.
- **The start**: `--trace-compile` of an empty session (`logs/start-*.trace`, `logs/start-64bd.log`).

## Setting and builds

- E-547's settings A1 (the plain compiler, with Base by facts in the image) and C3 (the compiler by facts, its functions and its own types' constructors owner-only); the test bed `all`; one thread.
- Builds:
  - 974eab6be7: the first profiles (`logs/A1.*`, `logs/C3.*`);
  - 02ebb7c6c2: the cycles (`logs/dpc-A1.log`, `logs/dpc-C3.log`);
  - 64bd2d1665: with (a) and (b) (`logs/*-64bd.*`).
- The load was 4–13 of 128 cores.

## Findings

**1. Code generation is three quarters of this workload, and it does not change.** Samples at 2 ms, b1 and b2 (`logs/A1.summary`, `logs/C3.summary`):

| | A1 | C3 | C3 with (a) and (b) |
|---|---|---|---|
| code generation | 2,514 (73.9 %) | 2,536 | 2,531 |
| everything else | 890 | 2,956 (3.3×) | 2,605 (3.0×) |
| of it, run-time dispatch | 54 | 1,442 | 1,125 |
| of it, other C | 130 | 424 | 336 |
| of it, the compiler's Julia code | 306 | 418 | 442 |

- E-547's overall ratio (1.55–1.69×) diluted a 3.3× slowdown of inference and optimization with unchanged code generation.
- The extra time is mostly run-time dispatch: about two thirds of it.
- After that comes generic field access and boxed calls on values typed `Any` (`jl_field_isptr`, `get_nth_field`, `set_nth_field`, `jl_f_getfield`, `jfptr_*`).
- The compiler's own Julia code costs little more.

**2. Dispatch is Julia's ordinary dynamic dispatch, called about 60 million times.** The dispatch samples split as follows (`dispatch_split.py`):
- about 70 % in the lookup: the four-slot call-site cache, the leaf cache's hashing, the method cache's search;
- about 20 % in finding the code to run;
- the policy checks of the facts mode are 8–13 % of dispatch.

Per call (`logs/dpc-C3.log`):
- an answer from the call-site cache costs 70–80 cycles;
- a search of the method cache costs 160–940 cycles.
- A method that does not specialize on its arguments (`Const(@nospecialize v)`, the `==` fallback) never enters the call-site cache, because its entries are leaf signatures. So every call of it searches.

**3. The lookups' cycles, by kind** (`logs/dpc-C3.log`, before (a)):
- Base's open functions at `Any`: about 45 %;
- Core's constructors: about 19 % (`Const` 7.3 %, `Pair` 5.8 %, `SSAValue` 3.5 %, `Int32` 1.3 %, `GotoIfNot` 1.0 %);
- the compiler's own: about 18 % (`ignorelimited` 7.6 %, `widenconst` 3.2 %, `⊑` 1.0 %).

One source line (`abstract_eval_partition_load`, `Const(partition_restriction(partition))`) cost about 19 %. Its argument is `Any`, so the constructor call is dynamic, so `rt` is `Any`. That makes `ignorelimited`, `widenconst` and Base's `ismutationfree` chain dynamic too.

**4. The start** (`logs/start-*.trace`):
- An empty compiler-by-facts session compiled 20 signatures at start (534–563 ms), against 4 (71–133 ms) for A1.
- Among them, one compiler method instance (`abstract_eval_basic_statement`, 240 ms) whose facts code the image held without machine code. The rest were small Base specializations, plus `TextDisplay(IOStream)` (243 ms against A1's 52 ms: the facts compiler compiling new code).

**5. Code generation is mostly LLVM's optimization passes** (`codegen_split.py`, classed by frame names, so approximate; A1):

| Level | Codegen samples | Of them, LLVM optimization | Julia emits LLVM IR | Machine code | Total compiling |
|---|---|---|---|---|---|
| `-O2` (default) | 2,461 | 84 % | 7 % | 6 % | 3,332 |
| `-O1` | 1,340 | 70 % | 13 % | — | 2,197 |
| `-O0` | 818 | 59 % (Julia's lowering passes still run) | 21 % | — | 1,659 |

- Inference and optimization stay at about 860 samples at every level.
- The levels change the speed of the generated code, which is not measured here.

## The changes, each judged by the profile

- **(a) taken.** The compiler's IR and lattice types that live in Core are declared owner-only:
  - the types: `Const`, `PartialStruct`, `PartialOpaque`, `InterConditional`, `SSAValue`, `Argument`, `SlotNumber`, `GotoNode`, `GotoIfNot`, `ReturnNode`, `PhiNode`, `PhiCNode`, `UpsilonNode`, `PiNode`, `NewvarNode`, `EnterNode`;
  - how: `jl_set_owner_only` on Core's binding; the constructor rule reads the declaration;
  - the result: lookup cycles 9,842 → 7,933 M (−19 %), dispatch samples 1,442 → 1,125 (−22 %);
  - `ignorelimited` fell from 7.6 % to 3.4 % of the lookups;
  - `Pair` and `Int32` are public types others extend, and stay open.
- **(b) taken.** The image's writer compiles the signatures of the start trace (`E548_START_PRECOMPILE`, `../e547/gen.jl`).
  - The start then compiles nothing.
  - An empty session starts in 0.23 s, as A1 (0.23–0.25 s); the product setting takes 0.17–0.33 s and vanilla 0.17–0.21 s (five interleaved rounds, `logs/start-64bd.log`).
  - Memory is 170 MB, against vanilla's 124 MB.
- **(c) not taken.** After (a), the lattice's functions (`ignorelimited` 3.4 %, `widenconst` 1.9 %, `⊑` 1.2 %) are about 6.5 % of the lookups: some 3 % of the compiler's extra time.

## What remains after (a) and (b)

From `logs/dpc-C3b-64bd.log`, confirmed by the sampled time by caller in `logs/C3b-64bd.summary`:
- **`in` at `Any` elements → `==`: 11 %.** `builtin_effects` and `builtin_tfunction` test `f in _PURE_BUILTINS` and the like, where the lists are `Vector{Any}` and `f::Builtin` is abstract.
- **`setindex!` on `Vector{Any}`, and the compiler's IR `setindex!` methods: about 17 %.** These are cheap per call but very many.
- **Calls at a kind: about 10.5 %.** `ismutationfree` → `datatype_ismutationfree(::DataType)`, `unwrap_unionall`, `getproperty(::DataType, :name)` in `isType`. A kind is no fact signature, because a type's owner may add a method at `Type{X}`.
- **`Pair` at `Any`: 7.5 %.**
- **Finding the code of the right policy:** 13 % of dispatch.

## What it does not model

- Packages.
- The product setting.
- The `public` list of the compiler, which is a guess.
- The profiler's overhead: about 35 % on wall time. The shares are of samples, not of wall time.
