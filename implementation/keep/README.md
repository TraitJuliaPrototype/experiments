# E-982: what of a session's first check could be kept from an earlier one

**The question** (findings 796 to 798): the check of the target program takes about 5.5 s in each new session, and nothing of it is kept. How much of it depends on the program? **What would change the design:** if most of it read the program's members or types, keeping it would save little.

**The probe** (`probe.jl`): the target session's `main` is checked as its build checks it. Then each code instance the check made is put in one of three groups. **The trees:** stage `quick`'s (TraitWorld a36cf95, julia 38e69505a4). Two runs, side by side, on a node at load 38 of 128. `logs/probe-1.log`, `logs/probe-2.log`.

| | Instances | Of the inference time (5.1 s) |
|---|---|---|
| **Neither reads a member nor names a type of the session** | 12,610 | **90 %** |
| Reads the program's members, itself or by a callee | 291 | 9 % |
| Names a type of the session | 58 | 1 % |

- **4.3 s of the 5.1 s is Base's own code,** the same in every session.
- **The check with everything kept** (the same entry asked again): 0.20 to 0.26 s.
- **Keeping it is cheap:** the 12,610 typed trees are 4.2 MB compressed, and are read back in 50 to 65 ms.
- An instance "reads members" where its inference met a call at a set, a split or the raised errors (`ClosedCheck.opinsts`), or where it rests on such a one, by its edges.

**What the probe does not say:** whether an instance kept by one session is valid in the next: that is the work of its edges, as for any code in an image. And whether an answer depends on the order of the questions (finding 759, stage `rec`).

To run: `tools-local/onnode.sh -c 8 -m 40G -t 20:00 -- bash experiments/implementation/keep/run.sh`.
