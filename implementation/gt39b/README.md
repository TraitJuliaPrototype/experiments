# gt39b: what the package check costs at precompile time (E-654)

`TableCore` and `ODECore` precompiled three times per arm (`../fts3/gt39.sh r1 heads bounds`, one compute node csp14c01, load 4 to 5
of 128, 4 cores, QoS standby, julia `next` d5d6167518). `../fts3/gt39.sh` has a new setting `bounds`; `heads` and `fts3` work as before.
`GT39_SEQ` (set by the setting) gives the sequence of arms in `../fts3/gt39.jl`; each precompile is `Base.compilecache` in a process of its own.

## What ran

| arm | library | mode | result |
|---|---|---|---|
| plain | `unified` 47e4f2b | no check | ran, 3 runs |
| present check | `unified` 47e4f2b | `JULIA_TW_PACKAGE_CHECK=<module>`: warn mode | ran, 3 runs |
| bounds engine | `ne2` 97924bc, `JULIA_TW_ENGINE=bounds` | same knob: warn mode | **the precompile fails, both cores** |

The bounds engine's first check calls `install!()` (`bounds.jl:899`): it redefines `Compiler.conditional_change` with `Core.eval`.
In a precompile process that is refused: `Evaluation into the closed module Compiler breaks incremental compilation`
(`logs/gt39-tables-bounds-r1.txt`, `logs/gt39-odecore-bounds-r1.txt`; `grep 'closed module'`). Warn mode does not help: the error
is raised before any verdict. The new engine as built cannot run at a module's end while a package precompiles. That needs a change
in the library or Julia (the comment at `bounds.jl:889` says: "What moves into the compiler"), so it is not done here.

## Proxy for the engine's cost: `cold.sh`

A fresh process, the library loaded from its image, `check_bounds(M)` called three times with Julia's compile time (`cold.jl`, `logs/cold-*-r1-*.txt`).
The first call is what a precompile process would pay: the engine's code compiled in that process.

## Results

Precompile wall times in s (three runs), image = the package's pkgimage in bytes.

| core | arm | runs (s) | image | against plain |
|---|---|---|---|---|
| TableCore | plain | 3.1, 3.0, 3.0 | 1.36 MB | 1 |
| TableCore | present check | 10.4, 10.4, 10.4 | 1.63 MB | 3.4x |
| TableCore | bounds engine | fails (above) | | |
| ODECore | plain | 6.0, 5.9, 6.1 | 3.77 MB | 1 |
| ODECore | present check | 55.9, 55.9, 56.0 | 5.83 MB | 9.3x |
| ODECore | bounds engine | fails (above) | | |

The bounds engine's check alone (proxy, three fresh processes each; the three runs agree within 0.3 s):

| core | call 1, cold | of which compiling | call 2 | of which recompiling | call 3 |
|---|---|---|---|---|---|
| TableCore | 26.2 to 26.5 s | 26.1 to 26.4 s | 3.6 s | 3.5 s | 0.01 s |
| ODECore | 31.2 to 31.4 s | 29.2 to 29.3 s | 9.8 s | 8.5 s | 0.02 s |

An estimate of the precompile time with the bounds engine, if `install!` could run there: plain + cold call, about 29 s for `TableCore` (9.6x)
and about 37 s for `ODECore` (6.2x). Not measured in a precompile.

- Nearly all of the check is compiling the engine's own code in the process (99 % at `TableCore`, 94 % at `ODECore`). The cold figure is paid in every precompile.
- The second call recompiles (3.6 s, 8.5 s): `install!` invalidates code compiled before it. Only the third call is the warm 0.01 s.
- Verdicts: `TableCore` 21 entries, 11 pass, 3 refused, 7 not yet; `ODECore` 128 entries, 45 pass, 4 refused, 79 not yet (as E-651).
- The present check here: `TableCore` 10.4 s, `ODECore` 55.9 s (E-582 measured 69.5 s on another day and load).
- `ODECore`'s entries cost nothing like 38x warm in this proxy; the proxy's cold cost is dominated by compiling, not by the pass.
