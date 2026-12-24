# E-983: `compiled_for` and the full build as the session's last step

**The question** (the user, 2026-12-24: "a good addition for the demonstration session would be to then use compile_for and the full build to get a fast and small binary."): how much faster is the small binary, and how much of it is `compiled_for`?

**The program** (`fast.jl`): the target session's fit, then the uncertainty of the forecast: many draws of the parameters around the fit, each one solved (`Tsit5`, two or three groups, a day). **The trees:** stage `quick`'s (TraitWorld a36cf95, julia 38e69505a4). One node, 8 cores, load 36 of 128. `logs/fast.log`.

| | The right-hand side as it is | `compiled_for(decay!)` | Size | Built in |
|---|---|---|---|---|
| The session, 5,000 draws, after the first run | 63 ms | 30 ms | — | — |
| The quick binary, 20,000 draws | 260 ms (65 for 5,000) | not run | 5.7 MB beside the prepared image | 16.4 s, on a new depot |
| **The small binary, 20,000 draws** | **74 ms (19 for 5,000)** | 75 ms | 9.2 MB | 33 to 38 s |

The binaries: five runs each, equal within 2 %. The session: one run each.

- **The full build alone makes this step 3.5 times faster than the quick one.** A whole run takes 0.14 s, against 1.25 s.
- **In the small binary `compiled_for` changes nothing here.** The build knows that one function reaches the box, so it can call it directly. (Read from the times; the code was not looked at.)
- **In the session it makes the step twice as fast.** So it belongs in the step before: where the simulation is run many times while working.
- **What it does not say:** a program that hands several functions to one solver, or a larger right-hand side.

To run: `tools-local/onnode.sh -c 8 -m 40G -t 20:00 -- bash experiments/implementation/fast/run.sh`.
