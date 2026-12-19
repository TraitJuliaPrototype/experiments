# W-195a review: the probes of the review of the oracles (`tools/oracles/`)

The probes of [the review of W-195a](../../../writeup/reviews/2026-12-19-w195a.md), the oracle tool of experiments
`w195a` a4cbad1e. Julia `next` b56b254372 (`julia-next`), vanilla 45b6d15e34, julia `m305` 46468e4086 (`wt/m305-julia`,
for the m305 review's probes); TraitWorld 929d206. Compute node csp14c01, QoS standby; one run each. Depots:
`wt/w195a-review-depot/<label>`.

## How to run

From the workspace root (each script names its job):

    tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- bash experiments/implementation/w195a-review/round1.sh
    tools-local/onnode.sh -c 4 -m 16G -t 0:01:00 -- bash experiments/implementation/w195a-review/restart.sh 1   # cut by Slurm
    tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- bash experiments/implementation/w195a-review/round2.sh      # steps 2 to 4
    tools-local/onnode.sh -c 2 -m 8G -t 0:10:00 -- bash experiments/implementation/w195a-review/missed.sh

- `round1.sh`: `p308x.jl` and `p308b.jl` on next and vanilla; `p308pkg.jl` under the record oracle's session three
  ways (the callee `pkgs/P308h` from its image, `--pkgimages=no`, `--compiled-modules=no`); the record oracle's session
  on five of the m305 review's cases (`../m305-review/run_case.jl`) on julia `m305`; four tests of `lim.sh`.
- `restart.sh`: the record oracle on eleven cases (the corpus first, one at a time): step 1 in a job of one minute,
  which Slurm cut at its time limit; step 2 the same command again; step 3 a clean run (another `OUT`); step 4 the same
  `OUT` with `julia-vanilla`. `rr-first/` is an earlier run of the ten cases without the corpus, which ended inside its
  minute.
- `missed.sh` (and `round2.sh`'s first part, before the fix of `p_missed.jl`): calls the runtime makes for a statement
  (`modifyfield!`'s operator, a task's body) under the record oracle.

## Results (2026-12-19)

| Probe | Result | Log |
|---|---|---|
| `p308x` on next | `ft2`'s code calls `j_h_195`, the only compiled instance of `h`, `h(::Function, ::Float64)`; its optimized code `(_2)(_3)`, a generic call; `ft2` allocates 32 bytes a call, the specialized control 0; `ft2`'s bits `nodyncall true`; its row 5 a fact, `below 0`, target `h(::typeof(sin), ::Float64)` (no code) | `p308x-next.log` |
| `p308x` on vanilla | the same code: `h(::Function, ::Float64)` compiled, `(_2)(_3)`, 32 bytes against 0 | `p308x-vanilla.log` |
| `p308b` on next | `occursin(::String, ::AbstractString)`: `call Base.firstindex(_3)`; `register_error_hint(::Any, ::Type)`: `call (Core.typename)(_3)`; `datatype_pointerfree`: `call Base.invoke(…)`; `tail(::NTuple{39, Vector{Any}})`: `call Core._apply_iterate(…)`; `_searchindex` at the signature tried: no such statement | `p308b-next.log` |
| `p308b` on vanilla | the same but `datatype_pointerfree` (no `invoke` there) | `p308b-vanilla.log` |
| `p308pkg`, `h` from its image | **no line** at `ft2` | `p308pkg-image.log` |
| `p308pkg`, `--pkgimages=no` | **no line** at `ft2` | `p308pkg-pkgimagesno.log` |
| `p308pkg`, `--compiled-modules=no` | 1 line: `below Main.ft2 … invoke … P308h.h(::Function, ::Float64)` | `p308pkg-source.log` |
| the m305 review's cases on julia `m305` (`inl_a`, `inl_fault2`, `constleft`, `foldplain`, `alt`) | 14 lines each, none at `Main` (the call left past the member bound is a dynamic row) | `m305rec-*.log` |
| `lim.sh` 1: a Julia that allocates without end, 2 GB | killed at the memory limit, at a peak of **10,376 MB** | `limtest.log` |
| `lim.sh` 2: two children of a shell, 8 s | killed at the time limit; 0 survivors | `limtest.log` |
| `lim.sh` 3: a child in a session of its own (`setsid`), 8 s | the session killed; **the child still running** 37 s after its start (`limtest.log`'s `survivors: 0` was counted after the review killed it) | `limtest-escape.log` |
| `lim.sh` 4: such a child Julia holding 3.3 GB, 2 GB and 40 s | not killed at the memory limit (not counted); killed at the time limit; **the child still running** at 51 s | `limtest-escape.log` |
| restart: step 1 cut, step 2 again, against step 3 clean | the same verdict, `record.fails` equal; the counts differ by 8 code instances (run to run) | `job-round2.out`, `rr-restart/`, `rr-clean/` |
| restart: step 4, the same `OUT` on julia-vanilla | the record oracle not run again (`.done`); the summary's heads say vanilla, the verdict is next's | `rr-restart/summary.md` |
| `p_missed`: `@atomic a.x += 1`; a task's body | no generic call in either's LLVM for the operator; the task's body is called by the runtime; `nodyncall true` both; no line | `missed.log` |
