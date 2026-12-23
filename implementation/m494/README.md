# m494: a failed check reaches the callers of code no longer valid in the latest world (finding 494; E-875)

Julia: branch `m494`, 4cb65fabec, on `next` 0086605708. TraitWorld 4cdd2d5. Built by the main session; not reviewed.

- **The defect** (found by stage m391, no interrupt is needed). A task runs a top-level block that uses a member whose check fails, while another task defines a method or a global. The block can return the value the check refuses.
- **The cause.** Inference notes the member and the check runs after it. When the check fails, the code that used the member is ended in every world, and its callers through their backedges. But `finish!` stores backedges only for code that is valid in the latest world. A definition during the inference moves the world: the callers then have none, stay valid in the older world, and the block, inferred again in that world, takes their folded value.
- **The fix.** While a member's check is unanswered, inference stores the backedges whatever world the code is valid in (`member_answers_open` in `Compiler/src/typeinfer.jl`, at its three places; `jl_member_answers_open` in `src/gf.c`). Where no check is open, every failure so far has ended its code, and the promotion that follows reads that in the edges.
- **Plain code** takes the new path only where the world has moved during its inference: one more call that reads two variables.

| | `next` 0086605708 | the fix | Log |
|---|---|---|---|
| gate n220, processes that fail | 4 of 4 (16 to 32 wrong in about 300 rounds each) | 0 of 6 | `logs/n220-next.log`, `n220-fix.log` |
| the reproduction of m391, wrong blocks | 3166 of 9252, in 8 processes | 0 of 43783, in 16 processes | `logs/race-next.log`, `race-fix.log` |

How to run: `gate.sh`, `race.sh`; their heads give the arguments.
