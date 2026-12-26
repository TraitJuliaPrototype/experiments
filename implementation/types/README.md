# types: the review of the type side (E-1014)

The review is [`REVIEW.md`](REVIEW.md). [`FIRST-LIST.md`](FIRST-LIST.md) is the reviewer's list of weak places, written from the references before reading the record's tensions and findings.

- **Build:** Julia `wt/memr-juliab` b0e918e1c4, the library `TraitWorld` `unified` 6abfa9a; plain Julia `julia-vanilla` v1.13.2. Run on 2026-12-26, each probe in a process of its own, in a session (no package image of the probes).
- **To run** (from the workspace root; the depot of the run is `/p/tmp/$USER/tw/types/depot`):
  - all probes: `tools-local/onnode.sh -c 16 -t 0:40:00 -- bash wt/types-exp/implementation/types/runall.sh`
  - some: the same with probe names (`p21_union_composes p27_one_rule_of_four`)
  - a probe that hangs, step by step: `runsteps.sh <probe> <limit in s> <step> …` (P22)
  - plain Julia: `V=1 bash run.sh probes/v01_plain.jl` (seconds)
- **Logs:** `logs/<probe>.log`, the output as printed. `common.jl` prints a label and then the value or the error's first line.

| Probe | What it asks | The review |
|---|---|---|
| `p01_nonconcrete_var` | a variable at a union, the trait, `Union{}`, a box: `<:`, the run, `fully_typed` | A, the root |
| `p21_union_composes` | a package, a fully typed caller and a program at `Union{Meters,Seconds}` | A, the root |
| `p23_one_type_assumed` | methods that use that a value typed `T` has the type `T`, at `Union{Int,Float64}` | A, assumption 2 |
| `p24_type_positions` | `zero` and `one` of a union; whether `+` stays inside it; an associated type at a union | A, the proposal; B4 |
| `p25_mixed_stated` | nine signatures that state mixed elements, and what the package check says | A, the recommendation |
| `p27_one_rule_of_four` | one generic method, a checked caller per binding: box, trait, union, one type | A, the table |
| `p05_inference_decides`, `p12_refused_for_another` | a later method that is refused for a member's inferred result | B1 |
| `p02_equality`, `p11_order_battery`, `p22_join_hang` | equality, the order's laws over 75 types, the join that never returns | B2 |
| `p10_callable`, `p13_callable_union` | `Callable` as a bound, as a box, at a union | B3 |
| `p04_assoc_equation` | an equation's function redefined after the membership | B4 |
| `p06_kinds` | a variable in a value's place | B5 |
| `p09_membership_taken_back` | a `Vector{X}` after `delete_membership` | B6 |
| `p15_what_code_sees_of_T`, `p17_union_collapses` | what a method can ask of `T`; `Union{T,Nothing}` at a `T` that holds `Nothing` | smaller; `Option` |
| `p26_no_method_called_typed` | `fully_typed` at a signature no method takes | smaller |
| `p03_specificity`, `p16_abstract_bound` | which method is more specific; bounds by abstract types, literals against `Self` | sound |
| `v01_plain`, `v02_plain` | the same questions in plain Julia | beside the others |

Two logs record a run that was cut on purpose: `p22_join_hang.log` has the steps that were killed at 60 s (`rc=124`) with the stack at the kill.
