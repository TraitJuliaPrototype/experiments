# edge (E-996): code taken without a dispatch rests on the call it answers (finding 1009)

On `next` a correct program keeps an old answer after a more specific method is defined (`../firstuse/README.md`, "Found on the way").

**Builds.** Base ("`next`"): julia 569d9b62df (`wt/join-julia`, read only), TraitWorld 4e093c2, the ports as merged. Stage: the branch `edge` of julia (`wt/edge-julia`); the library and the ports are not changed.

# What decides, written before the first run on a changed build

*Nothing in this section is changed after the first run.*

The diagnosis to check: an operation's call at a set is split over the set's first members. A branch that is inlined or called directly records an `invoke` edge at the method's signature. The split itself records no edge, on purpose. So nothing says that the branch's *lookup* must still find this method.

The rule proposed: such a branch has the edges of an ordinary call at the branch's type. These are its lookup (the methods, and the memberships a dropped method lacks) and the code.

1. **The case.** `../firstuse/stale.jl`: 12 of 30 rows stale on `next`, 0 here. The same case across a package image: stale on `next`, right here.
2. **The random programs** (this directory, `gen.jl`): correct programs only, operations called at values known by their trait, then methods added, replaced and deleted, memberships declared and taken back, in a session and across images. Wanted: stale answers on `next`, none here, with the same seeds.
3. **The same pattern elsewhere:** every place of our changes that uses code without a dispatch has a verdict, and a test where one is possible.
4. **The cost,** against `next` by turns, within 2 %: the codes that end when the ports load; what ends in `drops`' random test; ODECore's first solve; the target session without its builds; the first check of a new session. Where it is more, a profile says why.
5. **The gates** n322 on fail on `next` and pass here. The oracles fail only where `tools/oracles/known.txt` says so; `comp` gives the verdicts of `../join/logs/comp`.

What would show the rule wrong:
- a stale answer that is left, in a program whose answers all come through a split;
- code that ends at a load though no lookup of its branches changed (then the edge is wider than the branch);
- a caller that ends because code *below* a branch called through a pointer ended (open issue 167: such an invalidation stops at the branch).
