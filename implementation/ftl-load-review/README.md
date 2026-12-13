# The review of the activation's load cut (FT-L, open issue 284)

Probes and a tool for [the review](../../../writeup/reviews/2026-12-13-activation-load-cut.md) of the cut on julia
`ftl-load` 74a0275593 ([the plan](../../../writeup/plans/2026-12-13-activation-load-cut.md)). Each probe runs in fresh
processes under the cut's masks (`FTL_CUT`, `jl_set_membership_activation_cut`: bit 1 a variable replay of a
(member, set) once, bit 2 none at the image's own sets, bit 4 a walk of a (member, set instance) once, bit 8 no walk of
a member whose outermost type the image defines), with the packages loaded as images, and once declared in the session
as the reference.

## How to run

After `source env.sh` and `ulimit -c 0`, on a compute node (`tools-local/onnode.sh -c 4 -t 1:00:00 -- bash <script> <label>`):

| Script | What |
|---|---|
| `run_all.sh <label> [tree]` | every probe below, one job; `logs/summary-<label>.txt` |
| `run.sh`, `r.jl` | R1, R2, R4, R5, R6 under masks 0 5 15 2 8, and R2s, R4s, R5s, R6s in a session; `diag.jl`: RB's edges |
| `run7.sh`, `r7.jl` | R7 |
| `run8.sh`, `r8.jl` | R8, R9, R10 |
| `run11.sh`, `r11.jl` | R11 |
| `run12.sh`, `r12.jl` | R12 |
| `statediff/run.sh <label> [tree] [masks]` | after `using TraitWorld` and the ODE port's load, every method's dispatch state (`dispatch_status`, the interference list) under each mask (`dump.jl`), compared with the walk in full (`compare.jl`) |
| `statediff/harm.sh <label>` | of the fast paths the cut leaves set at the ODE port's load, those that are wrong (more than one match at the method's own signature, with the walk in full) |
| `statediff/selftest.sh <label>` | the tool on R8's and R9's packages, where it must find `g8(::RX8)` |

The packages (`pkgs/`): `RD` the earlier image (sets and methods at them); `RA`, `RA3`, `RA8`, `RAa`, `RAn` an image whose
own type joins RD's sets (part 4's case); `RA2`, `RA9` an image with a set of its own and an older member (part 2's
case); `RB`, `RC` images compiled without the others; `RA12` two older sets met through an image's type, and an image's
set that joins an older one.

## The probes

| Probe | Case | What decides it |
|---|---|---|
| R1 | RB (calls at RD's set through `Vector{RX}`, compiled without RA) loads after RA | RB's edge on the set's memberships (`Core.implements`, count 0) |
| R2, R2s | the same, RB before RA | the same edge, ended by the membership's method |
| R4, R4s | the session redefines RA's `g(::MA)` (as Revise does) | the insertion's search for the entry it replaces |
| R5, R5s | the session redefines RA2's `vb(::Vector{AX}, ::Int)` | the same |
| R6, R6s | P6 with the set's method the only one of its function | the insertion's search for the methods it shadows |
| R7 | R6, then RC (compiled without the session's method) validated | `verify_call`'s fast path |
| R8 | RA8's `M8{T}` joins `RX8`; `g8(::M8)` and `g8(::M8{Int})`; call at `M8{Float64}` | dispatch's fast path (`ml_matches_visitor`) on `g8(::RX8)` |
| R9 | RA9's set `AX9`, `Int` joins; `vb9(::Vector{AX9}, ::Union{Int,Int8})` and `(…, ::Int8)`; call at `(Vector{AX9}, Int)` | dispatch's fast path on `vb9(::Vector{T}, ::T)` |
| R10 | RAa's `Ma` joins `RXa`; `ga(::Ma, ::Any)` against `ga(::RXa, ::Int)` at `(Ma, Int)` | an ambiguity hidden by the fast path |
| R11 | a cache entry at `Tuple{gn, RXn}` (`@nospecialize`) made before RAn's `Mn` joins `RXn` with its own `gn(::Mn)` | the walk's lowering of dispatch caches |
| R12 | two older sets met through RA12's type; RA12's set joins an older set | whether two sets meet at insertion |

## Dated results (2026-12-13; julia `ftl-load` 74a0275593; node csp14c01, load 67 to 80 of 128; 4 cores)

| Probe | mask 0 | 5 | 15 | 2 | 8 | session |
|---|---|---|---|---|---|---|
| R1, R2, R4, R5, R6, R7 | 0 stale | 0 | 0 | 0 | 0 | 0 |
| R8 | 0 stale | 0 | **2** (`:rx8`) | 0 | **2** | 0 |
| R9 | 0 stale | 0 | **2** (`:vb`) | **2** | 0 | 0 |
| R10 | ambiguous | ambiguous | **`:set`** | ambiguous | **`:set`** | ambiguous |
| R11 | **1 stale** (`:rxn`) | **1** | **1** | — | **1** | **1** |
| R12 | right | right | right | — | right | right |

- The fast path of the set's method after the image's membership (`dispatch_status`, 3 = fast path set, 1 = cleared):
  1 with the walk, 3 under masks 15 and 8 (R1 to R8, R10), and under mask 2 for `vb`, `vb9` (R5, R9).
- `statediff` (`logs/statediff-s1.txt`): `using TraitWorld`, 27,929 methods: no difference under any mask. The ODE port,
  32,361 methods: masks 5 and 2 none; masks 15 and 8 leave 61 fast paths set, none wrong at that load
  (`statediff-s1/ode-15-harm.txt`); no interference entry differs under any mask. The self-test
  (`logs/statediff-st1.txt`) finds `g8(::RX8)` and two of Base's methods whose variable another argument binds.
- Logs: `probes-r1.txt` (R1, R2, R4, R5; RD without R6 to R12's additions), `probes-r2.txt` and `diag-r2.txt`,
  `probes7-r7a.txt`, `probes8-r8a.txt` (R9 there is a first form, held: its methods at `Signed` meet `vb9` at
  insertion), `probes8-r8b.txt`, `probes11-r11a.txt`, `probes12-r12a.txt`. The final run on the final packages:
  `summary-fin2.txt` (with each probe's log `probes*-fin2.txt`). `summary-fin.txt` is a run in which RD itself declared
  R11's membership: that walk, in RD's own precompile process, clears `vb9`'s fast path before RD's image is written
  (`METHOD_SIG_PRECOMPILE_MANY`), so R9 held there; the membership moved to `RDn`.
- So whether a set's method carries a correct fast path at load depends on whether its image's own precompile walked a
  membership: TraitWorld's does, which is why its load shows no difference in state.
