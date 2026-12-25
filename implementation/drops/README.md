# drops (E-990): an image keeps the code that nothing changed

A lookup at a type that names a set drops the methods that do not meet the call. A membership could bring some of them back, so the code records what the drop rests on (compiler §4.8). Two faults of that record, found by stage `ode` (`../ode/README.md`, "The first solve"):
- **941:** a method that no membership can bring back counts as dropped at the set, and a method's type that names a set is recorded as every type.
- **942:** the record "every membership of the set" means "none was added since", and an image's validation reads it as "there is none". The code is lost at its own load.

# What decides

Written before the first run on a changed build. The base is julia f62ad2edb9 with TraitWorld 1a8859d and the ports as merged (`P=main`), or the branches `ode` of the library (4dedaf4) and the port (ee63f2c) (`P=ode`).

1. **No code of an image is lost at its own package's load without a cause that can be named** (`lost.sh`: the four ports in two orders, comp's packages in two orders, the cell; every package of the environment is loaded alone, its dependencies first).
   - At the base (`logs/lost-base-*.log`), `P=main`: 3 lost with the ports in the first order, 10 in the second; `P=ode`: 15 and 22. By a record of every membership: 1 and 1, 13 and 13. The others rest on code of the system image that an earlier load ended (TraitWorld 2, ForwardDiff's `Real` 7). comp's packages: 0. The cell: lost.
   - Wanted: by a record of every membership 0, everywhere. The cell holds. What is left has its cause in the log, and none is a record of a drop.
   - Records of every membership in the images: 1 at the base with `P=main`, 4 with `P=ode`. Wanted: 0, or each explained.
2. **ODECore's first solve** (`P=ode`, `first.sh`): 23.4 ms on the library and port before `ode`, 58.5 ms with them (`../ode/logs/first-times.log`). Wanted: the 34.6 ms are gone; at most 25 ms where the control measures 23.4.
3. **No "no" stays that a membership changes.**
   - The tests of stage `ends` as they are: sweep 0 of 46,312, images 0 of 324,184, `relate` 0 of 108, `callside` 0 of 26, `failed` 0 of 75, m510's random test 0, the fuzz without take-backs 0 of 569,964.
   - New, for what this stage could break: `rand.sh`, random lookups that drop methods (`gen.jl`: another callee, a bound, a nested bound, a supertype, a union, a vararg, an intersection, a kind, `Type{T}`, a variable shared between arguments), asked again after each of a row of memberships. At the base **35 stale answers** of 12,000 lookups in 200 seeds, 20 memberships each (`logs/rand-base.log`): the record of a drop has holes of its own. Wanted: 0.
   - The same lookups in package images, with the memberships in two other packages, in both orders of loading (`randimg.sh`). Wanted: 0.
4. **Fewer codes ended for nothing.** In the same test the base ends 69,593 codes whose lookup finds the same methods, and 2,459 whose lookup changed; 7,963 of its 11,681 records name every type. There is no wanted number; it must fall much, or the narrowing does nothing.
5. **A lookup is not slower**, in instructions: loads (TraitWorld 1.658 G, the ports 5.553 G, four plain packages 1.255 G at the base), a plain definition 6000 times (18.83 G), inference (`comp`'s check, the target session). At most 1 % more on each.
6. **Plain code untouched:** a signature that names no set takes no new step. A trimmed binary grows by at most 1 %.
7. The full oracles once on the final heads: only known failures. `comp`'s verdicts as `../rec/logs/comp`.
