# E-551: the inlineable instances an image keeps without machine code

The registry row: [`writeup/record/experiments.md`](../../../writeup/record/experiments.md), E-551 (work item W-176; performance exploration PE-32).

## The question

The trait forks' REPL session compiles 137 instances (695 ms). After the imports, 52 of them (163 ms) already have an instance in a loaded image, with inferred code and no machine code (`../w176/image_reach.jl`, `../w176/image-reach-fk.log`):
- 24 in the system image;
- 28 in the packages' images.

They are small methods of Base at the session's types: `copy(::Vector{Bool})`, `getindex(::Vector{Float64}, ::Int)`, `length(::StringVector{DataString})`, `indexed_iterate(::Pair{Any, Bool}, ::Int)`.

**Why.** The image writer gives an instance machine code only where one of these holds (`enqueue_specialization!`, `Compiler/src/precompile.jl`):
- it was compiled while the image was built;
- it is marked to precompile;
- it cannot be inlined.

A small instance is inferred so that its callers can inline it. It is kept for that and gets no machine code. A run-time site of code compiled by facts calls it on its own, so the session compiles it. The workload cannot cover it: an instance the workload had called dynamically would have been compiled and kept.

**Asked:** if the writer compiles every instance it keeps, do these compiles go, and what does it cost?

## The build and the arms

- julia `e547` 75bff41b58 (`wt/w171-julia`): b5af4340ea with the switch `JULIA_IMAGE_COMPILE_INLINEABLE=1`. Set while an image is written, every instance the image keeps with inferred code is compiled. The runs used the working tree before the commit; the logs name b5af4340ea.
- forks `unified` a3a37d6, TraitWorld `unified` 0f54043. Product setting, one thread, the site memo off (`JULIA_SITE_MEMO=0`).
- Each arm writes the packages' images into a depot of its own (`.julia-depot-e551-<arm>`), stacked on the workspace's depot for the sources.
- The 19 standard libraries' images of the Julia tree were written by the build, without the switch, in every arm.

| Arm | System image | Packages' images |
|---|---|---|
| off | `sys.so` | written as they are |
| on | `sys.so` | written with the switch |
| onsys | `sysinl.so`, written with the switch (`image.sh`) | written with the switch |

## How to run

```
source env.sh
tools-local/build.sh wt/w171-julia
experiments/implementation/e551/image.sh wt/w171-julia sysinl
experiments/implementation/e551/run.sh off 3
experiments/implementation/e551/run.sh on 3
IMAGE=$PWD/wt/w171-julia/usr/lib/julia/sysinl.so experiments/implementation/e551/run.sh onsys 3
```

`run.sh` precompiles the forks' environment (timed), measures the caches, runs the session once traced (`--trace-compile`), then three times untraced (`forks/scripts/measure_session.sh`). `image_reach.jl` classes a trace's compiles by what the loaded images hold.

## Results (2026-12-05)

The machine had 128 cores; the others' load was 5 to 9.

**The compiles of the class go** (`logs/session-*.trace`, `logs/image-reach-*.log`; one traced session per arm):

| Arm | Compiles | Traced time | With inferred code in an image, no machine code |
|---|---|---|---|
| off | 142 | 778 ms | 53 (178 ms) |
| on | 112 | 693 ms | 24 (77 ms): the system image's |
| onsys | 81 | 628 ms | 0 |

What remains in onsys:
- the session's own types: Main's closures, `ByRow` at them, the REPL's types (48, 224 ms);
- instances no image holds (33, 403 ms): the REPL's plumbing under `TERM=dumb` and CSV's writer closures among them.

**The cost** (`logs/run-*.log`, `logs/image-sysinl.log`, `wt/w171-julia/tw-build.log`):

| | Without the switch | With it |
|---|---|---|
| the system image | 212.4 MB | 248.9 MB (+17 %) |
| writing it (one thread) | 124 s | 153 s (+24 %) |
| the forks' 42 packages' caches | 233 MB | 304 MB (+31 %) |
| precompiling them | 171 s wall, 377 s CPU | 217 s wall, 562 s CPU |

**The untraced sessions barely move** (three runs each):
- the whole session: off 2.38–2.41 s; on 2.36–2.40 s; onsys 2.35–2.36 s;
- the steps after the imports, by median: show 50 → 17 ms, describe 34 → 7 ms, groupby 27 → 9 ms, the user function 121 → 102 ms (off → onsys);
- `join` went from 91 to 237 ms. Split by marks (`logs/join-marks.log`):
  - the call itself takes 11 ms in onsys against 29 ms in off;
  - displaying the joined table takes 3 to 209 ms between runs of the same arm.
- So the display is the harness's variance, not the switch. No collector pause falls in the step (`logs/gc-join.log`), and under the profiler the step takes 52–63 ms against 88–90 ms.

## Against the row's criterion

- The compiles of the class go.
- The cost is above 10 % of the images' size: 17 % for the system image and 31 % for the packages' caches.
- So the switch is not proposed for `next`.

## What it says about the design

- **Code compiled by facts calls on its own what plain code inlines.** A run-time site in facts code calls small methods of Base that plain code compiled at known types would inline. Images keep those instances only for inlining.
- **Plain Julia has the same pattern at its own dynamic calls** (PE-32). The facts mode has more such calls.

A narrower rule follows from the design, not from the case: the writer compiles the inlineable instances only of the functions that a run-time site of the image's facts code names. The site's function is known even where its arguments are not. That rule is recorded in [PE-32](../../../writeup/record/performance-explorations.md); it is not built.

## What it does not model

- Other sessions or ports. The 24 of the system image are this session's.
- The narrower rule's size.
- Machine code loaded lazily from a larger image: the onsys imports are 0.82–0.84 s against 0.87–0.92 s, within the runs' spread.
