# E-547: Base, the standard libraries and the compiler compiled by facts

The registry row: [`writeup/record/experiments.md`](../../../writeup/record/experiments.md), E-547 (work item W-172).
The question: can Base, the standard libraries and the compiler be compiled by facts at no cost that
rules it out, so that a cache across sessions keyed by content would cover a session's code?

## The build

Julia branch `e547` on `next` 7fdfa7e0f8, in the tree `wt/w171-julia`. It is an experiment and is not
merged. Four commits:

| Commit | What it adds |
|---|---|
| 01fa5c9dd0 | `JULIA_COMPILE_BY_FACTS_OUTPUT=1` keeps the test bed on while an image is written; `JULIA_COMPILER_BY_FACTS=1` under the test bed makes the compiler's modules neutral; `jl_mi_policy_clear` |
| 7f20eaae41 | the image writer reaches its list of method instances as the runtime reaches them: by facts under the test bed |
| 0eaa3e3d7e | the build mode `JULIA_COMPILER_BY_FACTS=2`: a dynamic call into the compiler runs its plain code, so the plain compiler writes the facts compiler into the image |
| 974eab6be7 | the compiler's functions that it neither exports nor declares `public` are owner-only (the module option `owner_only`); the interface other interpreters and lattices extend is declared `public`; with `E547_OWNER_ONLY_TYPES` set, the constructor of such a module's own type is owner-only too |

The images come from the tree's `sysbase.so`, by the last image stage's own command (`image.sh`, which runs `gen.jl`, which then runs `contrib/generate_precompile.jl`):
- `sysfacts.so`: under the test bed; Base and the standard libraries compiled by facts, the compiler plain;
- `syscbf.so`: the same, and the compiler compiled by facts (the build mode);
- `syscbf3.so`: as `syscbf.so`, with `E547_OWNER_ONLY_TYPES=1`.

## The settings

| Label | Julia | Image | Environment |
|---|---|---|---|
| V | vanilla v1.13.2 | its own | — |
| P | `e547` | `sys.so` | the product setting |
| A0 | `e547` | `sys.so` | `JULIA_COMPILE_BY_FACTS=1` (the test bed, with no image of its own) |
| A1 | `e547` | `sysfacts.so` | `JULIA_COMPILE_BY_FACTS=1` |
| C1 | `e547` | `syscbf.so` | `JULIA_COMPILE_BY_FACTS=1 JULIA_COMPILER_BY_FACTS=1`; on 974eab6be7 the compiler is owner-only (C2) |
| C3 | `e547` 974eab6be7 | `syscbf3.so` | as C1, and `E547_OWNER_ONLY_TYPES=1` |

## How to run

```
source env.sh
tools-local/build.sh wt/w171-julia
experiments/implementation/e547/image.sh wt/w171-julia sysfacts
experiments/implementation/e547/image.sh wt/w171-julia syscbf cbf
E547_OWNER_ONLY_TYPES=1 experiments/implementation/e547/image.sh wt/w171-julia syscbf3 cbf
SETS="V P A0 A1 C1 C3" experiments/implementation/e547/run.sh wt/w171-julia <label> 3
```

- `run.sh` times an empty session's start and memory (`/usr/bin/time`) and runs `workload.jl`, in interleaved rounds, on one thread.
- `workload.jl` defines 40 new parametric structs and 80 new functions. Their first calls run Base at the new types: comprehension, `reduce`, `map`, `filter`, `Dict`, `sort!` and `string`. The batches `b1` and `b2` are timed after a warm-up batch, so their time is inference, optimization and code generation of new code. It has no packages. `E547_G2=1` also counts the instances `b1` makes, by policy and deep G2.
- `compinv.jl`: the compiler's instances valid before loading upstream CSV and DataFrames (`forks/env_upstream`), and how many the load ends, by policy.
- `count_cis.jl`: the instances an image holds, by policy, with and without machine code.
- The hot dynamic calls: `JULIA_DISPATCH_PROFILE=1 E547_N=20` with the workload (`logs/dprof-*.log`).

## Results (2026-12-04)

The machine had 128 cores. The others' load was 5 to 12, except round 1 of `r2`, which ran at 40.

**(1) An empty session's start and memory** (`logs/r1-start.log`, `logs/r2-start.log`; three rounds each):

| Setting | Start | Peak memory |
|---|---|---|
| V | 0.18–0.20 s | 123 MB |
| P | 0.19–0.49 s | 129 MB |
| A0 | 25.8–26.2 s | 587–618 MB |
| A1 | 0.44–0.54 s | 168–174 MB |
| C1 (compiler by facts) | 0.86–0.87 s | 199–201 MB |
| C2 (owner-only) | 0.86–1.03 s | 187–190 MB |
| C3 | 0.69–0.72 s | 190–195 MB |

