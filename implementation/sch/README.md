# E-972, stage sch: the schema of a file is a type

The plan: [`writeup/plans/2026-12-24-first-user-repairs.md`](../../../writeup/plans/2026-12-24-first-user-repairs.md) §1. The evidence it answers: [`../ux1/README.md`](../ux1/README.md) (E-971), its groups A, B, H and 744 of G. The changes are in the ports only: TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, branches `sch`.

**Build:** julia `next` 62d9fc68ef (`wt/ops-julia2`), TraitWorld `unified` 2c0ffdd. The base of the ports: TraitCSV 094dcb2, TraitTables e1ec1f4, TraitMakie 1888698, TraitDifferentialEquations 21797a5.

## 1. The criterion, written before the first change

The session `sessions/target.jl` is ux1's final session as I want it to read. It was written before any code. What the stage must show:

1. **It runs** in a real prompt, and `make_executable` builds it the first time, with 0 errors.
2. **The same output:** the text and both PNG files are byte-equal between session and binary, on ux1's `visit1.csv`, `visit2.csv` and `full.csv`.
3. **Right files are accepted:** `full.csv`, in which no cell is missing.
4. **Wrong files:** one line for each (`wrong.csv`, `wrongtype.csv`, `none.csv`) once caught, and exit 1.
5. **No line that is there only for the check or the build,** but the ones other groups cause: `nothing` at the end of the right-hand side (E), the handler in `main` (C).
6. **Each step after the first within 1 s.**
7. **A second schema compiles accessors only:** no function of the reader's or the table's loops is compiled again. The count is stated.
8. **Nothing lost:** the four ports' suites, TraitReport's `scripts/check.sh`, and the four demonstrators' builds (oracle `mbuilds`) as before.
