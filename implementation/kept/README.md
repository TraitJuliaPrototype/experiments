# E-984, stage `keep`: what a check finds is kept across sessions

The plan, its rule and its criteria: `writeup/plans/2026-12-24-kept-check.md`; it names this the most important target. The measurement before it: [E-982](../keep/README.md). It closes findings 796, 797 and 798.

**Build:** julia `keep` 711aa2ec6f, TraitWorld `keep` 56ea5ba; the base: julia `next` fcec20aeef, TraitWorld `unified` f665c26 (stage `rec` merged). A log of an earlier head says so in its first lines.

**The question.** 90 % of the inference of a session's first check rests on nothing of the program. Can it be kept as Julia keeps code, in an image and ended by its edges, with the verdict of a check from nothing? **What would show it wrong:** a "yes" that is out of date; a list of functions; a verdict that differs.

**The answer.** Yes, by the plan's rule, with one addition: code whose content depends on the way a question came to it is kept for none (section 2). One criterion is missed: the first check takes 2.0 s, not 1.5 s. What is left is the program's own code, inferred in four rounds.

## 1. The criteria

| Criterion | Base | Stage | |
|---|---|---|---|
| First check of the target program in a new session ≤ 1.5 s | 6.15 to 6.20 s | 1.98 to 2.15 s | **Missed** |
| First quick binary ≤ 5 s | 7.67 to 7.79 s | 3.70 to 3.77 s | Met |
| Verdicts equal to a check from nothing | | section 6: no verdict differs | Met |
| The packages' precompilation ≤ 10 % longer | library 20.2 s; TraitCSV 16.0, TraitMakie 18.1, TraitDifferentialEquations 21.9 s | library 21.5 s (+6 %); 15.6, 17.8, 21.6 s | Met |
| Loading them no slower than noise | library 229 to 235 ms, the packages 526 to 544 ms | library 232 to 235 ms, the packages 519 to 526 ms | Met |
| A second program's check in the session (no criterion) | 1.10 to 1.12 s | 0.72 to 0.74 s | |
| The target asked again after six other programs (no criterion) | 2.02 to 2.11 s | 1.57 to 1.63 s | |

- Times: `logs/turns-k.log` (base and stage by turns, 3 rounds, with the streams files and a terminal), `logs/loads-k.log` (3 rounds of precompilation, 5 loads each), `logs/turnabout-k.log`. All on one node with no other work, on the final heads.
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

The first check of the target, 2.0 to 2.1 s (`logs/own-f.log`, `logs/rounds-f.log`, of an earlier commit; `logs/rounds-k.log`, of the final heads, has the same number of instances in each round):

- 0.16 s: loading the image and validating it.
- **1.2 s: inference in four rounds** (576, 349, 217 and 76 ms; each times in a session whose code is compiled). A round that finds a new member ends the code that read the set, and what rests on it.
- 0.1 s: walking the reached code, once a round. The verifier and the reports are the rest, with `rec`'s test at 0.1 s.
- **The program's own code is inferred 1619 times for 719 instances that hold at the end.** The 900 that a later round ended took 1.27 of 1.95 s.

So the rest is not a matter of what is kept across sessions. **The way to 1.5 s is fewer rounds,** or a round that infers a caller again only where a callee's result changed. The second was measured at about 0.12 s; not built. The first is not measured.

Findings 797 and 798, Julia compiling the check's own code: it is now in Julia's and the library's images (`contrib/generate_precompile.jl`, `src/report_workload.jl`).

## 6. What the comparisons found

No verdict differs, in any of these:

| Compared | Result | Log |
|---|---|---|
| 150 entries of the ports in random order, in three sessions one after another; each then from nothing | 450 the same, texts too; 148 of 150 accepted. With what is kept 8.7 to 8.8 s in the later sessions, from nothing 25.0 s | `many-k.log` |
| comp's 30 calls, the same | 90 the same, texts too; 1.4 s against 3.5 s | `many-k.log` |
| The programs of the ports, seven | the same, texts too | `entries-k.log` |
| Random edits within a session (97) and between two (30); five more could not be made | 124 the same, 38 of them refused; one of the 124 with another text. **3 are refused on both sides with other refused calls** | `random-k.log` |
| 200 random edits, from nothing, base against stage | the same, 51 refused; 20 more could not be made | `base-k.log` |
| The must-refuse corpus, with and without kept code | the same, line by line: 366 of 484 pass, 118 expected failures | `corpus-k.log` |
| 36 pairs of questions whose recursions grow | the base has 2 wrong, the stage none | `hidden-k.log` |

**The three are the order of inference, as far as I can show** (finding 863). `order.jl` asks the same edited program from nothing, with other instances inferred first (`logs/order-k.log`).
- Two of them (`promote`, `divrem`): the base's own refused calls go from 143 to 117 or 212, and from 142 to 80, by the order alone. The kept answer is among such values.
- The third (`Base.tail` of three tuples): kept code gives 51 refused calls, nothing gives 46. The base gave 46 in all six orders. The stage with nothing kept gave 50 in one of its orders, with calls of the same form. So the order alone moves it on the stage; on the base I did not see it for this edit. I saw it there for another edit of `Base.tail` (`logs/order-c.log`).
- No verdict followed the order in any run.

