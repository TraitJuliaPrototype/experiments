# FT-3: declared signatures (W-192)

Stage FT-3 of [the implementation plan for fully typed packages](../../../writeup/plans/2026-12-09-fully-typed-packages-implementation.md)
(§3.3, §4 FT-3): a function's declared signatures on its TypeName, read by fully typed code; `@declare`, the nesting
check, rule 10 in the definition hook, the implicit form, `check_declared`, the hint. The gate is
`../gates/n81_declared_signature.jl`. The trees: julia `wt/ft3-julia` (branch `ft3`), the library `wt/ft3-tw` (branch
`ft3`).

## How to run

All on a compute node (`tools-local/onnode.sh`, QoS standby), after `source env.sh`:

| Script | What |
|---|---|
| `n81.sh <label>` | the gate on the FT-3 trees: `logs/n81-<label>.log` |
| `gates_tests.sh <label>` | every gate in force and every stage gate (`run_all.sh wt/ft3-julia`, `LIB=wt/ft3-tw`), then the library's test files (`libtests.jl`): `logs/gates-<label>.log`, `logs/libtests-<label>.log` |
| `libtests.jl <tree>` | the library's test files one by one, each in a module of its own as `runtests.jl` does, continuing past a failing file |
| `controls.sh <label>` | the regression controls: (a) plain code's inferred results, every method of Base's and Core's exported functions at its own signature (`plain_results.jl`), on the FT-3 build against `next` (`julia-next`, the same parent) and with the library loaded, compared by `compare.py`; (b) `../w134/plain.jl late` with the FT-3 library (`env_lib`: w134's environment with TraitWorld at `wt/ft3-tw`): what the library's late load ends of a plain session |
| `csvdf.sh <label>` | E-566's program `csvdf` as a trimmed build on the FT-3 trees (`env_forks`: the forks with the FT-3 library), in the depot `wt/ft3-depot` |

## Results

| Date | Build | Check | Result | Log |
|---|---|---|---|---|
| 2026-12-09 | ft3 15699b8f62, tw b04f256 | n81 | PASS | `logs/gates-r2.log` |
| 2026-12-09 | the same | the gates in force, the stage gates | 114 and 9 passed; failed: n79, n80 (FT-1's gates, not in these trees), n74 (the plot program, once, while other jobs wrote the shared depot: passes alone, `logs/n74-r2c.log`) | `logs/gates-r2.log` |
| 2026-12-09 | the same; tw 1cf9f47 for `declsigs.jl` | the library's test files | 22 of 25 files pass; `fullytyped.jl` and `verify.jl` fail at the lines they fail at on the parent (`logs/libtests-baseline-next.log`); `declsigs.jl` failed on its own expectation of plain inference, fixed in 1cf9f47: 11 of 11 (`logs/declsigs-r3.log`) | `logs/libtests-r2.log` |
| 2026-12-09 | the same | (a) plain results | 8,170 methods, 0 with another result against `next`; with the library loaded 0 (412 methods are the library's own) | `logs/controls-r2.log` |
| 2026-12-09 | the same | (b) the library's late load | ends 0 of 121,230 plain instances; 1.69 s, `next` with TraitWorld a12c531 1.74 s the same hour (`logs/plain-late-baseline-next.log`) | `logs/controls-r2.log` |
| 2026-12-09 | the same | csvdf, trimmed | 0 errors, 0 warnings; object 186 s | `logs/w166c-ft3-r2-csvdf.build.log` |
| 2026-12-09 | the same | GC roots of `datatype.c` (`../w163/sagc.sh julia-next wt/ft3-julia`) | 0 findings | `logs/sagc-datatype.log` |

## Notes

- `n79_no_method_fails` and `n80_open_set_checked` are FT-1's gates: they fail on the FT-3 trees, which do not have FT-1.
- The library's tests: `fullytyped.jl:129` and `verify.jl:224` to `229` fail on the parent too, in the same runner
  (`julia-next` 9b73c8eb01, TraitWorld a12c531: `logs/libtests-baseline-next.log`); so `runtests.jl` stops at
  `fullytyped.jl`, and `libtests.jl` runs past it. Under `runtests.jl` (`logs/libtests-r1.log`) `fullytyped.jl:268`
  and `269` failed too (a recursion cycle through plain code is not refused); alone (`cycle.jl`) the case is not
  refused on the parent either (`logs/cycle.log`).
- The trees were seeded with `usr/` from `julia-next`, whose `usr/share/julia/{base,Compiler,test,stdlib/*}` are
  symbolic links into `julia-next`: a build of the seeded tree compiles `julia-next`'s Base and compiler. They were
  pointed at the tree itself before the build that counts.
