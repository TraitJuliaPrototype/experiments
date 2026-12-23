# b5c: the review's runs on the build that consumes the verdict (E-929 to E-931)

The review they serve: `writeup/reviews/2026-12-23-build-on-the-verdict.md` (design repository, branch `b5-critic`). The probe reviewed: `../b5/`.

- **Builds:** julia c7ca8b0cfd (`wt/m510r-julia`), TraitWorld b67e710 (`wt/ne10-tw`), TraitTables e1ec1f4, TraitDifferentialEquations 21797a5. The bounds engine on. One run each, a compute node, 4 cores, in a session.
- **Run:** `tools-local/onnode.sh -c 4 -m 32G -t 40:00 -- bash wt/b5c-exp/implementation/b5c/run.sh <script.jl> <label>`. `reach.jl` includes `../b5/onepass.jl` and uses its `present`.

## E-929: the entries a program reaches, by verdict (`reach.jl`, `logs/reach-r1.log`)

The demonstrators' programs (`../w135/apps/ode.jl`, `table.jl`), by the present build's steps as b5 runs them: 0 errors both. An entry is reached where the build infers its method; "generated" where it keeps an instance of it.

| Core | Entry methods reached | pass | not yet | refused | Methods of the module inferred |
|---|---|---|---|---|---|
| TableCore, the table program | 11 | 7 | 4 | 0 | 15 |
| ODECore, the ODE program | 29 | 11 | 17 | 1 | 132 |

- The entries are matched by method. A keyword method's body is another method, so the count reached is a lower count.
- TableCore's three refused entries (`rows`, `head`, `sortby`) are not reached by the table program.

## E-930: the entries that do not pass, each built at example types (`reach.jl`, the same log)

b5's protocol for passed entries (`../b5/obligations.jl`): a stand-in at `Float64`, a column at `Vector{Float64}`; a box or an open type is not asked.

| Core | Do not pass | Build with 0 errors | Errors | Not asked |
|---|---|---|---|---|
| TableCore | 9 | 9 | 0 | 0 |
| ODECore | 74 | 40 | 1 (`ODEFunction(::Float64)`) | 33 |

- b5's numbers for passed entries: 12 of 12, and 53 of 53 asked (27 not asked).
- **Weak:** `Float64` stands for every variable, also where no number fits (`Newton(; linsolve::Float64)`); a path that only raises counts as built, since a "no method" is no error of a build.

## E-931: a value known by its trait, handed to the module's own method (`open.jl`, `logs/open-r1.log`)

| Caller | Hands on | Callee's result | Verdict |
|---|---|---|---|
| `countbox` | the box | `Int`, declared | pass |
| `countwrap` | `compiled_for(c)` | `Int`, declared | **refused:** left to dispatch at the module's own function |
| `rowsbox` | the box | `Vector{eltype(c)}`, not declared (TableCore's `take`) | **refused** |
| `rowsdecl` | the box | the same, declared `::Col` | pass |
| `rowswrap`, `rowsdeclwrap` | `compiled_for(c)` | either | refused |

- In a session all four `rows` give the same columns.
- `take` and `cell` as entries are not yet: `eltype` at the box and `setindex!`, `getindex` at an open value (the surface).

## E-923 again, by line (`logs/sites-r1.log`; the script is in the log's header line and in the review's commit message)

b5's classes (`../b5/classify.py`) counted by distinct source line: ODECore P1 40 entries at 83 lines, D2 27 at 25, D1 12 at 10, P2 12 at 1, S1 42 at 61, S2 36 at 49. P1's distinct (line, call) pairs: 192, of them 121 with an argument already at `Any`.

## Not checked

- No binary was built or run.
- The engine's code was not read; the classes were read by a sample of their messages, not entry by entry.