**These comparisons could not see finding 871.** Both sides use the same rounds. The library's own test `verify.jl` saw it, in the full checks. n284 now asks the property itself.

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

`BREAK=<rule>` takes a rule out of the running compiler (`cases.jl`). Logs: `logs/gates-k.log`; `logs/brk-k.log`, twelve breaks and twelve failures. n267, n279 to n282 and n293 hold too (`logs/gates-k.log`).

## 8. The full checks

On the heads named at the top (`../oracle-runs/keep/`). "Known" is what the base has too.

| Check | Result |
|---|---|
| gates | 283 pass, 3 fail: n75 and n130, known; n155, the rare loss of a process's output (872). Its rate alone is the base's |
| must-refuse corpus, engine off | 366 of 484 pass, 118 known |
| must-refuse corpus, engine on, a process per row | 470 of 484 pass, 13 known, P1 fails; the same rows as on the base; 0 hits of the tripwire (`logs/rows-keep-j.log`, `logs/rows-base.log`) |
| the library's tests | 28 of 29 files, the other known (309) |
| base, scan, record | known failures only: 2 (304), 2 (E-615), 785 |
| trimmed builds of the ports | 4 programs, 0 errors, outputs and pictures equal |
| the C analyzer | 12 files, 0 findings |
| the ports' suites | 2 known failures (E-373) |
| the Compiler's own tests | three failures, `invalidation.jl` 108, 211 and 273, the same as on the base (`logs/ctests.log`) |
| comp's whole test (`comp/`) | the verdict of every module as in `rec`'s logs; one program more is accepted, `f6` (861). All trimmed binaries run with equal output but `pnb6`, which has 16 verifier errors on the base too. |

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

796, 797, 798 and 907 are closed. New:

- **860** Code that a question makes beside other code hides a recursion from a later question, so a verdict depends on what was asked before. The base too, after `rec`: 2 of 36 pairs of `hidden.jl`. Repaired; n287.
- **861** A program that catches an exception whose fields inference knows (`throw(DomainError(n)) catch e`) crashes the check and both builds with a `TypeError`. The base too. Repaired; n261 holds it. That gate and comp's `f6` had taken the crash for a call left to run time.
- **862** A fault that is repaired in a session stays refused there, where it widened a loop's variable or swapped a member. The base too. Repaired; n284.
- **863** Open. In a program that is refused, the number and the text of the refused calls follow the order of inference (143, 117 or 212 for one edit), and so do the errors that it lists by name. The base too. No verdict was seen to follow it.
- **864** A method added to an overlay table does not end what that table's own cache holds, so a lookup finds the old one. Plain Julia v1.13.2 too. Repaired, since the replacements rest on it; n285.
- **865** Open. A refusal's text says "the type it had in this session" of a call that inference evaluated while compiling, which no run made. It reads the session's own code only now, not a check's.
- **866** Open. How a text writes a call that follows from a refused one differs at the first question of a session. The base too.
- **867** Open. A trimmed program with the engine's packages is 0.3 to 0.6 % larger (11 to 28 kB): the empty modules of the build's replacements (`BuildBase_*`) stay in it. No kept code is.
- **868** Open. 11 to 26 signatures of a list cannot be written as source and are inferred again in each session.
- **869** Gate n91 called a runtime function with three of its four arguments and passed by luck. Repaired; it also expects the new answer, 3: a member was noted.
- **870** Open. A session's change of a module's inference settings ends no kept code (section 4). Plain Julia's package images too.
- **871** Between two rounds of a check, a caller that is only inlined kept what it had inferred with fewer members. On the stage a member was then missed (`passed9m` in the library's `verify.jl`), and the program was refused with 5 calls, not 1; on the base with 3. **I could not make a wrong yes of it, in three tries, but the rule allowed one.** Repaired for checks; n284. **Open for a build under `--trim`:** `closed_invalidate_callers!` still seeks callers only in the code reached. Not probed.
- **872** Open. A process whose tasks raise in a loop as it ends sometimes loses its output and exits with 0. Gate n155 failed by it once in the full checks. Run alone, the process loses its output in 5 of 2500 runs on the stage and in 5 of 2500 on the base (`logs/n155.log`).
- **C-259** `jl_member_note_use` answers 3 and 4 where a resolved call rests on a member's check. A caller that tests for 0 must follow.

## 11. To run

- `tools-local/onnode.sh -c 8 -- env -u JULIA_SESSION_STORE bash experiments/implementation/kept/again.sh 3`: the first check in new sessions, one after the other, from an empty store.
- `turns.sh 3`: base and stage by turns, with files and a terminal, and the first quick binary. `loads.sh 2`: precompilation, loads, sizes.
- `turnabout.jl`: eight programs by turns in one session. `limiting.jl`: which kept call hid which recursion. `many.sh`: many entries across sessions.
- `random.sh 20 16`: random edits, within a session and between two. `entries.jl`: the programs of the ports. `corpus.sh`: the must-refuse corpus with and without kept code.
- `why.jl`, `own.jl`, `cutoff.jl`, `firstprof.jl`: what a check still infers itself, and why. `reached.jl`, `undone.jl`: where two checks part. `patch.jl`: a change of the check tried without a build.
- Logs named `-k` are of the final heads. The logs that no section cites are of earlier commits of the stage; each names its commit.
