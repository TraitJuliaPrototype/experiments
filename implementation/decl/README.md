# decl: what Base states where a value is open (E-985)

The path from a CSV file to a binary asks for operations of Base at an open number or an open container, and Base states none of them. The plan: `writeup/plans/2026-12-24-typed-surface.md` §3, §3a. The count behind it: [`../chk4`](../chk4/README.md).

**Base:** julia 308e704cce (`wt/chk4-julia`), TraitWorld 8a2a157 (`wt/sc2-tw`), TraitTables 54ed2bf, TraitCSV 266e15d, TraitMakie 7c6fdce, TraitDifferentialEquations 7096a3a (stage `sc2`).

# What decides, written before the first run of a change

*Nothing in this section is changed after the first run on a changed library or Julia.*

**The count at the base** (`logs/path-b-sc2-tw.log`): TableCore 17 of 26 entries pass, CSVCore 16 of 18, PlotCore 87 of 108, ODECore 97 of 169. 104 do not pass, as at chk4. By the first cause that `owners.py` finds, 31 wait for Base.

**The first cause is not the only one.** I read every fault of the 31:

| | Entries | What they need |
|---|---|---|
| a declaration alone | 4 | TableCore `cellstring` (`string`), PlotCore `npoints` (`length`), `addlegend!` (`any`); ODECore `save_discretes!` (`copy`, `deepcopy`) |
| a declaration, and a bound the package does not write | 11 | TableCore `floats` (2), `summarize`, `describe`; PlotCore `pointx`, `pointy`, `value`; ODECore `current_time`, `getseries`, `interpolate`, `step_interp!`. `Float64(x)` at an `x` of any type is refused rightly: `floats` of a column of strings raises |
| no declaration: a constructor whose arguments the package leaves untyped | 6 | PlotCore `Lines`, `Scatter`, `Axis`; ODECore `CoreSolution`, `SolverOptions` (2). The package writes the types |
| other causes behind the first | 10 | ODECore `advance!`, `solve_core`, `init_core`, `ODEFunction` (2), `ODEProblem` (4), `remake`: dispatch over the arms of a struct, reflection on properties |

1. **Entries.** 19 of the 31 pass, the ports following with a bound or a type and nothing else: all of the first three rows but `interpolate` and `step_interp!`. Those two need a number trait on the solver's state, which must take ForwardDiff's `Dual`: a port's design. Their loop, as a program of its own with `T <: FloatLike`, must pass. No entry of the four modules that passes now is lost.
2. **776.** The wrong acceptances that rest on an undeclared `convert` are refused: `I:own-convert`, `I:parametric-stated`, `O:accumulate!`, `O:map!`, `W:result`, `W:result-box`, `W:result-variable` (chk4's seven), `R:twovars-dict`, `R:twovars-splice`, `R:twovars-union!`. No wrong acceptance is added in any row of the twins.
3. **Right programs.** No right twin that passes now is refused, but at most `R:map-right`, which the check cannot tell from the wrong `R:map` (both convert a `Vector` of unknown elements to `Vector{Int}`).
4. **Each declaration holds at every member** of Base, the standard libraries and the packages of the ports that a script finds. One member that breaks it: the declaration is changed, or the member is out by the rule.
5. **784, 819.** `@info` in a checked module has one verdict in a session, in precompilation and in a build. The same for `readlines`.
6. **811.** Code that reads `get(io, :compact, false)` and `haskey(io, :k)` at an `io::IO` passes by Base's declarations, and the build states none of its own for them.
7. **Plain code.** With no library loaded: no method added to a function of Base's, none removed; Base's six test files and `detect_ambiguities` as at the base; every result of Julia's inference in `../ops/plain`'s survey the same; no plain instance ended at the library's load that is not ended now.
8. **Cost.** System image at most +0.5 %, start-up within 2 %, the library's load at most +3 %, its precompilation at most +5 %, the path's first check at most +5 %.
9. **Refusals say what to write.** Each refusal of a conversion or of a number names the bound or the call that repairs it.
10. **Ordinary code.** The twins use nothing but names that exist now, and the sets the stage adds as bounds.
