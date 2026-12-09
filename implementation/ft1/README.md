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

## FT-1b: rule 15 by owner (2026-12-09)

Stage FT-1b of W-192, by an Opus agent: [rule 15](../../../writeup/plans/2026-12-09-fully-typed-packages.md) as
[the review of its scope](../../../writeup/reviews/2026-12-09-rule15-scope.md) rewrote it. Julia `ft1b` (tree
`wt/ft1-julia`, from `next` 149c716950), TraitWorld `ft1b` (tree `wt/ft1-tw`, from `unified` 7ab1a4b). It replaces
FT-1's severity by setting (an error in a session's check, a warning in a build).

- **The owner** of a "no method" statement is the method of its innermost inlining scope (a `Symbol` scope gives way to
  the next outer one with a method): its own mode, then its module's; else the program's own code (the entry methods'
  modules and their submodules; Base and the packages, root modules, are none of `Main`'s).
- **Lifting:** the statement also belongs to the first owned frame on each chain of calls that can only raise because
  of it, read as each call is written: every arm of a split of one call at one line (inlined arms have no way out of
  their code, invoked arms infer `Union{}`).
- **Severity:** refused in `@enforce_fully_typed` and in the program's own code where the program asks (every check in a
  session; a build whose driver calls `Base.Compiler.trim_program!`, as `make_executable`'s and `make_library`'s do);
  reported in `@warn_not_fully_typed` and, in a build that does not ask, in the program's own code (a warning, as on
  Julia without the design); elsewhere counted per package, one line in a build, the list with
  `JULIA_CLOSED_BUILD_REPORT`.
- **Recipients:** the message names the owners of the failing call's function and argument types.
- **The report:** `nomethods` (refused; `isfullytyped` reads it), `nomethods_reported`, `nomethods_elsewhere`,
  `nomethod_counts(report)`; each site a `NoMethodSite` with its owner and stakeholders.
- **The stand-in clause** (a package's check: a call holding a stand-in or a set of the checked module is that
  module's) has its place, `verify_standin_owned` in `Compiler/src/verifytrim.jl`, called by
  `verify_attribute_no_methods!` where the check is a package's. It answers `false` until FT-2's opaque stand-in and
  FT-4's package check.

How to run, besides FT-1's: the probe of small cases `ft1b_probe.jl` (`--project=<TraitWorld tree>`); a plain build
against one that asks, `ft1b_build.sh <julia tree>`; csvdf's build and its binary, `csvdf_ft1b.sh <julia tree>`.

### Results (2026-12-09)

The product setting, strict mode off, one run each; counts, no timings.

| What | Build | Result | Log |
|---|---|---|---|
| gates in force, stage gates | julia `ft1b` cecb69c46d, TraitWorld `ft1b` c051150 | 116 of 118, 9 of 9; fails: n82 (FT-2's gate, not in these trees), n75 (a load compiled `mkpidlock` while another job precompiled in the depot; passes alone) | `logs/ft1b-gates-all-r1.log` |
| n74, n75, n79 | julia `ft1b` 2b668b4631 | pass | `logs/ft1b-gates-n74-n75-n79-r2.log` |
| library's tests, each file | cecb69c46d, c051150 | 22 of 24 pass; verify.jl:231 and declared.jl:63 fail, as on the parent | `logs/ft1b-libtests-each-r1.log` |
| small cases | cecb69c46d | `push!(::Vector{Int}, ::String)`, in a branch too, and `s.count = "a"` refused at the program's line; `push!` at `Union{Int,String}` counted (Base); a typed local's `convert` the program's own | `logs/ft1b-probe.log` |
| a juliac build | 2b668b4631 | plain: 0 errors, 2 warnings (the program's `push!`, reported at its line); asking: 2 errors | `logs/ft1b-build-{plain,asks}.log` |
| csvdf, trimmed | 2b668b4631 | 0 errors, 0 warnings, 442 counted: CSV 282, Base 160; the binary prints what r25's prints | `../e566/logs/build/w166c-w191-ft1b2-csvdf.build.log`, `logs/ft1b-csvdf-run.log`, `logs/ft1b-x3-csvdf-owners.txt` |

**X-3 again, in the three lists** (`logs/ft1b-x3-programs.log`, cecb69c46d; csvdf as above):

| Program | Refused | Reported | Counted |
|---|---|---|---|
| table | 0 | 0 | 1: TraitTables (`Float64(::String)`, `TableCore.floats`, TableCore.jl:109) |
| plot | 0 | 0 | 0 |
| report | 0 | 0 | 1: TraitTables (the same statement) |
| ode | 0 | 0 | 0 |
| ode_cb | 0 | 0 | 2: Base (`convert(::Type{Tsit5Steps{Float64}}, ::Float64)` and `…, ::Bool)`, some.jl:35) |
| csvdf | 0 | 0 | 442: CSV 282 (`_narrowreport!` 120, `_narrowfill!` 120, `_parsecustom` 22, `_materializecolumn` 12, others 8), Base 160 (`setindex!`) |

No statement is lifted in these programs: each failing call sits below a call that also returns.
