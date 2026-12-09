# FT-2: the opaque stand-in and the surface rules as a report (W-192)

Stage FT-2 of [the implementation plan for fully typed packages](../../../writeup/plans/2026-12-09-fully-typed-packages-implementation.md)
(§3.2, §3.5, §4 FT-2), with the amendments of [the review of rule 15's scope](../../../writeup/reviews/2026-12-09-rule15-scope.md)
Part 2 (findings 10 to 17). Built from FT-0's audit tool (`../ft-audit/`).

## What was built

- **Julia** (`wt/ft3-julia`, branch `ft2`, 579db69f00 on `next` 149c716950): a TypeName bit `standin` that the library
  sets (`jl_set_standin`); `declared_open_argument` takes a type that holds a stand-in at any depth (compiler §7.1, the
  first half of C-173).
- **The library** (`wt/ft3-tw`, branch `ft2`, on `unified` 7ab1a4b: aa4849f, cbe1fb8, 01be0c8):
  - `src/standin.jl`: `Opaque{N}`, `OpaqueBits{N}`, `opaque_under(S, k)`; `check_signature(m)`; `check_method(m)` (the
    package's check at the check signature, rule 7's narrowing, the existential at a place, the "rests on" list);
  - `src/surface.jl`: `check_fully_typed(M)` (rules 5, 6, 8, 12, and rule 7 at each entry), `is_declared_type`,
    `propose_declaration` (the fix-it);
  - `src/scope.jl`: `@enforce_fully_typed @trait_module no_pirates = false` is an error of the macro (warn mode: a
    warning);
  - `test/surface.jl`: rules 5, 6, 8 and 12 on a module with one violation of each.
- **Gate** `../gates/n82_opaque_stand_in.jl`.

## How to run

On a compute node, from the workspace root (`tools-local/onnode.sh … -- bash experiments/implementation/ft2/controls.sh <what> <tag>`):

| `<what>` | What |
|---|---|
| `gates` | every gate in force and the stage gates, `LIB=wt/ft3-tw`, on `wt/ft3-julia`: `logs/gates-<tag>.log` |
| `libtests` | the library's test files, each in a process of its own: `logs/libtests-each-<tag>.log` |
| `csvdf` | `csvdf`'s trimmed build with the library at `wt/ft3-tw` (`env-forks`), images in `wt/ft3-depot`: `logs/build/` |
| `report` | `report.jl` (the library's `check_fully_typed`) on TraitTables' `TableCore` and ODECore: `logs/report-<label>-<tag>.txt`; FT-0's audit on the same build with the library's stand-in and with the tool's own: `../ft-audit/logs/audit-<label>-ft2{lib,tool}-<tag>.*` |
| `quick` | n82, the surface test, n79 as committed (the working tree's n79 is FT-1b's, for a library this tree lacks) |

The environments `env-tables`, `env-odecore`, `env-forks` load the packages with the library at `wt/ft3-tw`; `mkenv.py`
writes them from the packages' own manifests, with no Pkg operation. The depot `wt/ft3-depot` is stacked before the
workspace's.

## Results (2026-12-09)

Build: julia `ft2` 579db69f00 (the binary reports `579db69f00*`: the tree's build log is untracked), TraitWorld `ft2`;
product setting, strict mode off; compute nodes csp14c01, csp14c02, load 8 to 45; one run each. Counts, no timings.

| What | Library | Result | Log |
|---|---|---|---|
| n82 | 01be0c8 | pass | `logs/n82-r3.log` (`n82-try*.log`: the gate's development) |
| the surface test | 01be0c8 | pass | `logs/surface-r3.log` |
| gates in force, stage gates | cbe1fb8 | 116 of 118 pass, 9 of 9; fail: n74 (fails on `next` 149c716950 too, FT-1's README), n79 (the working tree's, FT-1b's; as committed it passes on 01be0c8, `logs/n79-committed-r3.log`) | `logs/gates-r2.log` |
| library's tests, each file | cbe1fb8 | 24 of 26 files pass; verify.jl:231 and declared.jl:63 fail, as on the parent (FT-1's README) | `logs/libtests-each-r2.log` |
| `csvdf`, trimmed | cbe1fb8 | 438 "no method" statements, as FT-1's build (`../e566/logs/build/w166c-w191-ft1b-csvdf.build.log`); linked; the binary prints what r25's prints | `logs/build/w166c-ft2-r2-csvdf.build.log`, `logs/csvdf-run-r2.log` |

- **r1** (aa4849f) made `_declared_fields` ordinary `:foldable` code. Inference does not evaluate it at a box's trait: a
  set given as a constant disables compile-time evaluation in a session (`Compiler/src/abstractinterpretation.jl`,
  "Concrete eval disabled for a set given as a constant"), so a field read at a box leaves the field's type to run time
  (`probe_fields.jl`). Bounded methods that read a declared field were refused (core.jl, trait_modules.jl, messages.jl,
  ODECore's load: `logs/libtests-each-r1.log`, `logs/report-odecore-r1.log`). cbe1fb8 keeps the generated function.
  `logs/gates-r1.log` is that library's run, stopped.

**The library's report** (`logs/report-{tables,odecore}-r4.txt`, 01be0c8):

| | TraitTables `TableCore` | ODECore |
|---|---|---|
| rule 5: public methods with no declared signature | 16 | 44 |
| the fix-it: proposed, refused | 16, 0 | 22, 22 |
| rule 6 (written signatures, declarations) | 0 | 0 |
| rule 8 (fields of exported types and the types they hold) | 0 | 8 |
| rule 7: entries; no check signature; not fully typed at it | 20; 0; 5 | 124; 8; 35 |
| open variables (at a place); neither bounded nor parametric | 31 (24); 5 | 340 (0); 40 |
| faults by kind | no method 5, refusal 4, test 1 | no method 42, only raises 20, refusal 18, test 2 |
| type tests narrowed; listed in code followed elsewhere | 4; 1 | 19; 37 (2 at `_declared_fields`) |
| the check's time | 9 s | 30 s |

**FT-0's audit with the library's stand-in against the tool's own, on this build** (`../ft-audit/logs/audit-*-ft2{lib,tool}-r4.txt`):
the same verdicts, items 1 to 6 alike, but two lines. ODECore: "fully typed in a session" 5 of 133 with the library's
stand-in, 68 with the tool's; boxes with no member at the stand-in 32 against 57. The library's `_family_member` reads
the traits' family patterns too, so the audit stands two more stand-in members (`MutableIndexable`, `Resizable` of
BaseTraits), and with them more calls a session leaves to run time (reasoned, not probed). Against E-569 (`r2`, on
15699b8f62, before FT-1): TraitTables item 5 is 21, 0, 8 of 31 (29, 5, 8 in E-569), ODECore item 2 97 of 921 (94),
item 5 101 closed (131): the build's "no method" kind (FT-1), not the stand-in. ODECore's 16 methods that reach
`_declared_fields` reach it still (the generated function stays); the library's check lists it ("rests on"), as code of
a package that is not the checked module's (the owner rule), and refuses nothing for it.
