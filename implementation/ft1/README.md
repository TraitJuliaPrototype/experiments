# FT-1 of W-192: the check's two defects (rules 15 and 16)

Stage FT-1 of [the implementation plan for fully typed packages](../../../writeup/plans/2026-12-09-fully-typed-packages-implementation.md)
(§4 FT-1, §3.1). An Opus agent built it on julia `ft1` (tree `wt/ft1-julia`, from `next` 9b73c8eb01) and TraitWorld `ft1`
(tree `wt/ft1-tw`, from `unified` a12c531). Gates: `../gates/n79_no_method_fails.jl`, `../gates/n80_open_set_checked.jl`.

## How to run

`source env.sh`, then on a compute node (`tools-local/onnode.sh`):
- the gates: `LIB=wt/ft1-tw experiments/implementation/gates/run_all.sh wt/ft1-julia ['n79_*']`;
- X-3 over the five demonstrators' programs: `wt/ft1-julia/julia --project=wt/ft1-tw x3_programs.jl` (gate n74's
  programs and environment; `PROGRAMS="ode_cb"` chooses some); the chain of instances to each statement:
  `x3_detail.sh <app.jl>`;
- X-3 on `csvdf`: `JULIA_TREE=wt/ft1-julia experiments/implementation/e566/build1.sh csvdf <label>` (the trimmed build;
  its verifier names each "no method");
- the library's tests, each file in a process of its own: `libtests_each.sh <julia tree> <library tree>`.

Never run an app's file as a script without `exit`: Julia then runs its `@main` with the file as its argument, and
the plot program writes its PNG over `w135/apps/plot.jl` (it did once, 2026-12-09 about 16:01; restored from git at 16:28).

## Results (2026-12-09)

Builds: `logs/build-*.log`. The product setting, strict mode off, one run each; counts, no timings.

| What | Build | Result | Log |
|---|---|---|---|
| gates in force, stage gates | julia `ft1` 2e0c41958f, TraitWorld `ft1` deb05a0 | 115 of 117 pass, 9 of 9; fails: n74 (X-3), n81 (FT-3's gate, not in these trees) | `logs/gates-all-r3.log` |
| n79, n80 | the same | pass | the same |
| library's tests, each file | the same | 22 of 24 files pass; verify.jl:231 and declared.jl:63 fail (both fail on the parent) | `logs/libtests-each-ft1-r2.log`; parent: `logs/libtests-each-baseline.log` |
| csvdf, trimmed | julia `ft1` 8dbcf1ae3d | 0 errors, 442 "no method" warnings; the binary prints what r25's prints | `../e566/logs/build/w166c-w191-ft1b-csvdf.build.log`, `logs/csvdf-run.log` |
| GC roots, gf.c and gc-stock.c | 2e0c41958f | 1 finding, gf.c:5068, also on `next` 15699b8f62 (not in this stage's diff) | `logs/sagc-2e0c41958f.log`, `logs/sagc-next-gf.log` |

**X-3** (the plan's §7): the "no method" statements in programs that build and run.

| Program | "no method" sites | What |
|---|---|---|
| table, report | 1 each: `Float64(::String)` in `TableCore.floats` (TableCore.jl:109) | `floats(t, name)` hands any column over as `compiled_for(column)`; the branch for a `String` column converts its cells. The data asks only numeric columns |
| plot, ode | 0 | |
| ode_cb | 1 (2 statements): `convert(::Type{Tsit5Steps{Float64}}, ::Float64)` | the box's `setproperty!(::Dynamic{StepView}, ::Symbol, ::Bool)` is compiled at `Symbol`, not at the field name the call passes: every declared field's conversion is in its code (`logs/x3-ode_cb-chain.log`) |
| csvdf | 442 statements, 124 distinct (`logs/x3-csvdf-patterns.txt`) | A, 154: `convert(T, ::Missing)` storing into a `T` container, below a split of a `Union{Missing, T}` element; B, 250: `convert(cell type, value type)`, `typemin(BigInt)` in the narrowing of a column, and a union-typed option, two splits on one datum; C, 38: a function at every member of a split that only some take (`tryparse`, `textcolumn`) |

Each is in a branch the program's data never takes. None is narrowed here: the scope of rule 15 is the design's.
