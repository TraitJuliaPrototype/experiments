# chk2: does a pass mean that the code runs and builds, and does it stay a pass? (E-968)

**Builds.** julia 1304891346 (`wt/ord-julia`), read only. TraitWorld: `chk2` (`wt/chk2-tw`) off `unified` 71dd6f4, which is "before" (`wt/chk1-tw`). The bounds check's engine on, unless said.

# What decides, written before the first change

*Nothing between this line and "What was built" is changed after the first run on a changed library.*

- **No wrong acceptance added** against 71dd6f4: on the corpus with the engine on, on every twin of `../chk1-review` and `../chk1`, on the twins of this stage (`parts.jl`, …), on the attacks of ne9 and ne10 and the random programs.
- **Every right program that passes at 71dd6f4 still passes,** or the reason stands here in one line each.
- **Kept verdicts ended by a later member of a fully typed package: 0** (`../comp/check-order.sh`, `member-ends.jl`).
- **`quantile` keeps its pass** in every load order (`../comp/recheck.jl`).
- **ODECore's check, warm, no more than 10 % slower** than 71dd6f4 beside it on the same node.
- What would show a repair wrong as a rule: it refuses the narrowed form (`r === nothing ? … : …`, `isa`) of a program it is meant to refuse; or it needs a list of functions.
