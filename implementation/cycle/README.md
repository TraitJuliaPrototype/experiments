# cycle (E-1003): facts mode ends no code for nothing, and builds from a session under `all`

Findings 1015, 1002, 996 and 1039 repaired; 1042 found and repaired; a profile of the start of a typed solve under `all` (item 5).

**Builds.** `next`: julia fb7cd8f45d (`wt/price-lab`, read only), TraitWorld 4e093c2. The stage: branch `cycle` of julia, **89ac08b10a**, and of TraitWorld, **61ab11c**. The ports are not changed. v1.13.2: `julia-vanilla`. A log's first line names its build. `all` is `--compile-by-facts=all`; "product" is the setting without it.

# What decides

1. **1015.** Loading FillArrays with plain packages ends about 28 pieces of the compiler's code, not 516. What `price` gained stays: gate n314, and `print` under `all` at about 8.3 ms.
2. **1002.** Code by facts does not end through a member of its inference cycle whose plain code ended. What must end still ends: the random programs of `edge` and `drops`, on this build and on `next`.
3. **996.** `isdir(::Any)` does not carry the bit "rests on facts". A gate fails before and passes after.
4. **1039.** A trimmed build from a session under `all` works on a new depot, several times. The crash is explained, not hidden.
5. **Item 5** is a profile with proxies, and no repair.
6. **At hand-in:** the oracles without a new failure, `comp`, plain code's speed and meaning, sizes of images and the cost of precompilation within 1 %.

What would show the repair of 1002 wrong: one stale answer in a program that `next` answers rightly.

# What holds

| What | Wanted | `next` | Here | Log |
|---|---|---|---|---|
| 1. FillArrays ends, all / the compiler's | about 28 of the compiler's | 612 / 516 | **119 / 27** (v1.13.2: 113 / 7) | `logs/ends/fill-*.log` |
| 1. The same in `comp`, plain arm / typed arm | | 612 / 178 | **119 / 171** | `logs/comp/late.log`, `../edge/logs/comp/late.log` |
| 1. Gate n337 | at most 60 | 515 of 7,049 | **27 of 7,099** | `logs/gates-*.log` |
| 1. `print` under `all`, 3 processes | about 8.3 ms | 8.97 ms | **8.42 ms** (v1.13.2: 14.0) | `logs/tails.log` |
| 1. Gate n314 | pass | pass | pass | `logs/gates-*.log` |
| 2. Upstream's packages under `all`: Base's code by facts that ends, resting on facts / wide | fewer | 202 / 190 | **9 / 91** | `logs/upstream-*.log` |
| 2. Recursive random programs, 4 ways, 200 seeds | 0 stale | 17 answers | **0** (v1.13.2: 7) | `logs/cyc-*.log` |
| 2. `edge`'s random programs, session / images | 0 stale | 0 (89c4464655) | **0 of 22,152 / 0 of 48,024** | `logs/random/edge/` |
| 2. `drops`' random programs: stale; ended early, session / images | 0; not more | 0; 7,543 / 3,304 (89c4464655) | **0; 7,543 of 12,000 / 3,304 of 43,200** | `logs/random/drops/` |
| 3. Gate n339, `isdir(::Any)` | fail, pass | 1 row fails | **pass** | `logs/gates-*.log` |
| 4. A trimmed build from a session under `all`, new depot | builds | signal 11, 2 of 2 | **7 of 7 build and run** | `logs/first/`, `logs/builds-new.log`, `logs/gates-*.log`, `logs/last.log` |
| 6. The oracles | nothing new | | base 2, corpus 118 (366 of 484 pass), gates n75 and n130 (314 of 316 pass), lib 1 of 29, suites 2, scan 2, record 664 lines: all known; mbuilds 4 programs, 0 errors; sagc 0. The `.fails` of all but `record` are those of `fast2` | `../oracle-runs/cycle/` |
| 6. `comp`, engine on | `edge`'s verdicts | | the same verdicts, tests, outputs and counts of what builds ahead | `logs/comp/` |
| 6. Plain code, product setting, 13 programs, instructions | unchanged | | 11 within the runs' spread or fewer; `map` over a `Vector{Any}` +2.5 %, `show` +0.4 % | `logs/plaincount.log`, times in `logs/tails.log` |
| 6. Images basecompiler, sysbase, sysfacts, sys | within 1 % | | +0.28, +0.24, +0.19, +0.21 % | `ls -l` of `usr/lib/julia` |
| 6. Making packages' images, instructions | within 1 % | | +0.16 % (the library and ports), +0.01 % (CSV, DataFrames), −0.05 % (the same under `all`) | `logs/cost.log` |
| 6. Their sizes | within 1 % | | −0.01, +0.36, +0.76 % | `logs/cost.log` |
| 6. Loads; inference; 300 callers of a split; instructions | within 1 % | | +0.1; −0.1 and +0.6 (ports loaded); −0.1 % | `logs/cost.log` |

