# E-984, stage `keep`: what a check finds is kept across sessions

The plan, its rule and its criteria: `writeup/plans/2026-12-24-kept-check.md`; it names this the most important target. The measurement before it: [E-982](../keep/README.md). It closes findings 796, 797 and 798.

**Build:** julia `keep` 580bb7066a, TraitWorld `keep` 5df2936; the base: julia `next` f62ad2edb9, TraitWorld `unified` 1a8859d (stages `rec` and `ends` merged). A log of an earlier head says so in its first lines.

**After the review** (`writeup/reviews/2026-12-25-keep.md`, `../kept-review/`): findings 950, 951, 952 and 956 are repaired (section 2, "Repaired after the review"), and every comparison is run again with two processes (section 6).

**The question.** 90 % of the inference of a session's first check rests on nothing of the program. Can it be kept as Julia keeps code, in an image and ended by its edges, with the verdict of a check from nothing? **What would show it wrong:** a "yes" that is out of date; a list of functions; a verdict that differs.

**The answer.** Yes, by the plan's rule, with one addition: code whose content depends on the way a question came to it is kept for none (section 2). One criterion is missed: the first check takes 2.0 s, not 1.5 s. What is left is the program's own code, inferred in four rounds. One verdict of 494 random edits differed, on the base too (959, section 6).

## 1. The criteria

| Criterion | Base | Stage | |
|---|---|---|---|
| First check of the target program in a new session ≤ 1.5 s | 6.15 to 6.26 s | 1.95 to 2.13 s | **Missed** |
| First quick binary ≤ 5 s | 7.63 to 7.72 s | 3.40 to 3.51 s | Met |
| Verdicts equal to a check from nothing | | section 6 | Met but for one edit (959), which the base has within a session |
| The packages' precompilation ≤ 10 % longer | library 19.5 s; TraitCSV 15.8, TraitMakie 17.7, TraitDifferentialEquations 20.6 s | library 20.6 s (+6 %); 15.5, 17.4, 20.3 s | Met |
| Loading them no slower than noise | library 200 to 203 ms, the packages 518 to 521 ms | library 202 to 205 ms, the packages 510 to 515 ms | Met |
| A second program's check in the session (no criterion) | 1.04 to 1.11 s | 0.72 to 0.76 s | |
| The target asked again after six other programs (no criterion) | 1.98 to 2.07 s | 1.59 to 1.64 s | |

- Times: `logs/turns-m.log` (base and stage by turns, 3 rounds, with the streams files and a terminal), `logs/loads-m.log` (3 rounds of precompilation, 5 loads each), `logs/turnabout-m.log`. All on one node with no other work, on the final heads.
- The library's image is 26.5 MB, 1.3 MB more. The packages' images are as large as before.
- On nodes three quarters full with others' work, one library commit and one Julia commit earlier: 2.09 to 2.28 s for the first check and 3.65 to 4.08 s for the binary (`logs/turns-g.log`); the library's precompilation +9 to +10 %, and loads too scattered to read (`logs/loads-g.log`).
- The very first session, with no image yet, takes 4.9 s for the target (`logs/again-k.log`). The image is written in the background at its end, in 7 s; it has 38 MB.
- Before stage `rec` was merged the first check took 1.77 to 1.89 s (`logs/turns-a.log` is of that time). `rec`'s test for a hidden recursion, over 11,800 kept instances, and the code it keeps for none cost 0.2 to 0.3 s (`logs/variants-recursion.log`).

## 2. The rule as built

- **Two owners.** Code that holds for every program belongs to the table of the build's replacements of Base (`TraitWorld._BUILD_BASE`), which is one object in the library's image. The rest belongs to the one check.
- **What decides is noted by inference** (`note_reads_program!`): a frame that read a set's members, a split, the errors a program can raise, or a fact that holds only because a closed program's memberships are final. The note goes to the frame whose result is cached, to its callers and through a cycle. No list of functions.
- **A fact is noted where the answer carries it.** A call that is consistent only because memberships are final is noted where the frame's own result still claims it. Before that, 150 instances were the check's own for a claim that nobody read.
- **Promoted at the check's end** (`closed_keep!`): the code that read nothing and rests on nothing that did.
- **Written by the session** (`src/kept_store.jl`), at its end and in the background, by the store across sessions, for the list of packages loaded. The next session's first check loads it.
- **Ended by edges.** An image's code is validated as any code's is. Three things were new for it:
  - a method of the session that is more specific than a replacement ends the code that called the replacement;
  - a replacement laid after an image was written, for a standard library that is loaded late, ends what it replaces, and what an earlier replacement took;
  - a check's code rests on what its calls were in each pass of inference, not only in the last (section 6).
