# btime (E-1030): where a build's time goes, and a load's

**The question:** where do `make_executable`'s 47.4 s go, and the 1.22 s of `using` at the prompt (`ux2`)? Which parts are ours, and what follows from a rule?
**What would change the design:** a large part that a rule of the design makes necessary.

**The answer, in short**
- Half of a build was its process compiling the library's own hooks, again and again. No rule needs that. Two rules applied remove it: the object takes 31.1 s instead of 48.7 s, by turns on one node, with equal programs.
- What is left is the output's inference: 18.4 of 28.3 s. Four of its five rounds infer everything again that reads a set's members. The check of `main` infers only what grew (proposal 1).
- `using` at the prompt is 0.09 s shorter, the input after it 0.06 s. What is left is Julia reading images, by their size (proposal 3).

**Setting**
- Base: Julia `next` ad32c3a416 (`wt/wrap-julia`), the library eee5c84, TraitCSV 6e96d88, TraitTables 1167d9a, TraitMakie 54c8492, the ODE port aecc5dc.
- This stage: Julia `btime` 4be04f48fe, the library `btime` 703a44e. Repair 6 came after the measurements: the library 1104f54.
- The program: the plan's session (`ux1`, `ux2`). `main(args)` reads a CSV, fits, simulates and draws two plots.
- Machine: 8 cores of a shared compute node. Each log names the node and its load (mostly about 100 of 128). Times of two nodes are not compared.

## 1. The build, before

`logs/one.log`: 50.4 s and 58.8 s at the prompt. The check of `main` (5.4 s) is not in it: it was made before and is kept.

The object's process, sampled at 499 Hz with C frames (`logs/phases-build.txt`, 49.2 s; the same after the repairs, `logs/phases-after.txt`, 28.3 s):

| Phase | Before, s | Share | After, s | Share | Whose code |
|---|---|---|---|---|---|
| The process starts: packages, the program, the build script | 24.65 | 50 % | 4.50 | 16 % | ours: 16.8 s compiled the library's hooks and the script |
| The output's inference in 5 rounds, with the verifier | 19.03 | 39 % | 18.43 | 65 % | Julia's compiler; the rounds are ours (compiler §7.6) |
| LLVM: optimize, write the machine code | 4.35 | 9 % | 4.25 | 15 % | Julia's |
| Code generation to LLVM IR | 0.77 | 2 % | 0.77 | 3 % | Julia's |
| The image's data | 0.41 | 1 % | 0.36 | 1 % | Julia's |

Outside this process: the definitions to replay 0.43 s (97 % compilation), `julia-config` 0.58 s, the link 0.10 s (`logs/one.log`, `logs/parts.log`).

The second way, by the instances that the process compiled for itself (`--trace-compile-timing`): 249 in 21.9 s (`logs/parts.log`), now 155 in 3.8 s (`logs/after.log`).

### The causes

1. **The process could not use the machine code of its images** (ours). Evidence:
   - A trimmed build's output has no facts policy (compiler §2.6). `jl_method_policy` applied that to the whole process.
   - The images hold the code of fully typed modules compiled by facts. So each call of the library's hooks found no code of its policy, and compiled it.
   - `logs/policy.log`: `using TraitWorld`, a struct and a method compile 10 instances in 76 ms. With `--experimental --trim=safe` and no output it is 22 in 4,966 ms, of them `_definition_hook` 2,257 and `_check_at_load!` 1,396.
2. **The build script's replacements in Base were judged by the library's hooks** (ours). Evidence:
   - The script replaces about 40 methods of Base. Each is a definition, so the library's definition hook ran. Each also ended the hook's own code, which was compiled again for the next.
   - `logs/parts.log`: `_definition_hook` 33 times, 13,264 ms; `_check_ended` 9 times, 1,758 ms.
