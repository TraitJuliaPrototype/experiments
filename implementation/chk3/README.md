# chk3: who answers for a later method (E-970)

**Builds.** julia 62d9fc68ef (`wt/ops-julia2`), read only. TraitWorld: branch `chk3` (`wt/chk3-tw`), off `chk2` 68f0c7b, which is "before". The engine is on, unless said.

**The question.** A fully typed package's pass must hold whatever another fully typed package adds. So each later method needs one who answers for it, where it is defined. The review of `chk2` (`writeup/reviews/2026-12-24-chk2.md`) shows two gaps:
- **711:** a method of a trait's operation at a type that is a member by a *family's* declaration (`iterate(::Vector{My})`, `length(::Ring{My})`) is held to nothing;
- **712:** right later methods are refused still, since the check of the caller sees them at some places and not at others.

With them: **716**, a membership that the trait's owner declares; and why the consumer's check passes `sum-addsum`.

# What decides, written before the first change

*Nothing in this section is changed after the first run on a changed library.*

- **Every pair where all packages pass runs and builds ahead,** in both load orders: the review's tables (`../chk2-review/many1.jl`, `many2.jl`, `pairs1.jl`) and this stage's (`mine.jl`). A case that plain packages or two owners' methods make (`two-owners`, 713) is outside and listed.
- **Every right pair loads in both orders with the same verdicts.** A case of the tables that its author meant as right and is not is listed with the reason.
- **No right row lost:** the corpus with the engine on, the ports, comp's packages, the twins of `chk1`, `chk2`.
- **No wrong acceptance added** on the same files.
- **The library's load and ODECore's warm check within 3 %** of 68f0c7b, beside it on one node.
- **What would show the rule wrong:** it refuses a method that keeps its contract; it needs a list of functions; it needs to know which members a trait has; or a wrong method is refused at a package that did not write it.