- **The settings of the build's Base** are laid when the library is precompiled, with the replacements: they are the table's.
- **A round ends every caller that rests on what it infers again.** The callers were sought among the code that the compile queue reached. A caller that is inlined wherever it is called is not reached. It went on holding a callee that was inferred with fewer members (finding 871).
  - The callers are now found among all the code of the check: by the edges, through callees inferred with constants, and by the calls that a tree holds (`closed_end_callers!`).
  - On the base the compile queue infers the ended callee again, so there it showed only as refused calls too many. On the stage one interpreter serves every round, and the queue found the ended source.
- **Two sets are the same where their members are,** not where their number is. An edit can take one member for another.
- **What depends on the way a question came is kept for none.** Inference limits a call where a frame above it is a recursion of the same method and the types grow. The same call has another answer where the question begins below that frame.
  - After each question the library looks for such a call in the code that was there (`_hidden_recursion`; `rec`'s rule, `_recursion_grows`, extended). It reads an index of the kept code's calls, and of the frames that got no code; the index is stored in the image with the code.
  - If kept code hid the recursion, that code ends, with what rests on it, and the question is asked again with the rest. After three such rounds it is asked with nothing kept.
  - If the question's own earlier code hid it, the answer stands: it is an empty check's. But the call's caller is noted.
  - In both cases the caller is kept for no program from then on. The image names these instances too.
- **A package's kept verdict that rests on the package being checked waits** for the next check (finding 907, from stage `whole`). It was asked too early, refused for want of the other's verdict, and that answer was kept for the world.
- **A no is counted from nothing.** The one check's own code is also kept between two questions of a session. What it holds of members may be too much. A yes that counts too many members is still right. Anything else is asked again without that code.

**Repaired after the review:**
- **The notes belong to the answer** (951, 952). What inference read of the program and no edge names is a note (`AnswerNote`), of one of five kinds:
  - an operation's call; a set's members as read; a split with no member; a result that an operation's branches forget; a fact of this program alone.
  - `closed_note!` gives a note to the frame that read and to every frame above it, up to the one whose code holds the answer. A frame whose answer gets no code keeps the note on its `InferenceResult`.
  - `take_notes!` hands an answer's notes to whoever takes it from inference's cache. `closed_hold_note!` alone tells the kinds apart: another kind is one branch there.
  - Before, only the last kind went with an answer. A second caller of a call at a constant was not ended where the set had a new member: a stale yes of the check, and a trimmed binary without the member's method.
- **Who takes an answer** (the review's section 3): from inference's cache at constants, `take_notes!`. The optimiser inlines a constant result only where inference took it so. Code from the global cache is named by an edge, and its instance holds the notes. A cycle shares its frames, which note to their callers themselves. Evaluation at compile time notes and leaves an edge. Interpretation at constants leaves the edge to the general code; what it adds is part of 955.
- **The walk over the reached code ends** (950). It infers again only an instance whose answer the reached code took, and that no recursion limited (`ClosedCheck.limited`, kept in the image with the calls). An instance that is only named gave no answer and has no code from nothing either. It was inferred alone, with no frame above to limit its types, and its calls after it.
  - "Only what ended" is not enough as it stands: in a session that loads an image, an instance whose code was another program's has no ended code to show, but a check from nothing gives it code.
- **A killed writer's lock** (956) is taken after 60 s on its own host, where its process is asked for, and after 300 s on another host. A live writer touches the file every 30 s; on its own host its lock is never taken while the process lives, for an hour at most (after that the number may be another process's).

**What the rule does not cover:** the program's own code and all that rests on its members is inferred in each session, and again in each round that finds a member. The walks over the reached code (`closed_note_used!`, the verifier) read all of it, kept or not.

## 3. Where it is kept, and why there

In list images of their own, `<depot>/compiled/v1.13/checks`, by the mechanism of the store across sessions. They are written by a detached process at a session's end and loaded at a session's first check. A list is the packages that the kept code names.

- **Not in the library's image** (step 2 of the plan). Measured: `using TraitWorld` went from 224 to 231 ms to 348 to 370 ms for everyone, the image from 24.5 to 46.5 MB, the library's precompilation from 23 to 29 s. It took the first check only from 6.8 to 6.0 s. (`logs/loads-a.log`, `logs/loadprof-a.log`)
- **Why so little:** 97 % of the kept code is Julia's own, but at the types that the packages' use reaches (`logs/origin-b.log`). The library cannot know them.
- **Not in the packages' images** (step 3): the check's code is inferred in the compiler's world. A package's precompile statement cannot ask for it there.
- An image being written holds none of what a check keeps, but for the checks' own images.

## 4. The key: what an answer depends on

**A kept answer is found by two names, and then validated.** This is the place to check first.

The list's key holds:
- the format (`checks 3`) and the store's own format;
- the cache flags of the session: package images on, debug level, `--check-bounds`, `--inline`, optimization level;
- the facts mode;
- the packages of the list, by UUID and name. TraitWorld is always one.

The image's name holds besides:
- the build id of Base, so of the system image, so of the compiler that infers. Any older build of Julia is refused by it, also one whose recursion rule was another;
- the CPU target;
- the build id of each package of the list. TraitWorld's build id names the settings and the replacements of the build's Base (they are in its image), and its preference for the bounds engine, which is a compile-time one.

At the load:
- every package that the image's header requires must be loaded, at the build it had (`.built`, then the header), and the checksums must hold;
- each code instance is validated by its edges, in the session's world, as any image's code is. Where it rests on a replacement, the edge is asked in the table of the replacements.

Left out of the key, and why that is safe:

| Left out | What holds it |
|---|---|
| Packages loaded beyond the list, and their methods | The edges: a more specific method, a deleted one, or a method for a call that had none ends the code. Gate n283 |
| The session's methods, types and memberships | The edges, for a membership too. Code that names a type of `Main` is never written. Gates n283, n284 |
| Replacements of a standard library that is loaded later | They end what they replace, after the load. Gate n285 |
| What the program is: its members, splits, errors | Code that read them is never kept, nor what rests on it. Gates n284, n286 |
| The question that made the code | What depends on it is kept for none (section 2), and each question tests what it read. Gates n281, n287 |
| Coverage, allocation logs, no package images, `--compile` | The store is off |
| Module settings that a session changes in a package (`Experimental.@max_methods`) | **Not held.** Plain Julia's package images have the same gap |
| A session that redefines the compiler or the library's own functions | **Not held.** The check's code runs in the compiler's world, as on the base |

## 5. Where the time goes that is left

The first check of the target, 2.0 to 2.1 s (`logs/own-f.log`, `logs/rounds-f.log`, of an earlier commit; `logs/rounds-k.log`, of the heads before the review, has the same number of instances in each round):

- 0.16 s: loading the image and validating it.
- **1.2 s: inference in four rounds** (576, 349, 217 and 76 ms; each times in a session whose code is compiled). A round that finds a new member ends the code that read the set, and what rests on it.
- 0.1 s: walking the reached code, once a round. The verifier and the reports are the rest, with `rec`'s test at 0.1 s.
- **The program's own code is inferred 1619 times for 719 instances that hold at the end.** The 900 that a later round ended took 1.27 of 1.95 s.

So the rest is not a matter of what is kept across sessions. **The way to 1.5 s is fewer rounds,** or a round that infers a caller again only where a callee's result changed. The second was measured at about 0.12 s; not built. The first is not measured.

Findings 797 and 798, Julia compiling the check's own code: it is now in Julia's and the library's images (`contrib/generate_precompile.jl`, `src/report_workload.jl`).

## 6. What the comparisons found

**Each comparison is of two processes** (`sides.jl`): one asks as a session does, the other keeps nothing from its first question on. The first round of this stage turned the keeping off and on within one process. A question asked so disturbs the later ones (954), so its "no verdict differs" was not shown. All of it is run again here.

| Compared | Result | Log |
|---|---|---|
| The review's generated programs, seeds 1 to 300, a process each, no edits | 258 compared, 1290 questions, 78 refused: **0 verdicts differ** | `sides-stage-plain-m.log` |
| The same, four edits a seed, some undone | 258 compared, 2912 questions, 455 refused: **0 verdicts differ** | `sides-stage-edits-m.log` |
| The base, no edits; with edits | 259 and 258 compared: 0 differ; 1 differs (seed 94, a no where nothing gives a yes, after an edit is undone) | `sides-base-plain-m.log`, `sides-base-edits-m.log` |
| 150 entries of the ports in random order, in three sessions one after another | 450 the same, texts too; 148 of 150 accepted. In the later sessions 8.4 to 8.6 s, from nothing 25.5 s | `many-m.log` |
| comp's 30 calls, the same | 90 the same, texts too; 1.4 to 1.5 s against 4.1 s | `many-m.log` |
| The programs of the ports, seven, each twice | the same, texts too | `entries-m.log` |
| Random edits, within a session and before a session's first question | 367 within, 127 between two sessions, four seeds; 145 refused; 34 more could not be made. **One verdict differs** (959, below). 7 are refused on both sides with other refused calls (863), 4 have another text | `random-m.log`, `random2-m.log` |
| 200 random edits, from nothing, base against stage | the same verdicts: 199 alike, 35 of them refused, 18 that could not be made; one refused on both sides lists an error by name more (863) | `base-m.log` |
| The review's packages A, B and a user: 29 edits within a session, 29 before a session's first question | as from nothing | `cross-m.log` |
| The store (`../kept-review/store.sh`): four writers at once, a killed one, images cut short or of another build | as from nothing; a session a minute after the kill has its image written, and the next loads it | `store-m.log` |
| The must-refuse corpus, with and without kept code | the same, line by line: 366 of 484 pass, 118 expected failures | `corpus-m.log` |
| 36 pairs of questions whose recursions grow | the base has 2 wrong, the stage none | `hidden-m.log` |

**The one that differs** (959): `Base.__unsafe_string!(::String, ::SubString{String}, ::Int)` is given a method whose result is `Any`; the smaller program is asked. With what an earlier question left the answer is yes, from nothing no.
- The refused call is `string("…", n, "…")` in `show_circular`. From nothing, a frame of `string` is open above it, in the same cycle, and inference limits the call to `string(::String, ::Any...)`. In kept code the call has its own types, and is resolved. So the yes is sound, but a build from nothing would refuse the program.
- It is the order of inference (863): with nothing kept, one of six other orders gives the yes too (`order.jl`, `logs/order-m.log`). **So a verdict can follow the order.** The first round said that it was not seen.
- The base says yes too where it asked before in the session. **What the stage adds:** a new session that loads the image says yes, and a new session of the base says no.
- `_hidden_recursion` (section 2) does not see it. It looks for a frame of the method with a caller of the caller's method. Inference asks that of every frame in the open cycle.
- Not repaired: the answer from nothing is itself one of several. The rule to look for is one answer for a cycle, wherever inference enters it (954 asks the same).

**The seeds that do not end** in 150 s: 42 of 300 on the stage, with and without edits, the same seeds with nothing kept. On the base 41 (with edits, seed 72 besides, with nothing kept), the same but seed 99, where its check raises an error first (957); asked by itself, that seed does not end there either.
- The review counted about 60 with two seeds a process: the seed after an endless one was lost with it.
- Looked at: seeds 4, 26 and 99 (`endless.jl`, `logs/endless-m.log`). A session's inference of the same entries ends in 0.1 s. In the check no instance is added in 30 s (`logs/watch-m.log`): one inference goes on, over a result's type that grows.
- The smallest such program (958, `results.jl`, `logs/results-m.log`): `two(n) = n == 0 ? 1.0 : (two(n - 1), two(n - 1))`. The check has no answer in 60 s, on the stage and on the base. `nest(n) = n == 0 ? 1.0 : (nest(n - 1),)` is accepted.
- So 950 is repaired, and these are another matter, older than this stage.

**These comparisons cannot see a fault of the rounds** (871, 952): both sides use the same rounds. The library's `verify.jl` saw 871. n284 asks the property itself, n307 runs the binaries.

What earlier runs of these comparisons found, each repaired before the final heads:
- a fault that was repaired stayed refused for the rest of the session. The base has it too (`logs/basecases.log`);
- a method laid in an overlay table after a lookup there was not found by the next lookup. Plain Julia v1.13.2 has it too;
- a kept tree had lost its arguments' types when it was read again, and refused `finalizer(f, x)`;
- the check crashed on a caught exception that inference knows by its fields. On the base `fully_typed`, `make_executable` and the session's own hook all fail so. The stage accepts such a program, and its quick and full binaries run.

## 7. The gates

| Gate | It holds | The rule taken out, and it fails |
|---|---|---|
| n283 | an edit between two sessions: a method, a more specific one, one of Base's, a membership, a member's method, the package's source | the validation of an image's code (`BREAK=edges`): four stale yes |
| n284 | two programs with other members; an edit between two checks; no code of a check rests on code that ended (871) | noting what reads the program (`reads`, `members`); comparing sets by content (`count`); ending the callers (`callers`) |
| n285 | the build's Base: a replacement laid late, one of a replaced method, a method over either | ending what a replacement replaces (`replaced`): four stale yes; the edge on the session's table (`missing`) |
| n286 | no code of the session's names a check's or kept code, and no kept code names other code | `reads` |
| n287 | the same texts, lines and raising calls from kept code; a recursion that kept code would hide, across two sessions, and what hid it kept no more; a package's verdict that waits (907) | the records of kept code (`records`); the test for a hidden recursion (`hidden`) |
| n305 | a check of a recursion that grows its types ends (950), four programs | the walk's old rule (`walk`): no answer in 300 s |
| n306 | an answer with its notes (951): a member new to the second caller of a call at a constant; a member that only an operation makes | the notes of an answer (`notes`): the first case is a stale yes; the second holds without them |
| n307 | trimmed binaries of `b1`, `b2`, `b3` print what the session prints (952) | on the base `b1` and `b3` die with a `MethodError` |

n283 also holds the killed writer's lock (956). `BREAK=<rule>` takes a rule out of the running compiler (`cases.jl`). Logs: `logs/gates-m.log`; `logs/brk-m.log`, fourteen breaks and fourteen failures, and n307 on the base. n261, n267, n279 to n282 and n293 hold too (`logs/gates2-m.log`). The review's `hang.jl` answers in 0.5 s (`logs/hang-m.log`), its `local.jl` says no after the edit (`logs/local-m.log`).

## 8. The full checks

On the heads named at the top (`../oracle-runs/keep/`). "Known" is what the base has too.

| Check | Result |
|---|---|
| gates | 290 pass, 2 fail: n75 and n130, known |
| must-refuse corpus, engine off | 366 of 484 pass, 118 known |
| must-refuse corpus, engine on, a process per row | 470 of 484 pass, 13 known, P1 fails; the same rows as on the base of the first round; 0 hits of the tripwire (`logs/rows-keep-j.log`, `logs/rows-base.log`) |
| the library's tests | 28 of 29 files, the other known (309) |
| base, scan, record | known failures only: 2 (304), 2 (E-615), 785 |
| trimmed builds of the ports | 4 programs, 0 errors, outputs and pictures equal |
| the C analyzer | 12 files, 0 findings |
| the ports' suites | 2 known failures (E-373) |
| the Compiler's own tests | three failures, `invalidation.jl` 108, 211 and 273, the same as on the base (`logs/ctests.log`) |
| comp's whole test (`comp/`) | the verdict of every module as in `rec`'s logs; one program more than there is accepted, `f6` (861). All trimmed binaries run with equal output but `pnb6`, which has 16 verifier errors on the base too. |

## 9. Choices (mine)

1. **An image of their own for the checks,** loaded at the first check, not the library's or the packages' images (section 3).
2. **The settings and replacements of the build's Base are laid when the library is precompiled,** so its build id names them.
3. **The library promotes the code, not the compiler:** `closed_keep!` is asked after the check, once the test for a hidden recursion has run.
4. **Neither the limiting frame nor the call's caller is kept.** An earlier form kept the caller and not the frame. It was right, but each later question that made the frame was asked again from nothing: 5.5 s where the base takes 2.1 s. `turnabout.jl` found it; the plan's criteria would not have.
5. **Where kept code hid a recursion, the question is asked again without that code,** not with nothing.
6. **The index of the kept code's calls is stored with the code:** 31.6 to 36.4 MB. Building it at each question cost more than reading it.
7. **A no is counted from nothing, a yes is not.** A yes that counts too many members is still right.
8. **`builds_ahead` still asks each entry from nothing,** as on the base. It takes 18 minutes over comp. It could read kept code; not done here.
9. **The library's workload checks a trivial program.** A larger one made precompilation 15 % longer and the first check no faster (`logs/workload-variants.log`).

## 10. Findings

796, 797, 798 and 907 are closed; so are the review's 950, 951, 952 and 956 (section 2). Its 953, 954, 955 and 957 are not this stage's, and stand. New:

- **860** Code that a question makes beside other code hides a recursion from a later question, so a verdict depends on what was asked before. The base too, after `rec`: 2 of 36 pairs of `hidden.jl`. Repaired; n287.
- **861** A program that catches an exception whose fields inference knows (`throw(DomainError(n)) catch e`) crashes the check and both builds with a `TypeError`. The base too. Repaired; n261 holds it. That gate and comp's `f6` had taken the crash for a call left to run time.
- **862** A fault that is repaired in a session stays refused there, where it widened a loop's variable or swapped a member. The base too. Repaired; n284.
- **863** Open. In a program that is refused, the number and the text of the refused calls follow the order of inference (143, 117 or 212 for one edit), and so do the errors that it lists by name. The base too. A verdict can follow it too: 959.
- **864** A method added to an overlay table does not end what that table's own cache holds, so a lookup finds the old one. Plain Julia v1.13.2 too. Repaired, since the replacements rest on it; n285.
- **865** Open. A refusal's text says "the type it had in this session" of a call that inference evaluated while compiling, which no run made. It reads the session's own code only now, not a check's.
- **866** Open. How a text writes a call that follows from a refused one differs at the first question of a session. The base too.
- **867** Open. A trimmed program with the engine's packages is 0.3 to 0.6 % larger (11 to 28 kB): the empty modules of the build's replacements (`BuildBase_*`) stay in it. No kept code is.
- **868** Open. 11 to 26 signatures of a list cannot be written as source and are inferred again in each session.
- **869** Gate n91 called a runtime function with three of its four arguments and passed by luck. Repaired; it also expects the new answer, 3: a member was noted.
- **870** Open. A session's change of a module's inference settings ends no kept code (section 4). Plain Julia's package images too.
- **871** Between two rounds of a check, a caller that is only inlined kept what it had inferred with fewer members. On the stage a member was then missed (`passed9m` in the library's `verify.jl`), and the program was refused with 5 calls, not 1; on the base with 3. **I could not make a wrong yes of it, in three tries, but the rule allowed one.** Repaired for checks; n284. For a build under `--trim` the review probed it: 952, repaired, and 953, open.
- **872** Open. A process whose tasks raise in a loop as it ends sometimes loses its output and exits with 0. Gate n155 failed by it once in the full checks. Run alone, the process loses its output in 5 of 2500 runs on the stage and in 5 of 2500 on the base (`logs/n155.log`).
- **958** Open. The check does not end on `two(n) = n == 0 ? 1.0 : (two(n - 1), two(n - 1))`: a recursion whose result's type holds itself twice. A session's inference ends at once. The base too. It is what keeps 42 of the review's 300 seeds from an answer (section 6; `results.jl`).
- **959** Open. A verdict that follows the order of inference: one edit of the 494 random ones is accepted with what an earlier question left, and refused from nothing. The base too, within a session; on the stage also across sessions. The yes is sound, but a build from nothing would refuse (section 6; `logs/one-edit-m.log`).
- **C-259** `jl_member_note_use` answers 3 and 4 where a resolved call rests on a member's check. A caller that tests for 0 must follow.

## 11. To run

- `tools-local/onnode.sh -c 8 -- env -u JULIA_SESSION_STORE bash experiments/implementation/kept/again.sh 3`: the first check in new sessions, one after the other, from an empty store.
- `turns.sh 3`: base and stage by turns, with files and a terminal, and the first quick binary. `loads.sh 2`: precompilation, loads, sizes.
- `turnabout.jl`: eight programs by turns in one session. `limiting.jl`: which kept call hid which recursion. `many.sh`: many entries across sessions.
- `random.sh 20 16`: random edits, within a session and between two. `entries.sh`: the programs of the ports. `corpus.sh`: the must-refuse corpus with and without kept code.
- `why.jl`, `own.jl`, `cutoff.jl`, `firstprof.jl`: what a check still infers itself, and why. `patch.jl`: a change of the check tried without a build.
- `sides.jl`, `sides.py`: the two processes of every comparison, by `SIDE=keep|never`, and what compares their answers. **Never set `_KEEP_CHECKS[] = false` between two questions of one process** (954). `order.jl`: one edit from nothing in several orders (`SIDE=never`).
- The review's sweep: `RV=keep-rv ARM=stage bash ../kept-review/sides.sh 1 300 1 40 [edits]`; must print `VERDICT 0`. `endless.sh <seed>...`, `results.jl`: the programs that do not end.
- Logs named `-m` are of the final heads. `-k` is of the heads before the review. The logs that no section cites are of earlier commits of the stage; each names its commit.
