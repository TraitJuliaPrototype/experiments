# E-984, stage `keep`: what a check finds is kept across sessions

The user, 2026-12-24: "Caching checks seems the more important high value target." The plan, its rule and its criteria: `writeup/plans/2026-12-24-kept-check.md`. The measurement before it: [E-982](../keep/README.md). It closes findings 796, 797 and 798.

**Build:** @@BUILD@@

**The question.** 90 % of the inference of a session's first check rests on nothing of the program. Can it be kept as Julia keeps code, in an image and ended by its edges, with the verdict of a check from nothing? **What would show it wrong:** a "yes" that is out of date; a list of functions; a verdict that differs.

## 1. The criteria

@@CRITERIA@@

## 2. The rule as built

- **Two owners.** Code that holds for every program belongs to the table of the build's replacements of Base (`TraitWorld._BUILD_BASE`), which is one object in the library's image. The rest belongs to the one check.
- **What decides is noted by inference** (`note_reads_program!`): a frame that read a set's members, a split, the errors a program can raise, or a fact that holds only because a closed program's memberships are final. The note goes to the frame whose result is cached, to its callers and through a cycle. No list of functions.
- **A fact is noted where the answer carries it.** A call that is consistent only because memberships are final is noted where the frame's own result still claims it. Before that, 150 instances were the check's own for a claim that nobody read.
- **Promoted at the check's end** (`closed_keep!`): the code that read nothing and rests on nothing that did.
- **Written by the session** (`src/kept_store.jl`), at its end and in the background, by the store across sessions, for the list of packages loaded. The next session's first check loads it.
- **Ended by edges.** An image's code is validated as any code's is. Three things were new for it:
  - a method of the session that is more specific than a replacement ends the code that called the replacement;
  - a replacement laid after an image was written, for a standard library that is loaded late, ends what it replaces, and what an earlier replacement took;
  - a check's code rests on what its calls were in each pass of inference, not only in the last (section 5).
- **The settings of the build's Base** are laid when the library is precompiled, with the replacements: they are the table's.
- **Two sets are the same where their members are,** not where their number is. An edit can take one member for another.
- **A no is counted from nothing.** The one check's own code is also kept between two questions of a session. What it holds of members may be too much. A yes that counts too many members is still right. Anything else is asked again without that code.

**What the rule does not cover:** the program's own code and all that rests on its members is inferred in each session, and again in each round that finds a member. The walks over the reached code (`closed_note_used!`, the verifier) read all of it, kept or not.

## 3. Where it is kept, and why there

@@WHERE@@

## 4. Where the time goes that is left

@@TIME@@

## 5. What the random edits found

@@EDITS@@

## 6. The gates

| Gate | It holds | The rule taken out, and it fails |
|---|---|---|
| n283 | an edit between two sessions: a method, a more specific one, one of Base's, a membership, a member's method, the package's source | the validation of an image's code (`BREAK=edges`): four stale yes |
| n284 | two programs with other members; an edit between two checks | noting what reads the program (`reads`, `members`); comparing sets by content (`count`) |
| n285 | the build's Base: a replacement laid late, one of a replaced method, a method over either | ending what a replacement replaces (`replaced`): four stale yes; the edge on the session's table (`missing`) |
| n286 | no code of the session's names a check's or kept code, and no kept code names other code | `reads` |
| n287 | the same texts, lines and raising calls from kept code | the records of kept code (`records`) |

`BREAK=<rule>` takes a rule out of the running compiler (`cases.jl`). Logs: @@GATELOGS@@.

## 7. The full checks

@@ORACLES@@

## 8. Choices (mine)

@@CHOICES@@

## 9. Findings

@@FINDINGS@@

## 10. To run

- `tools-local/onnode.sh -c 8 -- env -u JULIA_SESSION_STORE bash experiments/implementation/kept/again.sh 3`: the first check in new sessions, one after the other, from an empty store.
- `turns.sh 3`: base and stage by turns, with files and a terminal, and the first quick binary. `loads.sh 2`: precompilation, loads, sizes.
- `random.sh 20 16`: random edits, within a session and between two. `entries.jl`: the programs of the ports. `corpus.sh`: the must-refuse corpus with and without kept code.
- `why.jl`, `own.jl`, `cutoff.jl`, `firstprof.jl`: what a check still infers itself, and why. `reached.jl`, `undone.jl`: where two checks part. `patch.jl`: a change of the check tried without a build.