The images hold, by policy (`logs/count-cis.log`, on 0eaa3e3d7e):
- `sys.so`: 29,096 plain instances with machine code.
- `sysfacts.so`: 24,512 facts instances with machine code, and 14,954 plain ones.

The first `sysfacts.so` was written before commit 7f20eaae41. It held only 6,046 facts instances with machine code. A session on it still took 25 s: the image writer had compiled its list plainly, so `Base.__init__` and the parser were compiled again at every start (`logs/trace-start-sysfacts.log`).

**(2), (3) The workload, the mean of `b1` and `b2` per round** (ms; `logs/r1-work.log`, `logs/r2-work.log`). The ratio is against A1, in the same round:

| Round | V | P | A0 | A1 | C1 | C2 | C3 |
|---|---|---|---|---|---|---|---|
| r1/1 | 3301 | 3276 | 3364 | 3353 | 10399 (3.10) | | |
| r1/2 | 3302 | 3236 | 3385 | 3385 | 10183 (3.01) | | |
| r1/3 | 3299 | 3240 | 3354 | 3285 | 10146 (3.09) | | |
| r2/1, load 40 | 3748 | 3336 | | 3670 | | 8067 (2.20) | 5687 (1.55) |
| r2/2 | 3621 | 3790 | | 3296 | | 7754 (2.35) | 5577 (1.69) |
| r2/3 | 3278 | 3268 | | 3300 | | 7764 (2.35) | 5495 (1.66) |

Every run gave the same results (digest `45c817f6`).

**The compiler compiled by facts at run time cannot start itself.** With no facts code for itself in the image, every call into the compiler asks for it to be compiled. That fails while inference is already running, and the call falls back. An empty session had not started after 15 minutes on one thread (`logs/try-cbf-empty-t1.log`). With four threads it deadlocked on the inference lock (`logs/try-cbf-sysso.log`). So the facts compiler is written into the image by the plain compiler (commit 0eaa3e3d7e).

**The dynamic calls** (the 40 most-called callees, workload with N = 20; `logs/dprof-*.log`):

| Setting | Dynamic calls |
|---|---|
| A1 (compiler plain) | the most-called callee 0.5 M |
| C1 | 129 M |
| C2 | 87 M |
| C3 | 52 M |

- **In C1:** the compiler's internal helpers called with arguments typed `Any` are hot: the IR walk (`_useref_getindex`, `_advance`, `userefs`, `iterate`, `UseRef`), `argextype`, `singleton_type`, and constructors (`RTEffects`, `UseRefIterator`).
- **In C3:**
  - Base's open functions called with an argument typed `Any`: `setindex!` on `Vector{Any}` (10.0 M), `isexpr`, `unwrap_unionall`, `ismutationfree`, `indexed_iterate`, `ismissing`, `!`, `==`;
  - Core's constructors: `Const`, `Pair`, `SSAValue`;
  - the public lattice functions `widenconst` and `ignorelimited`.

**(4) The compiler's instances that loading upstream CSV and DataFrames ends** (`logs/r2-compinv-plain.log`, `logs/r1-compinv.log`, `logs/r2-compinv.log`):
- vanilla: 122 of 4,637;
- P: 132 of 5,935;
- A0 (the test bed, the compiler plain): 132 of 5,930;
- C1: 0 of the 3,919 facts instances;
- C3: 0 of the 4,890 facts instances.

In C1 and C3 the plain twins, which those settings do not run, still lose 132.

**(5) Deep G2 among the instances `b1` makes** (`logs/r1-g2.log`, `logs/r2-g2.log`):
- P: 3,739 of 3,961 plain (94.4 %);
- A1: 4,187 of 4,187 facts and 401 of 401 plain (100 %);
- C1 and C3: 4,189 of 4,189 facts (100 %).

**Against the row's criteria:**
- (1) passes. A1 starts in 0.44–0.54 s, within 2× of P's 0.19–0.49 s.
- (3) falls between the two branches. C3 is 1.55–1.69× A1: neither within 1.3× nor above 2×.
- (5) is not under half. All the workload's new instances are deep G2.

## What it does not model

- Packages. The workload is code without packages, and the counts of (4) are the compiler's only.
- A cache across sessions. (5) counts what such a cache could key by content; nothing is stored.
- Other interpreters (Cthulhu, Enzyme, JET). The `public` list is a guess at the interface they extend.
- The product setting on `syscbf.so`. A session there does not start in reasonable time: the image's compiler instances keep the cached policy "the caller's", and the image lacks some plain code. It is an artifact of the experiment's switches.
