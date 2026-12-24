# E-973, stage err: what a built program does with an error, and what a build's refusal says

The plan: [`writeup/plans/2026-12-24-first-user-repairs.md`](../../../writeup/plans/2026-12-24-first-user-repairs.md) §2 and §3. The evidence it starts from: [`../ux1`](../ux1/README.md), groups C and G (findings 737, 738, 742).

**Builds:** julia `next` 62d9fc68ef (`wt/ops-julia2`) is the base; the stage is julia `err` (`wt/err-julia`) with TraitWorld `err` (`wt/err-tw`, from `unified` 2c0ffdd). The ports are those of ux1 (`wt/ux1-root`).

# What decides, written before the first run of a change

*Nothing between this line and "What was found" is changed after the first run. (The first commit to the compiler was written before this section, and had not been compiled or run.)*

**Errors**
1. ux1's final session without its `try … catch`, `main(args::Vector{String}) = (analyze(args[1]); 0)`, builds, and gives one readable line on stderr and exit 1 for each of: a missing file, a wrong schema, a wrong type, too few arguments. The frames come with `JULIA_BACKTRACE=1`.
2. Each of these handlers builds, and prints what the session prints: `showerror(stderr, e)`, `sprint(showerror, e)`, `println(stderr, e.msg)` of a caught `e`.
3. `@error`, `@warn` and `@info` in the program's code print one readable line in the binary, or the build says that they do not.
4. The binary of ux1's final session grows by at most 5 % (stripped or not, as `make_executable` writes it).
5. A caught error of a type that no flow counted, and one whose `showerror` the build cannot compile, still prints its type and its message; no fields are dumped.

**Refusals**
6. Each of ux1's three refusals (attempts 2, 3 and 4) has at most three entries and at most 25 lines, and names the cause that ux1's README found by hand.
7. The set of refused programs does not change through the report's rewriting, and no cause is lost: every call of the full list is under an entry, counted; the full list is printed on request. Test set: ux1's refusals, its ablations, w159's thirteen programs, comp's.
8. A warning of `@warn_not_fully_typed` costs at most a tenth more than on 2c0ffdd (`../rep/small.sh`, `ttfx.sh`).

**The flag**
9. A session of plain code, a plain package and Julia's own `--trim` without the library are unchanged: the same binary's behaviour and the same refusals of `test/trimming`'s programs on both builds; the same methods in a session with the library loaded.
10. The full oracles, with known failures only.
