# big: the review of the bigger picture (E-992)

A second independent review of the prototype and of Julia itself: what would a simpler Julia look like, and how
would one get there. The plan: `writeup/plans/2026-12-24-one-session.md`, order 6, "A second review".

- [`picture.md`](picture.md): my own picture, committed before the first review and the record were read. Not
  changed since; the review's section 3 says what reading them corrected.
- [`REVIEW.md`](REVIEW.md): the review. Findings 985 to 989 are in its section 12.

**Builds:** julia `next` 580bb7066a (`wt/keep-julia`; its binary reports bda90cfc52\*, finding 989), TraitWorld
5df2936 and the ports as `wt/keep-root/work` has them; plain Julia v1.13.2 (`julia-vanilla`, 45b6d15e34) with
upstream's CSV, DataFrames, CairoMakie and OrdinaryDiffEqTsit5. The first line of each log names its build, node
and load.

## How to run

`env.sh` sets both arms (`ARM=next` or `ARM=plain`). Each job takes minutes, on a compute node:

```
tools-local/onnode.sh -c 4 -t 20:00 -- env ARM=plain bash wt/big-exp/implementation/big/census.sh
tools-local/onnode.sh -c 4 -t 20:00 -- env ARM=plain CENSUS_FAMILIES=1 bash wt/big-exp/implementation/big/census.sh
tools-local/onnode.sh -c 4 -t 20:00 -- env ARM=next bash wt/big-exp/implementation/big/census.sh
tools-local/onnode.sh -c 4 -t 15:00 -- bash wt/big-exp/implementation/big/tails.sh
tools-local/onnode.sh -c 4 -t 15:00 -- bash wt/big-exp/implementation/big/tailsprof.sh
```

- `census.jl`: after the packages are loaded, every method that a package defines is classed by who owns its
  function and the types it names; every code instance's edges are counted by kind; on `next` the absence edges
  are classed by the pair each rests on. An owner is a root module; with `CENSUS_FAMILIES=1` packages that share
  a name's stem (`StaticArraysCore`, `StaticArrays`) count as one owner.
- `tails.jl`: thirteen small programs of plain code, most of them loosely typed. The first call and the least of
  nine. `tails.sh` runs them in the product setting and under `--compile-by-facts=all` (three processes each, by
  turns), once under `all` with the script's own functions owner-only, and once on v1.13.2. `tailsprof.sh`: flat
  profiles of three of them.

## Results, 2026-12-25

**The census** (`logs/census-plain.log`, `logs/census-plain-families.log`, `logs/census-next.log`):

| | upstream's packages, v1.13.2 | the library and four ports, `next` |
|---|---|---|
| modules loaded; methods that packages define | 371; 69,930 | 73; 13,097 |
| on the definer's own function | 80.7 % | 79.4 % |
| on another owner's function, naming a type of the definer's | 18.0 % | 19.3 % |
| of those, on a function neither exported nor `public` | 1,176 methods, 255 functions, 23 owners | 324 (236 are memberships' own methods) |
| naming no type of the definer's (a pirate by the letter) | 901 (1.29 %); 344 (0.49 %) by family | 181 (138 the library's at Core's boxes, 42 Colors) |
| naming a trait of the definer's and no type, on another's function | – | 197: 155 memberships' own methods, 24 at a box, 12 the lowering's, 6 `convert(::Type{Trait}, …)` |
| extension methods; naming nothing of a trigger | 1,744; 73 | 0 |
| code instances; call edges at a concrete signature (Julia's code, packages' code) | 356,841; 89.3 %, 85.3 % | 109,512; 92.8 %, 76.4 % |
| absence edges | – | 103: 83 abstract type or family, 12 one concrete type, 8 every membership |

**The tails** (`logs/tails.log`; one node at load 88 of 128; steady state in ms, the range over three processes):

| program | product setting | `all` | `all`, own functions owner-only | v1.13.2 |
|---|---|---|---|---|
| `print` of mixed values, 20,000 | 8.6 to 9.1 | 88.7 to 92.4 | 92.5 | 15.2 |
| `show` of a nested value | 1,071 to 1,101 | 1,523 to 1,534 | 1,522 | 1,037 |
| `shapes`: a sum over an abstract vector, two methods | 0.26 to 0.84 | 7.0 to 7.2 | 0.28 | 0.79 |
| `tree`: a recursion over `Any` | 0.85 to 2.4 | 15.3 to 16.2 | 15.4 | 0.68 |
| `map` over a `Vector{Any}` | 5.5 to 5.6 | 138 to 158 | 154 | 5.4 |
| the other eight | – | within about 1.5 times of the product setting | | |

The profiles (`logs/tailsprof.log`): `print` spends its time in `Compiler.return_type` run at each call (finding
985); `map` in the run-time site at the closure's call (986); `tree` in Base's fold calling the script's function
at `Any`.

What these do not show: they are thirteen programs of the reviewer's own, no measure of real packages; the census
reads names and counts a method that names its definer only inside a `Union` or a bound as naming it.