3. **The output is inferred in five rounds** (ours, on Julia's inference). Evidence:
   - `logs/rounds-after.txt`: 7.62, 3.21, 2.42, 2.60, 2.58 s. The last four are 10.8 s.
   - The reading: `closed_build_reinfer!` ends every instance that met a split. `closed_outgrown`, the check's rule, ends only those that read a set with other members now.
   - In a build "no set grew" is asked of all sets together (`closed_candidates_grew`).
   - The check of the same program takes 5.4 s in all (`logs/one.log`), but it infers no `__init__` and no code of the build script.
   - The compiler's check alone, from nothing and without what the library gives it: 4 rounds in 9.3, 9.6 and 3.4 s (`logs/check-rounds.log`, one process; it reports 49 errors so, and why the third is faster is not known). So the gain of its rule is not read from this.
4. Smaller: `_start`'s `precompile(main)` in a trimmed build, 1.69 s, whose result nothing reads (`logs/under-compile_hint.txt`); the verifier for a file was in no image, 0.8 s (`logs/parts.log`).

**What is serial but independent.** LLVM already runs in 4 threads. Inference is serial. The process starts only after the check has passed; its first 4.5 s do not depend on the check (proposal 2).

**Why it is slower than at `sch` (35.1 s) and `ux1` (39.7 s).** Read from the history, not measured: no build of those heads stands.
- Causes 1 and 2 are older than both (the policy's line is of 2026-11-07).
- Their cost is the size of the hooks' code. Since `ux1` the library's source grew from 23,503 to 28,717 lines, and a definition asks the bounds engine.

## 2. `using`, before

In a script 1.01 to 1.05 s (`logs/p-base.log`; 0.90 to 0.96 s on another node, `logs/using.log`). At the prompt 1.05 to 1.06 s with 28 instances compiled (`logs/p-base.log`).
Sampled at 2999 Hz in a script (`logs/phases-using.txt`; 1.20 s of CPU, start and exit too):

| Phase | Seconds | Share | Whose code |
|---|---|---|---|
| Images: types made unique, data copied | 0.265 | 22 % | Julia's, by the size of the images |
| Images: edges checked | 0.204 | 17 % | Julia's |
| Start, exit, the script | 0.122 | 10 % | Julia's |
| Images: methods activated | 0.119 | 10 % | Julia's |
| Images: memberships replayed | 0.116 | 10 % | ours |
| Compile | 0.110 | 9 % | ours: the load's checks |
| Garbage collection | 0.096 | 8 % | Julia's |
| Cache files checked | 0.057 | 5 % | Julia's |
| The library's checks at a load | 0.052 | 4 % | ours |
| Ambiguities at a load | 0.028 | 2 % | ours |
| Files opened, `__init__`, the rest | 0.031 | 3 % | both |

By package (`@time_imports`, `logs/using.log`): TraitWorld 178 ms (its image is 53 MB), ODECore 100, TraitMakie 87, TraitArrayTools 62.

### The causes

1. **Images are read by their size.** `jl_read_reloclist` alone is 0.165 s. TraitWorld's image holds the bounds engine, the builds and the reports, which a load does not use.
2. **Edges and memberships are checked anew at each load,** 0.32 s together.
3. **The load's checks and the prompt's inputs were not in the image.** The prompt's code read REPL's values by `getproperty`: types that the library does not know when its image is written.

## 3. The repairs

Each follows from a rule. None is at a case. Measured by turns on one node, three rounds (`turns.sh`, `logs/turns-one.log`); the object of the same program, kept from a session:

| Setting | Object, s | Mean | Instances the process compiled |
|---|---|---|---|
| the base | 51.8, 47.3, 47.2 | 48.7 | 248 in 20.7 s |
| 2 alone: the script without the hooks | 36.4, 31.6, 38.6 | 35.5 | 164 in 7.3 s |
| 1, 3 and 4 alone: this Julia, the base's script | 31.4, 30.0, 37.8 | 33.1 | 217 in 5.3 s |
| all | 33.5, 31.3, 28.4 | 31.1 | 155 in 3.8 s |

- The program's output on four files is equal in all four settings, exit codes and pictures too (`logs/turns-one.log`).
- The whole `make_executable` at a prompt: 32.8 and 30.0 s (`logs/one-after.log`), before 50.4 and 58.8 s (`logs/one.log`). The same node, not by turns.
- The object is 13.67 MB instead of 13.86 MB: it holds none of the process's own code by facts.
- 1, 3 and 4 were built together and are not measured apart. For 3 and 4 the profile gives 1.7 s and 0.7 s.

1. **Only the output has no facts policy** (compiler §2.6, §7.6; `src/module.c`, `src/gf.c`, `src/staticdata.c`). The process is a session, and runs the code of its images. The output's inference, known by its task's state, is plain. An image written for a trimmed build holds no code by facts.
2. **The build's own definitions are not the program's** (`test/trimming/juliac-buildscript.jl`). The library's hooks are off once the program is loaded; its own definitions were judged by then.
3. **`_start` gives no hint for `main` in a trimmed build** (`base/client.jl`).
4. **The verifier for a file is in Julia's image** (`contrib/generate_precompile.jl`), and with it four functions of Base that the library's checks at a load call.
5. **The prompt's inputs are read by builtins** (library, `src/session.jl`), so their code is in the library's image. `using` at the prompt, five sessions each, by means:

| | `using`, s | Instances | The next input, s | Instances | Log |
|---|---|---|---|---|---|
| the base | 1.055 | 28 | 0.079 | 14 | `logs/p-base.log` |
| the library alone | 0.966 | 16 | 0.021 | 5 | `logs/p-tw.log` |
| with this Julia | 0.937 | 11 | 0.025 | 5 | `logs/p-julia.log` |

   In a script: 1.03 s, 0.95 s, 0.93 s. The inputs noted are equal, an input that ended with an error among them.
   One instance of 33 ms is left that is ours to explain: the closure in `Base.isambiguous`. A session without packages takes it from Julia's image, one with them compiles it. Why is not known.
6. **A pattern's variables are bound by a loop** (library, `_image_membership`). `foldr` with a closure was compiled at a load for the type of each member, which gate n75 refuses. The gate failed before this stage and passes now (`logs/n75.log`).

## 4. Proposals, not built

Gains are read from the profiles. None is measured.

1. **The build infers again only what grew, as the check does.** One rule for both: `closed_outgrown` and `closed_end_callers!`.
   - Gain: part of the 10.8 s of rounds two to five (`logs/rounds-after.txt`). How large a part is not known: it takes a count per round of the instances whose sets grew, with their callers.
   - It changes `closed_read_members!` and `closed_note!` in `abstractinterpretation.jl`, which stage `result` has in hand, and the build's loop in `typeinfer.jl`.
   - Its danger: a caller that is missed keeps a split with too few members. The check follows callers that are inlined everywhere; the build's `closed_invalidate_callers!` reads the compile queue only. Whether the build misses such a caller today was not tested; it is safer to settle that first.
   - A step further: the check hands its sets to the build as the first round's. Then most rounds fall away. The sets have to be written as text that another process reads.
2. **The build's process starts beside the check.** Its first 4.5 s load packages and the program. Gain: up to 4.5 s where the check passes; a wasted process where it does not.
3. **The library in two images:** what a session runs, and the tools (the bounds engine, builds, reports), loaded at their first use. Gain: a part of the 0.18 s of TraitWorld's load, and of the 0.27 and 0.20 s that grow with the images. The first check or build pays for the second image.
4. **A hook runs in a world of its own, as the compiler does.** Then no definition in a session ends the hooks' code. Gain: in a session that replaces a method the hooks use. It narrows what a user may write: a hook would not see methods added later, a member's own among them. Not recommended without a case.
5. `julia-config` is a process of 0.58 s that answers the same for one Julia: its answer can be kept.

## 5. Gates and oracles

- **n435** (new): a script, a process under `--trim` and a prompt compile none of the library's functions. On the base's Julia the process under `--trim` fails it (`logs/n435-base.log`); here it passes (`logs/n435-btime.log`).
- **n436** (new): a build's process compiles no hook of the library. It fails on the base (`logs/n436-base.log`) and passes here (`logs/n436-btime.log`).
- The oracles on 4be04f48fe and 703a44e (`../oracle-runs/btime/`): the library's files 29 of 29; the four trimmed builds with 0 errors and equal output; `sagc` 14 files, no finding; the gates 351 of 356.
- The five gates that failed there:
  - n130 fails on the base too (finding 670).
  - n75 failed on the base too. With repair 6 it passes (`logs/n75.log`).
  - n144 needs the directory `w352/logs`, which git does not hold; with it the gate passes (`logs/gates-again.log`).
  - n246 and n271 were **changed by this stage**, and pass since (`logs/gates-again.log`). n246 matched the letter `o` in the word `none`: before, `_start`'s hint had always inferred the function first. n271 read a trace file that Julia makes only where an instance is compiled: now none is.
- On the final heads, 4be04f48fe and 1104f54 (`../oracle-runs/btime2/`): the library's files 29 of 29; `corpus` 479 of 484 with 5 expected failures, and `base`, both equal to the reference run `wrap2`. `scan` finds the same sites as `wrap2` (2, both of the ODE port). `record` lists fewer faults than `wrap2` (I1 below 246 against 264, settled 219 against 226; 484 lines against 509), but not a subset checked line by line: whether one is new is open.
- Not run: `suites`; the gates again after repair 6, but for n75.

## 6. How to run

Each through `tools-local/onnode.sh -c 8 -m 48G --`; `common.sh` names the trees, `JT`, `ROOT` and `DEP` choose others.
- `one.sh [label]`: the session up to the build at a prompt, twice.
- `parts.sh <directory of driver.jl> [label]`: a build's parts, each alone, traced and sampled. `program/` holds the driver of the plan's session.
- `turns.sh <label> <rounds>`: the four settings by turns.
- `using.sh`, `prompt-using.sh [label]`: a load in a script, at a prompt. `policy.sh`: what a policy has compiled.
- `wall.py`, `rounds.py`, `uphases.py`, `under.py`: phases out of `perf script`.

## Findings

Ready to paste into `writeup/record/findings.md`:

| ID | What | Where its case is |
|---|---|---|
| 1300 | **Half of a build was the library's hooks compiled again and again.** The object of the plan's session: 31.1 s instead of 48.7 s (by turns, one node). `make_executable` at the prompt: 30 to 33 s instead of 50 to 59 s. Repaired, branches `btime`. | `experiments/implementation/btime/README.md` §1, §3 |
| 1301 | "No facts policy in a trimmed build" held for the build's process too, so it could not run the code of its packages' images. Now it holds for the output alone (compiler §2.6 to be said so). Gate n435. | the same, §3, 1 |
| 1302 | The library's hooks judged the build script's own replacements in Base, and each replacement ended the hooks' code. They are off there. Gate n436. | the same, §3, 2 |
| 1303 | **The largest part left: the output's inference, 18.4 of 28.3 s, in five rounds.** Rounds two to five take 10.8 s: a build infers every split again, the check only where a set grew. Proposal: one rule for both. | the same, §4, 1 |
| 1304 | To be settled with 1303: the build ends a stale instance's callers over its compile queue alone; the check also follows callers that are inlined everywhere. Whether a build can keep a split with too few members is not tested. By reading. | the same, §4, 1 |
| 1305 | `using` at the prompt: 0.94 s instead of 1.06 s, with 11 instances compiled instead of 28; the next input 0.03 s instead of 0.08 s. The prompt's inputs are read from the library's image. Repaired. | the same, §3, 5 |
| 1306 | What is left of `using` grows with the images: 0.27 s to read them, 0.20 s to check their edges, 0.12 s to replay memberships. TraitWorld's is 53 MB, most of it tools that a load does not use. Proposal: two images. | the same, §2, §4, 3 |
| 1307 | `Base.isambiguous`'s closure is compiled at a load (33 ms), though Julia's image holds it and a session without packages uses it. Not explained. | the same, §3, 5 |
| 1308 | The build's process could start beside the check: its first 4.5 s do not depend on it. | the same, §4, 2 |
| 1309 | Gate n75 passes: a load compiled `foldr` for the type of each member of a pattern. Repaired in the library. | the same, §3, 6 |

## Rule choices (mine)

- **A build's process is a session.** The output's rules (no facts policy) hold for the output's inference and image alone.
- **The hooks judge the program's definitions, not the build's.** Once the program is loaded, no hook is asked about the build script's replacements, nor about those the library gives the build (`build_errors.jl`).
- A missing trace file means that nothing was compiled (gate n271). A function with no code yet is one of the states that n246 accepts before its generator runs.

## Next

1. Judge proposal 1 once `result` is merged: count per round what grew, and test finding 1304 first.
2. Before a merge: `suites`, the gates on the final heads, and the lines of `record` against the reference run's (§5).