- **`next`'s 17 stale answers** are 3 in a session and 4 across images in the product setting, and 10 across images under `all`. v1.13.2 has 3 and 4.
- **The 7 builds of row 4:** 3 with the repair made by hand (`logs/first/crash-images.out`), 1 with the repaired library in a session under `all`, and n341 3 times, once on `next`'s julia. The product session builds too (`logs/builds-new.log`).
- **Row 1 of upstream's packages in the product setting is not better:** 2,630 pieces end here and 2,586 on `next`, of them 1,408 and 1,375 of the compiler's (v1.13.2: 1,761 and 588). See "Left", 1043 and 1044.
- **DataStructures ends 14 pieces here and 6 on `next`.** The 8 are closures of `WeakKeyDict`. This image holds their code; `next`'s and v1.13.2's do not. The package adds a method of `getkey` for a dictionary, so they end rightly (`logs/weakkey.log`). Why the image holds them was not traced.
- **`map` over a `Vector{Any}` in the product setting, +2.5 %.** Both builds make the same dispatches, and all are answered at the call site (`logs/mapdisp-product.log`). The runs here spread from 113 to 122 M instructions. Where the 14 instructions an element go was not traced further.
- **`map` over a `Vector{Any}` under `all` takes 4.9 % more instructions here** (`logs/mapany.log`; the tree 3 %).
  - Both builds make the same dispatches, by callee and by path (`logs/mapdisp.log`).
  - 4,000,000 of them look their types up in two hash tables. There the entries passed over are 3 for 1 and 8 for 6 (`logs/chains.log`).
  - Moving the code or adding types does not change it (`logs/mapplace.log`), so it belongs to the build's tables. No rule of this stage makes it.
  - It is a cost that any build can meet, and 1048 removes it.

# 1015: a captured variable without a type

- `price` gave `return_type_tfunc`'s continuation a variable that is assigned in two branches. Julia puts such a variable in a box, and a box has no type.
- So the compiler called `convert` and `iterate` at `Any`. A package's method for its own arrays meets such a call, and the call's code ends. All of inference is one cycle, so one such call ends it all.
- The repair (769f914363): the captured name is assigned once. The lookup's cells and `rtsite_target` have types too.
- It is not 1002's fault, and one rule does not serve both. `probes/boxes.jl` counts the boxes: 3 on `next`, 2 here and in v1.13.2.
- **The pattern:** an untyped call in the compiler that a package's method can meet. n337 finds it by its effect. It found my own instance: a `get!` with a typed vector called `convert` at an abstract array, and 536 pieces ended (89ac08b10a).

# 1002 and 1042: the members of a cycle name each other by their code

**The rule.** Code that used the result of a member of its inference cycle names that member's *code*, of the policy its call reaches. It then ends when that code ends, and only then.

- **1002, too wide.** A member was named by its instance. An edge to an instance leads to each of its codes, so when the plain code ended, the code by facts ended too.
- **1042, too narrow.** Inference has no code for a member still in progress. A lookup or an `invoke` then named the member's *method*. An edge to a method leads to no code, so nothing ended the caller. The caller kept a result that no longer holds.
  - v1.13.2 has this fault. In a session it gives an old answer. Across images it read an integer from a value of another type (n340, `logs/n340-plain.log`, `logs/cyc-plain.log`).
- **Built in** `finish_cycle` (`CycleCode`), `name_callee_code` and `name_cycle_methods` (e010a0cc40, 3a13e5b5ba). A method is replaced by the code of each member of that method whose signature meets the call's.
- **Sound because** an edge only gets more exact where the code is known, and gets added where there was none. Where a member has no code the edge stays as it was.
- **996** follows from the same place. The recursion of `isdir(::Any)` was recorded by its lookup with the method alone, and the bit's test read no signature there. Each recorded lookup is now judged at its own signature. Of 59,884 pieces that say they rest on facts, 1 on `next` had a lookup at no fact; here none (`probes/lists.jl`).

# 1039: the build of a session under `all`

- The build took the session's system image, `sysfacts`, without its flag. No package image fits that.
- The crash is a second cause. A process that writes a whole image makes no package images and does not run `__init__` of modules it loads from source. LinearAlgebra then has no BLAS, and a LAPACK call jumps to address 0.
- v1.13.2's process does the same: signal 11 in both rows, and `inv` works without an image (`logs/noinit-plain.log`). So the cause is explained and is Julia's (1043). With the default image alone the build still crashed, 2 of 2 (`logs/first/next-default-*.log`).
- The repair (`src/build.jl`): the build starts from the default image with `--compile-by-facts=no`, and loads packages from images only. Where an image is missing it says so, makes the images in a process of its own, and builds then.
- The first build of a session under `all` takes 113 s, the second 27 s. The first pays for the images once.

# Item 5: where the start of a typed solve goes under `all`

Three rules cost here. None is repaired.

