# E-553: the setting `all` for users

The registry row: [`writeup/record/experiments.md`](../../../writeup/record/experiments.md), E-553.
The question: what does a user see who runs Julia with `--compile-by-facts=all` on packages as they are?
The setting: [facts §13.2](../../../writeup/reference/facts.md#132-the-setting-all), [compiler §2.5](../../../writeup/reference/compiler.md#25-the-setting-all).

## The build

julia `next` 2887db21bf: the merge of `e547` (321f1c5d39), the memo off by default (63d090b06d), the setting `all` with its system image `sysfacts` (902ce667a6, 0bc0795d72, 2887db21bf), Base's internals owner-only with the census's names `public` (a268ec0f54).

## How to run

```
source env.sh
experiments/implementation/e553/run.sh start 3        # an empty session: vanilla, product, all
experiments/implementation/e553/run.sh precompile     # the first precompile of upstream CSV and DataFrames under all
experiments/implementation/e553/run.sh check          # upstream's session digests: product against all
PYENV=<python with pandas> experiments/implementation/e553/run.sh session 3
experiments/implementation/gates/run_all.sh julia-next > experiments/implementation/e553/logs/gates.log
julia-next/julia --startup-file=no --project=TraitWorld TraitWorld/test/runtests.jl > experiments/implementation/e553/logs/suite.log
```

## Results (2026-12-05, julia `next` 6555e72160)

On the shared machine (128 cores), the others' load 11 to 22, one thread, `env.sh`'s limits.

**The checks** (`logs/gates.log`, `logs/suite.log`): the gates 97 and 9 pass; the library's suite passes (121 testsets). On the way, `n36_library_deep` failed at a268ec0f54: closing Base's internals in the product setting made calls of them from the library's code facts, with edges into Base's plain code at abstract signatures, and took 42 of the library's 350 facts instances out of the deep class (`lib_culprits.jl` lists the culprits: `isType(::Any)`, `to_tuple_type(::Any)`, `invoke_in_typeinf_world(::Any, …)` and the like, all plain). The rule's fix, 4a39b676e4: ownership makes a call a fact only where the owner's code is compiled by facts (facts §3). Then 9 are outside, as before.

**(1) An empty session's start** (`logs/start.log`; three interleaved rounds after a warm-up):

| Setting | Start | Peak memory |
|---|---|---|
| vanilla v1.13.2 | 0.17 s | 137–142 MB |
| the product setting (`sys`) | 0.18 s | 136–144 MB |
| `--compile-by-facts=all` (`sysfacts`) | 0.22–0.23 s | 175–185 MB |

- `all` loads `sysfacts.so`; a child given `-J sys.so` by `julia_cmd()` loads it too.
- The start compiles one signature, `TextDisplay(::PipeEndpoint)` (12.7 ms; stdout is a pipe here). At 2887db21bf it compiled four more: the compiler's plain calls into Base, whose plain code the writer under `all` had kept without machine code. 6555e72160 compiles an instance plainly too where plain code reached it while the image was written.
- The images: `sys.so` 212.7 MB, `sysfacts.so` 289.8 MB (257.6 MB before 6555e72160).

**(2) The first precompile under `all`** (`logs/precompile.log`): upstream CSV, DataFrames and their dependencies, 38 packages, in 73 s (the product setting's, the same hour: 36 in 79 s), the REPL among them (28 s); the session 149 s wall, 1.8 GB peak. The caches: 64 files, 238 MB in `compiled/v1.13-facts`. The product setting's 3,208 files are untouched (count and newest time equal before and after). The next `using CSV, DataFrames`: 0.87 s under `all`, 1.22 s in the product setting.

**(3) G1 on packages as they are** (`logs/check.log`): `forks/scripts/session_check.jl` with upstream's packages gives equal digests at 26 steps under `all` and in the product setting.

**(4) The interactive session** (`logs/session.log`; one warm-up per setting, then 3 runs; the minimum and the median):

| Setting | Wall | Start | Imports | The steps |
|---|---|---|---|---|
| pandas 3.1.2 | 0.587–0.588 s | 0.02 s | 0.22 s | 0.300–0.302 s |
| plain Julia (vanilla v1.13.2), upstream's packages | 13.84 s | 0.61 s | 0.96–0.98 s | 12.16–12.18 s |
| `--compile-by-facts=all`, the same packages as they are | 8.18–8.29 s | 0.81–0.84 s | 0.68–0.72 s | 6.60–6.62 s |

By step (median, `all` against plain Julia): read 1.22 against 3.35 s, show 0.48 against 1.29, sort 0.76 against 1.36, join 0.35 against 1.69, write 0.21 against 0.51, groupby-combine 0.38 against 0.85; about equal: describe 1.27 against 1.27; slower: the REPL's start 0.84 against 0.61, the user function 0.36 against 0.32, select-filter 0.25 against 0.21, the later describe and groupby steps by 10 to 20 ms.

**What it does not model:** one session of one data workload; packages from two authors' ecosystems only; run-time speed of type-unstable code (no benchmark suite here); the machine's load 11 to 22.
