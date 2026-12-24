# ops: what the number traits state (E-967, findings 678 to 680)

- **Why:** finding 666 of `../comp/README.md`: `FloatLike` leaves out operations that ordinary numeric code uses. That caused 31 of the 91 forced rewrites of the five packages and 16 of their 31 assumptions.
- **Where the sets live:** `Additive`, `Arithmetic`, `Comparable`, `Bounded`, `IntegerLike` and `FloatLike` are Julia's own (`base/declared.jl`, `_base_trait!`), not the library's: GT-37 put them there. The library re-exports them.
- **Heads before:** julia 989ee30f56 (`wt/ftb-julia2`), TraitWorld a431829 (`wt/chk1-snap`), experiments bad9b6a0.

## The question and the criterion, written before anything was built or run

*Nothing between this line and the next heading is changed after the first run.*

1. Which operations should the traits state, by which rule, and which type can then no longer be a member?
2. With the original lines of the five packages put back where the traits carry them: do they pass, and what does the longer list cost?

**It is worth it only if all of these hold:**
- F / (D + R) near 0.40 or lower (before: 0.61);
- at most 15 assumptions (before: 31);
- the library loads no more than 3 % slower;
- no port and no demonstrator is refused that passed: arch2's ports, `ODECore`, `TableCore`, the four builds;
- for plain code, the flag below: nothing dispatches, infers, or is invalidated otherwise than at 989ee30f56.

