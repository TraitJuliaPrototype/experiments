# W-176: the evidence on the head, and where the trait forks' session spends its time

The registry rows: [`writeup/record/experiments.md`](../../../writeup/record/experiments.md):
- E-550: the ODE port, the unrelated loads, the session against pandas and plain Julia;
- E-551: the images' inlineable instances.

The current numbers are in [the evidence](../../../writeup/design/evidence.md). This README is how they were taken and what the profiles say about the session.

## The builds

- julia `next` 7fdfa7e0f8, TraitWorld `unified` 0f54043, forks `unified` a3a37d6.
- Plain Julia: vanilla v1.13.2 (juliaup's 1.13.2 for the session). Python 3.13 with pandas 3.1.2.
- Product setting, strict mode off, one thread. The machine's 128 cores; the others' load 4 to 9.

## The session (E-550; `session-w176.log`, `forks/scripts/measure_session.sh`, 5 runs)

| Setting | Whole session | Start | Imports | Steps | Exit |
|---|---|---|---|---|---|
| pandas | 0.62–0.63 s | 0.02 | 0.26 | about 0.30 | 0.04 |
| the trait forks | 2.30–2.32 s | 0.58–0.61 | 0.89–0.91 | 0.70–0.72 | 0.10 |
| plain Julia, upstream's packages | 13.54–13.64 s | 0.58 | 0.68–0.69 | 12.17–12.24 | 0.11 |

### Start: plain Julia's

- The forks' start equals plain Julia's (0.58–0.61 s against 0.58 s): Julia's process start and its REPL.
- Under `TERM=dumb` the REPL compiles its plumbing at the first input. An empty prompt compiles the same 29 instances on vanilla (181 ms) as on `next` (226 ms; the difference is GT-9's code generation).

### Imports: 0.21 s more than upstream's on vanilla

Measured with `w121/load_profile.jl` (`load-profile-forks.log`, `load-profile-upstream-vanilla.log`). Loads timed alone, three runs:

| Package | the forks on `next` | upstream on vanilla |
|---|---|---|
| TraitWorld | 0.055 s | — |
| Tables | 0.021–0.023 s | (loaded by CSV) |
| CSV | 0.175–0.179 s | 0.208–0.212 s |
| DataFrames | 0.498–0.502 s | 0.389–0.417 s |

- The forks' CSV loads faster than upstream's.
- DataFrames' extra time is the membership walk, about 15 % of its profiled load (`walk-profile-dataframes.log`).
- It walks the 18 memberships of one loop in CSV's InlineStrings extension (`Vector{S}` and `Vector{Union{S, Missing}}` in `TextColumn{S}`). They are activated by DataFrames' load, which brings InlineStrings.
- Each membership replays the same 252 methods (`methods_at_set.jl`). 81 % of the walk is the replays' scans of method tables (`walk-profile-dataframes-2.log`): [PE-35](../../../writeup/record/performance-explorations.md).
- By member class (`walk_by_member.jl`): 99 % of DataFrames' replays are of members of another image's types. At the ODE port's load, 83 % are of members of the declaring package's own types (open issue 255).
- The scan also keeps dispatch's interferences and fast-path bits. So no rule about code can skip it; walking a load's memberships together can (PE-35).

### Steps: 137 compiles, 695 ms traced

From `session-fk.trace` and `image_reach.jl` (`image-reach-fk.log`):

| Class | Compiles | Traced |
|---|---|---|
| no image holds an instance (the REPL's plumbing among them) | 34 | 280 ms |
| at a type made in the session (Main's closures, the REPL's types) | 51 | 252 ms |
| an image holds it with inferred code and no machine code | 52 | 163 ms |

- **The REPL's plumbing** (47 compiles, 302 ms, across the first two classes) is plain Julia's under `TERM=dumb`.
- **Instances kept without machine code:** small methods of Base at the session's types, kept for inlining. A run-time site of facts code calls them on their own.
  - Compiling every such instance into the images removes the class, at +17 % system image and +31 % package caches (E-551; PE-32).
- **Base's methods at closure types:** 39 compiles, 130 ms (`indexed_iterate`, `getproperty`, `Pair`).
  - One instance per closure type, with Base compiled by facts too (`pairs.jl`, `pairs-*.trace`; PE-36).
- **The rest is the session's own code:** the user's functions in `ByRow`, `DataFrames.normalize_selection` at the session's selection, CSV's writer closures.

## The unrelated loads (E-550; `whoends.jl`, `whoends-forks.log`, `vcat_cause.jl`)

- Of the nine loads after the forks' work, StatsBase's ends 122 of CSV's instances. It does so through SparseArrays' `vcat(X1::Union{Number, AbstractVecOrMat{<:Number}}, X...)`, which wins at `vcat(::Int64, ::Vector{Int64})`.
- Distributions ends Statistics' through `reduce_first`; CairoMakie ends PrettyTables'.
- Open issue 19.

## How to run

```
source env.sh
(cd forks && PATCHED=$PWD/../julia-next/julia JULIA_LOCK=<a writable file> scripts/measure_session.sh 5 "py up-stock fk-patched")
(cd forks && W121_CALLBACKS_LAST=1 W121_PROFILE=1 ../julia-next/julia --project=env_forks ../experiments/implementation/w121/load_profile.jl TraitWorld Tables CSV DataFrames)
(cd forks && ../julia-next/julia --project=env_forks ../experiments/implementation/w176/walk_profile.jl TraitWorld Tables CSV DataFrames)
(cd forks && JULIA_MEMBERSHIP_LOG=1 ../julia-next/julia --project=env_forks ../experiments/implementation/w176/walk_by_member.jl TraitWorld Tables CSV DataFrames > out 2> log; python3 ../experiments/implementation/w176/walk_by_member.py out log)
(cd forks && ../julia-next/julia --project=env_forks ../experiments/implementation/w176/image_reach.jl <trace> CSV DataFrames Statistics)
```

`measure_session.sh` takes its lock at `/tmp/claude-1000/` by default. On this machine that directory is another user's, so `JULIA_LOCK` (and `JULIA_GATE`) name a writable file.
