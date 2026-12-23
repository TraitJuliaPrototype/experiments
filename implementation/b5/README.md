# b5: a probe of the build that consumes the bounds check's verdict (move 5; E-921 to E-923)

The design it serves: `writeup/plans/2026-12-23-build-on-the-verdict.md` (branch `b5-design`). Thrown away afterwards.

## The kill criterion, stated before the first run

**The proposed build:** infer each instance once, a call at a trait's value typed by its declaration and not split; a worklist
finds the types that reach each place (the flow the present build reads, §7.6), and infers a call's target at each of them once; no caller is inferred again.

- **K1, "infer once" is wrong:** a member or an instance the present closed build generates, that runs, and that the one pass cannot
  reach without inferring a caller again.
- **K2, the verdict is no premise for 0 errors:** more than one in ten of the calls into Julia's own code that passed entries of the two cores
  make at concrete types (the engine's obligations) do not build with 0 errors on their own.
- **K3, the count is no count:** the types made in reachable code, met with the memberships (the review's §5.4, as Rust collects), give more than
  twice the members the flow gives; then the count needs the flow, and with it a reading of every body.

Each is reported whatever it says. K1 or K2 met: the design changes; it is not repaired at the case.
