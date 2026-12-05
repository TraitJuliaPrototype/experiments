# W-184: a split table's miss, and the targets ahead (compiler §7.3, C-39 retired; E-557)

- `miss.jl`: a script, no image: a trait with 64 members, `total` over boxes; each member's `area` compiled first.
- `pkgs/SplitA`: the same in a package; `SplitB`: with each target precompiled by hand; `SplitC`: `SplitA` built
  with `JULIA_TW_AHEAD=0`; `PlainA`: the plain twin, an abstract type with 64 subtypes.
- `image.jl <pkg>`, `plain.jl`: the first call over 64 types, and again (one run).
- `steady.jl`: the call again over 20,000 runs, and a profile; `allocs.jl`: what it allocates.

    julia --project=TraitWorld experiments/implementation/w184/miss.jl
    julia --project=experiments/implementation/w184/env experiments/implementation/w184/image.jl SplitA
    julia --project=experiments/implementation/w184/env experiments/implementation/w184/plain.jl

| Date | Build | First call over 64 types | Again |
|---|---|---|---|
| 2026-12-05 | julia `next` cb2b43514a; a compute node | script 451–454 ms (7.5 ms per type; `trace.txt`: `_split_pointer` 4.3 ms each); `SplitA` before the targets ahead 453–455 ms, `SplitC` 446 ms; `SplitB` 0.57–0.66 ms; `SplitA` with the library's targets ahead (TraitWorld ac5a949) 0.63–0.79 ms; `PlainA` 0.14–0.15 ms (vanilla 0.13–0.21 ms) | 150–190 µs; `PlainA` 57–87 µs |

Steady state (`steady.jl`, 3 rounds): through the table 20.9–22.4 ns a call, no allocation; `PlainA`'s dispatch 71.0–84.3 ns, 1,024 bytes per 64 calls. The single run's "again" column is noise.

The image: `SplitA` 1.74 MB with the targets, `SplitC` 0.66 MB with compiling ahead off. For current numbers:
[the evidence](../../../writeup/design/evidence.md) (E-557).