| What | `all` | v1.13.2 | With a proxy | The rule |
|---|---|---|---|---|
| `ODEProblem` | 20.5 µs | 12.6 | 14.8 (v1.13.2 with it: 11.8) | code is compiled for `Function`, and nothing follows from it |
| `init` | 2.89 µs | 1.13 | 1.24 | the call of a known type at an open argument has no known result |
| `enumerate` over a `Vector{Any}`, 10,000 elements | 8.4 ms | 0.37 | 0.44 | the reading of a tuple is a dispatch |

Logs: `logs/ode*.log`, `logs/tup-*.log`.

- **`ODEProblem`.** Julia compiles a function that only passes a function on for `Function`, not for the function's type. By facts nothing follows from `Function`, so each call after it is dispatched. The proxy writes `f::F where F` in `ODEFunction` alone. The rest, 3.3 for 1.3 µs in `isinplace`, reads a property of a type and a tuple: finding 995's rules.
- **`init`.** One call: the integrator's constructor (`solve.jl:1043`). Its type is known, but for one argument, `callback_cache`, which is `Any`. So the result is `Any`, and about 40 calls after it are dispatched. The proxy asserts the argument.
- **`enumerate`.** E-993's proxy did not reach it. Base's `iterate` for it is in the system image, compiled by facts with the state `Tuple{Int64, Any}`. The proxy was switched on in the session only. Read by field inside `iterate` it takes 2.3 ms, at the loop only 7.1, at both 0.44.
- **The site memo (1048).** `getindex` of a tuple is never found at its call site. With the runtime's memo (`JULIA_SITE_MEMO=1`, off by E-549's choice) `map` over a `Vector{Any}` takes 1,343 M instructions for 2,307, and 75 ms for 147 (`logs/memo.log`).

# Findings

- **1042.** Code that used the result of a member of its own inference cycle does not end when that member's code ends. v1.13.2 has it (checked). Repaired here; gate n340.
- **1043.** A process that writes a whole image and loads LinearAlgebra from source crashes with signal 11 at a LAPACK call. v1.13.2 has it (checked). Not repaired in Julia; our build avoids it.
- **1044.** The compiler still has untyped calls that a package's method can meet (`logs/roots.log`; pieces of the compiler that end).
  - Loading REPL ends 1,214 here, 1,179 on `next`, 423 in v1.13.2. `cache_owner`, `InferenceParams` and `OptimizationParams` are called at `::AbstractInterpreter`. Proposal: these questions are not inferred across at an abstract interpreter.
  - Loading CEnum, which CairoMakie loads, ends 579 here, 557 on `next`, 3 in v1.13.2. In `closed_inputs_differ`, `uq` and `up` lose their type after `|| return false`, so `inputs >> (i - 1) & 0x01` is a call at `Any` (`logs/mapdisp-product.log`, the last part). Proposal: two assertions, `uq::DataType` and `up::DataType`.
- **1045.** Code by facts for `Function` follows nothing. Proposal: under `all`, a function that is only passed on is compiled for its own type. It is a new rule, and it makes more code. v1.13.2 loses 0.8 µs of 12.6 to the same choice.
- **1046.** The call of a known type at an open argument has no known result by facts. Proposal: decide it with the writes and the tuples (995), as a call that belongs to the type's owner.
- **1047.** Each of the three facts codes of `iterate(::Enumerate{Vector{Any}})` is in the system image twice, on `next` (`logs/tup-next.log`). Not looked into.
- **1048.** Under `all` the site memo halves `map` over a `Vector{Any}`. Proposal: weigh E-549's choice again for this setting. Not measured on other programs.

# What I chose (mine)

- **1042 is repaired though v1.13.2 has it.** It breaks a trait guarantee, that a correct program gives no old answer. The repair of 1002 needed the same table.
- **A lookup is judged at its own signature** for the bit "rests on facts", and not by what the list names.
- **The build makes its images first,** in a process of its own. It costs the first build about 85 s.
- **1044 is left.** REPL's part needs a change of the interpreter's interface. CEnum's part is small, but it was located after the final build was measured. In upstream's session it would save at most 194 of 1,408 pieces, because REPL alone ends 1,214.

# How to run

Each script's first line has its command; all but `probes/` go through `tools-local/onnode.sh`.

- `cyc.sh` (random recursive programs), `random.sh` (`edge`'s and `drops`'), `gates.sh`, `upstream.sh`, `ends.sh` (what a load ends).
- `crash.sh`, `build2.sh` (1039); `item5.sh`, `memo.sh` (item 5); `cost.sh`, `tails.sh`, `plaincount.sh`, `map*.sh`, `chains.sh` (costs); `roots.sh` (1044).
- **`logs/builds-old.log` is void.** It was meant for the old library, and ran with the new one.
- The logs of `upstream`, `cyc` and the gates are of the final build. Those of item 5 are of `next`.
