# FT-5: rules 17 and 19 (W-192)

Stage FT-5 of [the implementation plan for fully typed packages](../../../writeup/plans/2026-12-09-fully-typed-packages-implementation.md)
(§4, "FT-5. Rules 17 and 19"): the design's rules 17 and 19 in [the design note](../../../writeup/plans/2026-12-09-fully-typed-packages.md).
By one Opus agent, directed by the main session; no further agent. The stage ended early at the coordinator's request
(usage): what is done, partly done and not started is listed below for a fresh session.

## State for a fresh session

**Done.**
- Library: `wt/ft1-tw`, branch `ft5`, b131619 and dce6398 (the head: the fix; pushed), on TraitWorld `unified` ac66e13. Julia: `wt/ft1-julia`, branch
  `ft5` at `next` 58898c30b2, **no change to Julia** (built there on a node, 2026-12-09).
- Rule 19, the second net (`src/composing.jl`):
  - A checked module's package check keeps rule 14's residuals (`_check_methods(…; residuals)`): each as the entry, Julia's
    undeclared function, and the call with each stand-in a variable `V<k>` of the entry. They are registered in the
    session and kept in the package's image as the binding `__tw_residuals__` of its root module (as
    `__tw_joint_owners__`); it also marks the package as checked. An image's are registered at its load
    (`Base.package_callbacks`).
  - At each module's end while a package precompiles (`_second_net_at_end`): each method of the module, at a type of
    its package, of a function with residuals is intersected with each residual; where it fixes a variable to the
    package's type, the entry is checked at that signature. Each membership the module declared (`@implement X S`,
    concrete `S`) in a checked package's trait: the methods at the trait at `S` (traits §16's compile requests) are
    checked there. The check is `fully_typed_by_type(sig; package = true)`; a finding is a "no method" refused or
    reported there, or a refusal.
  - Reported with `@warn` (the type's owner's message: P's method or membership, Q's entry, the residual, the faults);
    refused in a module in `@enforce_fully_typed` (`AddedBehaviourError`, the precompile fails). `check_added_behaviour(M)`
    in a session. `JULIA_TW_SECOND_NET=0` turns it off.
- Rule 17 (`src/composing.jl`):
  - A membership's ambiguity at the second load is the runtime's existing report at the image's activation
    (`jl_memberships_activated`, `gf.c`); FT-5 adds nothing there and the gate shows it.
  - Methods: the image hook stashes an image's methods; after the load (`Base.package_callbacks`) each one whose
    function has a method at a trait or in a module in a fully typed mode is asked against the methods of other packages
    (`method_ambiguities`): at each concrete member the session has where either signature names a trait (members this
    load activated are left to the runtime's report), else `Base.isambiguous` where one method is in a fully typed
    module. Reported once per pair (`@warn`), never refused. A method at a trait defined in a session is asked the same
    at its definition.
- Gates `../gates/n93_added_behaviour_checked.jl` and `../gates/n94_ambiguity_loaded_together.jl` (entries in the
  gates' README); both pass (`logs/n93_added_behaviour_checked-r3.log`, `logs/n94_ambiguity_loaded_together-r3.log`).

**Partly done.**
- `_check_methods` gained switches for the net (`css`, `walk`, `boundary`, `lists`). The net first used it in one batch
  per checked package and found no "no method" where `fully_typed_by_type(…; package = true)` refused two (`debug_n93.jl`).
  The cause was a bug of this stage (a leftover line shadowed `lists`), found by n82 and n83 and fixed in the head. The
  net still asks `fully_typed_by_type` once per item; the batch, one closed check per checked package, is the cheaper
  form and is not tried again.
- The whole gate suite ran once, on b131619 (before the fix); after the fix only n36, n82, n83, n93 and n94 ran again.

**Not started.**
- The cost control (a package's precompile with the second net and without it, twice, on TableCore or ODECore). It
  needs a package that adds methods or memberships to a checked one; `controls.sh x8` names a script `x8.jl` that does
  not exist. E-578 and E-579 are not used.
- Gate n95 (unused). Deviation rows T-184 to T-187 and Julia change rows 300 to 305: none used.

## How to run

On a compute node, from the workspace root: `tools-local/onnode.sh -c 8 -- bash experiments/implementation/ft5/controls.sh <what> <tag>`
(`gate <name>`, `quick`, `gates`, `libtests`). `debug_n93.jl` (run with `--project=wt/ft1-tw`) prints the net's items
and both checks at them.

## Choices (mine)

1. **What "the packages it adds methods to" reaches** (rule 19): the checked packages' entries whose code answers to the
   method: those that rest on its function at a variable of their own (rule 14's residual, the case the rule names), and
   the methods at a trait the package joins. Not every caller of the function in Base.
2. **Which packages are checked:** those whose package check ran (a fully typed mode, or `JULIA_TW_PACKAGE_CHECK`); a
   plain package's code is not checked at the new types. The net itself runs in every package's precompile, but
   costs nothing where no residual's function has a method of the package and no membership enters a checked trait.
3. **Severity:** reported to the type's owner; refused only where that package is in `@enforce_fully_typed` (rule 1).
4. **The residuals live in the package's image** as a binding of its root module, `__tw_residuals__`.
5. **Rule 17's scope:** a pair where one method names a trait or is in a fully typed module. Plain packages' ambiguities
   among themselves stay Julia's (`Test.detect_ambiguities`): loading plain packages reports nothing new and asks
   nothing beyond a lookup per method of a function in scope.
6. **The net checks at precompile only,** not at a later load: two packages that know nothing of each other are the
   program's check (the design note's §5 says so).

## Proposals for the rules

- Rule 19 as written says "the packages it adds methods to"; the code it reaches is the code that rests on the function
  it adds a method to (choice 1). Proposed wording: "the code of checked packages that rests on a function it adds a
  method to, or on a trait it joins".
- Rule 17's membership half needs nothing new: the runtime's report at a membership's activation already is it.

## Results (2026-12-09)

Build: julia `ft5` 58898c30b2 (built 2026-12-09, a compute node), TraitWorld `ft5` b131619, and dce6398 (the fix) where stated; product setting, strict mode
off; one run each.

| What | Result | Log |
|---|---|---|
| n93, n94 | pass | `logs/n93_added_behaviour_checked-r3.log`, `logs/n94_ambiguity_loaded_together-r3.log` |
| gates in force, stage gates (b131619) | 122 of 125, stage gates 9 of 9; failing n36 (the two load callbacks outside the deep class), n82 and n83 (the shadowed `lists`) | `logs/gates-r1.log` |
| n36, n82, n83, n93, n94 on the head (the fix) | pass | `logs/<gate>-r4.log` |
| n82, n83 on the base library (ac66e13), same Julia | pass: the failures were this stage's | `logs/<gate>-base-ac66e13.log` |
| library's tests, each file (b131619) | 24 of 26; verify.jl:231 and declared.jl:63 fail, as on the parent (FT-4's README) | `logs/libtests-each-r1.log` |
