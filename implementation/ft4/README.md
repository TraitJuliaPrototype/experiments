# FT-4: the package check and the boundary pass (W-192)

Stage FT-4 of [the implementation plan for fully typed packages](../../../writeup/plans/2026-12-09-fully-typed-packages-implementation.md)
(§3.1, §3.4, §3.5, §3.6, §4 FT-4, §8.1), with the findings of [the review of FT-2's findings](../../../writeup/reviews/2026-12-09-ft2-findings.md)
(items 1 to 5) and of [the review of rule 15's scope](../../../writeup/reviews/2026-12-09-rule15-scope.md). By one Opus agent; no
further agent.

## What was built

- **Julia** (`wt/ft1-julia`, branch `ft4`, on `next` 93c66a534b; the heads are in the main session's report):
  - package mode in full: `closed_program(interp)` beside `closed_build(interp)`; the closed rules that are a program's
    (a split over the members, a fold on a membership's absence, a choice at a set evaluated at compile time, a
    `Callable`'s split) read it; the compiler's read `closed_build`;
  - `closed_package_check`: the package check reads declarations; a declared function's call there is flagged resolved;
  - a call a program's build branches over the members (the function barrier) is, in a package's check, inferred as
    written and its dynamic call resolved there;
  - `ClosedCheck.hook` (the boundary pass at each known call that takes an open value), `.assumed` (the members the
    check assumes at its places: its input, not definitions), `.codes` and `closed_drop!`;
  - `verify_standin_owned` (rule 15's stand-in clause);
  - `Core.declared_fieldtype(X, name[, :const])`, a builtin, its tfunc folding at a constant set with no edge, the
    union of the declared types at a name not constant; the declared fields keep their `@const` flags;
  - the check leaves nothing in the world: its code is not pushed to `newly_inferred`, not compressed, taken out of the
    instances' caches at its end (`jl_mi_cache_remove`); an incremental image keeps no instance at a stand-in
    (`staticdata.c`, `jl_has_standin_type`).
- **The library** (`wt/ft1-tw`, branch `ft4`, on `unified` 46aef12):
  - `src/package.jl`: the boundary pass (`_BoundaryHook`, rules 13, 14 and 16's half for arguments), the entries of a
    module (`package_entries`), one closed check over all of them (`_check_methods`), the modes at the module's end
    (`PackageCheckError`) and an edit checked alone;
  - `src/standin.jl`: stand-ins made with no binding (`_unbound_type`, lowering's builtins called directly); `_make_entry`
    gone (the members at a place are `assumed`); rule 7's raise criterion at the variable's bound
    (`_may_return_at_bound`), replacing the list `_RAISES`; the walk infers with an ephemeral cache;
  - `src/dynamic.jl`: the box reads `Core.declared_fieldtype`; the generator `_declared_fields` is gone;
  - `src/declared.jl`: rule 6 at the definition in enforce mode; `src/classify.jl`: `bounded` in a module in a fully
    typed mode is the package check.
- **Gates** `../gates/n83_package_check.jl`, `n84_package_composes.jl`, `n85_check_leaves_nothing.jl`; `n79` adjusted (a
  module in `@enforce_fully_typed` that is no fully typed package is now refused at its end).

## How to run

On a compute node, from the workspace root: `tools-local/onnode.sh -c 8 -- bash experiments/implementation/ft4/controls.sh <what> <tag>`.

| `<what>` | What |
|---|---|
| `quick` | n83, n84, n85, n82, n81, n79, n80: `logs/<gate>-<tag>.log` |
| `gates` | every gate in force and the stage gates, `LIB=wt/ft1-tw`, on `wt/ft1-julia`: `logs/gates-<tag>.log` |
| `libtests` | the library's test files, each in a process of its own: `logs/libtests-each-<tag>.log` |
| `csvdf` | `csvdf`'s trimmed build with the library at `wt/ft1-tw` (`env-forks`), images in `wt/ft4-depot`: `logs/build/` |
| `report` | the library's `check_fully_typed` (`../ft2/report.jl`) on TraitTables' `TableCore` and ODECore: `logs/report-<label>-ft4-<tag>.txt`; FT-0's audit with the library's stand-in: `../ft-audit/logs/audit-<label>-ft4-<tag>.*` |
| `x5` | X-5 (`x5.jl`): `logs/x5-<label>-<tag>.txt`, `logs/x5-profile-<label>-<tag>.txt` |

`probe_basics.jl` (`logs/probe-basics-*.log`): an unbound stand-in, `Core.declared_fieldtype` and a box's field read, a
serving method's check signature. The environments are FT-2's with the library at `wt/ft1-tw`. `logs/gates-before-ft4.log`
is the main session's run on `next` 93c66a534b, not this stage's.

## Results (2026-12-09)

Build: julia `ft4` 2a9f5ce348 (the binary reports `2a9f5ce348*`: the tree's build log is untracked), TraitWorld `ft4`;
product setting, strict mode off; compute nodes csp14c01 to csp14c04, load 20 to 50; one run each but where stated.

| What | Library | Result | Log |
|---|---|---|---|
| n83, n84, n85, n82, n81, n79, n80 | 3dc97a5 | pass | `logs/<gate>-r10.log` (`-r1` to `-r6`, `-r8`: the gates' development) |
| n36, n49, n72, n74, n75, n9 | 3dc97a5 | pass | `logs/onnode-quick-r10.out` |
| gates in force, stage gates | 60e85dc (r3), d0fd9e0 to fdc78ea (r2) | r3: 121 of 123, 9 of 9; failing n86_base_declared and n87_trim_base_fixes, stage FT-6's gates for a Base this tree lacks. r2: 121 of 121, 9 of 9 | `logs/gates-r3.log`, `logs/gates-r2.log` |
| library's tests, each file | 0447d23 (r2), 60e85dc (r3) | 24 of 26 pass; verify.jl:231 and declared.jl:63 fail, as on the parent (FT-2's README) | `logs/libtests-each-r3.log` |
| `csvdf`, trimmed | 60e85dc | 0 errors; 442 "no method" counted (CSV 282, Base 160), as FT-1b's build; linked; the binary prints what r25's prints | `logs/build/w166c-ft4-r3-csvdf.build.log`, `logs/csvdf-run-r3.log` |
| the library's report | 3dc97a5 | TableCore: 20 entries, 4 not fully typed (FT-2: 5); ODECore: 126 entries, 47 not fully typed (FT-2: 35 of 124) | `logs/report-{tables,odecore}-ft4-r5.txt` |
| FT-0's audit, the library's stand-in | 3dc97a5 | as FT-2's run (`../ft-audit/logs/audit-*-ft2lib-r4.txt`) but item 5: TraitTables fully typed closed 24 of 31 (21), refusals at the surface 11 (14); ODECore 107 of 133 (101), refusals 35 (45): package mode | `../ft-audit/logs/audit-{tables,odecore}-ft4-r5.*` |

**X-5, what the package check costs** (`logs/x5-{tables,odecore}-r4.txt`; TraitWorld 3dc97a5; a precompile is
`Base.compilecache` in a process of its own, twice each, the module checked as in warn mode by `JULIA_TW_PACKAGE_CHECK`):

| | TraitTables (`TableCore`, 20 entries) | ODECore (126 entries) |
|---|---|---|
| precompile without the check | 2.4 s | 5.8 s |
| precompile with the check | 17.6 s (×7.3) | 75.8 s (×13) |
| the image (`.so`) without, with | 1.31 MB, 2.03 MB (+55 %) | 3.85 MB, 5.77 MB (+50 %) |
| an edit's check (one entry), first, second | 3.1 s, 0.23 s | 12.6 s, 0.32 s |
| the module's check in a session, first, second | 8.7 s, 5.6 s | 44.6 s, 27.1 s |

- **Where the time goes** (`logs/x5-profile-odecore-r2.txt`, the flat profile, ODECore): of 5,292 samples in
  `check_fully_typed`, 4,602 are in rule 7's walk (`_walk_tests`, its readings by `code_typed_by_type` with an ephemeral
  cache: every reading infers and optimizes its callees afresh), 690 in the closed check itself and the boundary pass.
  (The summary by file in `x5-*.txt` is wrong: its per-sample parse does not read Julia's profile format. The flat
  profile is the evidence.)
- **A shared cache for the walk** (library d72933d, `logs/x5-*-r3.txt`): ODECore's precompile 24.1 s, its check in a
  session 13.4 s and 2.3 s. It lost three of TableCore's four narrowed tests: a later reading of an instance read
  earlier as a callee got its optimized code (`logs/report-tables-ft4-r4.txt` against `-r3`). Taken back (3dc97a5).
- **What the image holds** (`probe_image.jl`, `logs/probe-image-tables-{without,with}-r4.log`): the load of the image
  written with the check brings 404 more code instances of Julia's own, 8 of them at a stand-in (the box methods
  `nrows`, `cell` at `Dynamic{Column{Opaque{2}}}` and their split targets). Before two fixes it brought 2,224 more and
  218 at a stand-in, and the images were 14 and 24 times as large (`logs/probe-image-tables-r1.log`, `x5-*-r1.txt`):
  the check's own code compiled during the precompile was recorded for the package's image (`_outside_the_image`), and
  the definition-time check's code was compressed, adding roots (`may_compress`).

**The core dumps** of 19:48 to 20:17 (12, `core-csp14c03-*`, deleted): gates n49, n72, n75 run the workspace's
TraitWorld, whose `ccall(:jl_set_declared_fields, …)` has three arguments, against this build's four. Fixed by keeping the
three-argument entry (`jl_set_declared_fields_const` takes the flags). The controls run with `ulimit -c 0`.
