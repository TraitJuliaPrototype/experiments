# memr (E-1006): the repairs after the review of `mem`

What the check and the build accept must run. A place the reading does not know is refused or saturates; it is never left out in silence.
The review: [`../mem/REVIEW.md`](../mem/REVIEW.md) (findings 1050 to 1058). The rule: [`../mem/README.md`](../mem/README.md) §15.
"Dies" and "right" as in the review: the binary against its session, without an argument and with one.

## Part A: before the merge

| Condition | Met | Number | Log |
|---|---|---|---|
| 1. The review's 20 programs of 1050 are right, with `pair7`, `pkg5` | yes | 22 of 22. Of all 196 programs none changed for the worse | `logs/first-memr.log`, `second-memr.log`, `third-memr.log` |
| 1. An unknown kind of statement stops the build by name | yes | gate n344 passes | `../oracle-runs/memrA/gates` |
| 2. Opaque closures: right, or refused by name | yes | 7 right, 2 refused | `logs/second-memr.log`, `third-memr.log` |
| 3. A missed member ends the process, with message and non-zero exit | yes | 4 of 4 (exit 1); on `cyclemem` one exits with 0 | `logs/missed-memr.log`, `missedany-cyclemem.log` |
| 4. Unread code is an assertion | yes | no program, demonstrator or gate stops at it | the same, `../oracle-runs/memrA` |
| Generated programs: no difference | yes | 1,920 programs in 4 runs of `differs`, 32 files of `routes`: 0 | `logs/differs-*-memr.log`, `routes2-memr.log`, `routes3-memr.log` |
| The nine oracles as on `sites` | yes, but for what is said below | gates 322 pass, n75, n130 fail (known), n343 fails (part B) | `../oracle-runs/memrA` |
| Binaries at most 1 % larger than `sites`' | yes | -0.02 %, -0.01 %, -0.04 %, +0.07 % (table, report, plot, ode); `comp` +0.15 % | `logs/demo-A.txt` |
| Builds at most 5 % slower than `sites`' | yes | 18, 22, 20, 24 s on both | `logs/demo-A.txt` |

The oracles were run at Julia `66b587267b`, TraitWorld `60ffa2a`. Against [`../oracle-runs/sites`](../oracle-runs/sites):
- **The same:** lib (28 of 29), base, suites, mbuilds, scan (the 2 known rows), corpus (366 of 484), sagc (0 findings).
- **gates:** n343 is part B's gate and is expected to fail here.
- **record:** 637 rows, 13 more than on `sites`, all of one site in the ODE package (`getproperty` at `Dynamic{ODEProblemTrait…}`). The rows of `cycle`, `edge`, `fast`, `join`, `mem`, `price` have
  them too. So the site comes and goes between runs of one design. Not looked into further.
- **Julia's own `test/trimming/trimming.jl`** passes, but for the bound on the size of its first program (1,900,000 bytes). `sites` fails it too: 3,502,912 bytes, here 3,499,488 (`logs/trimming-memr.log`).

### 1. One visit of every operand and every constant answer (1050)

- `read_forgotten!` visits each operand of each statement (`userefs`), whatever its kind: of a φ-node, an upsilon, a narrowing, a scope, a return.
- A constant that takes a call's place (an evaluated call, a constant result, a code instance that holds only a constant) is walked where it is taken. A function without arguments
  gives its constant to `Task.result` too.
- **The kinds of expression are a closed list.** Those read one by one, and `CLOSED_KEEPS_HEADS`, which put no value anywhere. Another one stops the build and says its name (gate n344).
- The 20 programs of 1050 are right, with `pair7` and `pkg5`.

### 2. What an opaque closure captures (1054): the full cause

Four things were missing, not one.
- **The captures were not read.** They are a tuple that no statement names. The reading now makes it at the closure's field.
- **The body read them at another place.** Its first argument is the captured tuple, whatever call runs it. No call names that place, so the body's place is named by the closure's source
  method, and the captures go there. This is why the review's trial did not help.
- **The body's code was not compiled.** The code generator names it where the closure is made (`get_oc_function`), and no invoke did. So the binary asked for inference and died with
  "Internal error". The queue now takes it (`opaque_closure_instance`).
- **The verifier only warned.** Now it is an error where the code generator cannot name the code: a captured value of a type not known there, or a result type that is not the inferred one.

`opaque`, `opq1`, `opq2`, `oc1` to `oc4` are right. `opq3` and `opaque4` are refused by name.

### 3. A missed member ends the process (1052)

- `jl_missed_member` (`src/builtins.c`) prints the message, flushes what was printed before, and ends the process with the exit code 1. No handler, task or exit hook runs after it.
- **A split at a `Callable` has the same last branch.** `split_counted_types` did not find its members, since they are kept by the function's type.
- **A task's function too.** The build stores the types it counted at `Task.code` in the image; a task that starts with another one ends the process.
- **Who relied on catching it:** gate n309 only, whose checks inside its own process are now made in a process of their own (n344). No test of Julia, of the library or of a tool catches it (searched for
  `_split_rest` and the message in the four trees).
- A member can be missed today by code evaluated at run time (`eval`), and by 1051 until part B. The four programs of `missed.txt` are of the first kind.
  On `cyclemem`, `caughtset` printed -1 and exited with 0 (`logs/missedany-cyclemem.log`). Here each ends with the message and exit code 1 (`logs/missed-memr.log`).

### 4. Code that was not read is an assertion (1057)

Code is read when it is optimized. So code that was not read and may run is a fault of the compiler, and the build stops with the instance's name (`closed_not_read`). It holds for the
roots too, which are all the code of the binary. The review's 154 to 162 answers without a reading in each small program are of three kinds:
- **constants.** They have no code. They are walked now (§1).
- **what inference kept for one call and did not optimize:** a frame at constants, or one cut short in a recursion. It holds no code that could run; its instance's code runs, and that is asserted. Met in the ODE demonstrator
  (`promote_type` at `TwicePrecision`) and in every program that evaluates code (`isequal` at a pair of methods).
- **an instance without any code,** which inference did not ask, since the call's result was `Any` before it. The call is left to dispatch, which a build refuses, or the optimizer names the instance: then it is a root.

Neither exception hides a fault: in both, the code that runs is asserted at its own place.

## Part B: objects made at a type known only at run time, and the check against the build

| Condition | Met | Number | Log |
|---|---|---|---|
| 5. The 17 programs of 1051 are right or refused by name | yes | 11 right, 6 refused | `logs/first-memrb.log`, `second-memrb.log`, `third-memrb.log` |
| 5. Gate n343 | yes | 19 of 19; its line in `known.txt` is gone | `logs/gate-n343-memrb.log` |
| 6. The image's value of a global counts always (1053) | yes | `initmod`, `inittyped`, `caught` right | `logs/third-memrb.log`, `second-memrb.log` |
| 7. Each disagreement of check and build has its rule (1055) | yes, one stays open | 203 checks; 8 programs differ: in 7 the call that the check refuses can only raise, and the session raises there; `atexit_` is open (1086) | `logs/all-check-memrb.log` |
| 9. Both simplifications measured | yes | one built, one refuted | §9 |
| 9. Fewer lines in `forgotten.jl` than at the start | **no** | 1496 at the start, 1723 now | |
| Generated programs: no difference | yes | 960 programs of `differs`, 32 files of `routes`: 0 | `logs/differs-*-memrb.log`, `routes2-memrb.log`, `routes3-memrb.log` |
| The nine oracles, engine off, as on `turn` | yes | gates 330 pass, n75, n130 fail (known); lib 29 of 29; corpus 368 of 484, the rest expected | `../oracle-runs/memrB` |
| Binaries at most 1 % larger | yes | against `turn`: table +0.03 %, report +0.02 %, plot +0.03 %, ode +0.20 %, `comp` -0.01 %. 0 errors, all output equal | `logs/demo-B.txt` |
| Builds at most 5 % slower | yes | 18, 23, 21, 25.5 s against 18, 22.5, 20, 25.5 s (means of 2, in whole seconds, on a shared node); the four together +1.7 % | `logs/demo-B.txt` |

The numbers are of Julia `cad32da396` and TraitWorld `26920e2`: part B with stage `turn` merged. The reference is `turn` (`a15ed941b3`), which holds `sites` and part A. Against [`../oracle-runs/turn-off`](../oracle-runs/turn-off):
- **The same:** lib, base, suites, mbuilds, scan (2 known rows), sagc (0 findings), and corpus row by row.
- **gates:** n343 passes now, and n345 is new.
- **record:** 638 rows, 14 more, all of known kinds. 13 are the rows of the ODE package that come and go (1088). One is a call of `show` in `with_output_color`, which ten earlier runs have too.
- **With the engine on** (not asked for by the brief), against [`../oracle-runs/turn-on`](../oracle-runs/turn-on): lib, base and corpus are the same, row by row. In gates, n86 did not end within 1800 s (`../oracle-runs/memrB-on`). It is not a fault of part B: finding 1090. Of the nine oracles only these four ran with the engine on.

**With stage `late` merged** (Julia `b0e918e1c4`, TraitWorld `26920e2`), only a check that the two work together ran:
- gates: 332 pass, n75 and n130 fail (known); mbuilds: 0 errors, all output equal (`../oracle-runs/memrB-late`).
- 240 new random programs of `differs`: 0 differ (`logs/late-differs-*.log`). 16 files of `routes`: 0 differ (`logs/late-routes2.log`). The made programs answer as before (`logs/late-made.log`).
- The other oracles, the demonstrators' sizes and times, and the engine-on run were not repeated on this head.

### 5. Objects made at a type known only at run time (1051)

`push!(fs, u -> u + loud(a))`, `Threads.@spawn loud(a)`: a closure over a value of a set. Its type is `F{typeof(a)}`, and no statement names `F{Dog}` or `F{Cat}`.

**First the count,** by a driver that only reports (`made-driver.jl`, over the rule as built, not before it). The four demonstrators and `comp` make objects at such a type in many places, and none of these objects
reaches a place that asks for its type (`logs/made-types/`, Julia `39f6f90297`):

| Program | Places | Types listed | Most types at one | Not listed: named `F{...}` | Not listed: computed otherwise | Reach a place that asks |
|---|---|---|---|---|---|---|
| table | 83 | 66 | 8 | 3 | 14 | 0 |
| report | 93 | 74 | 8 | 5 | 14 | 0 |
| plot | 88 | 69 | 8 | 5 | 14 | 0 |
| ode | 548 | 362 | 144 | 83 | 103 | 0 |
| `comp` | 104 | 87 | 8 | 3 | 14 | 0 |

A log has a line of a place for each round that read it; the table counts distinct lines. The column of zeros is no fault of the driver: it says `asks` of the closure in `loopfs` (2 types) and in `clo8` (not listed), `logs/asks-memrb.log`.

So the rule names types only where a place asks: a set's, a raised value's, a task's function's. In these programs it costs nothing.

**The rule.**
- **The reading notes how the code computes the type** (`MadeType`): `family{params...}`. A parameter is a constant, another such type, or the type of each value at a place. A method's static parameter
  is read from the argument it stands for.
- **The count makes the types from the values at those places** (`closed_made_types!`). A value counts only where its type is one that the code can have there. A member that joins later adds its own.
- **Where the types cannot be listed, the object is one of a type that nothing names.** That is so for a type computed otherwise, more than 1024 types, or types nested more than 16 deep. The sets that it may join are
  then not listed. A call at them is refused with the object's type and who makes it, by the build and by the check. A task whose function may be one is refused too.
- **Such an object counts only once the members have settled** (`closed_note_unlisted!`): after a round that adds no member, and only if that round's code makes it. A build goes in rounds. In the first, a set has no member
  yet, so a call at it is compiled for the set itself. That code may make objects whose types nothing lists, and the next round no longer has it. Without this rule the corpus row CF20 was refused, a plain program of
  trait code: `take(compiled_for(c), idx)`, which makes a `Vector{eltype(c)}` (`settled` in `made.txt`: `logs/settled-a41a30988e.log` before, `logs/made-memrb.log` after). "No member" becomes a fact at the same time, by the same order.
- **Which sets it may join** is asked of each entry of the set. An entry of one type is listed without use, so an object of an unlisted type does not spoil it.

Of the 17 programs, 11 are right: `loopfs`, `loopspawn`, `loopspawn2`, `fielddict`, `pair1`, `pair4`, `pair5`, `pair6`, `clofix`, `clo4`, `atexit2`. Six are refused by name: `clo3`, `clo8`, `task_`, `timer`, `timer2`,
`atexit_`. Each of the six captures a value whose type nothing in the code says.

### 6. The image's value of a global counts always (1053)

It counted only where no `__init__` assigned the global. Now it counts there too. `initmod`, `inittyped` and `caught` are right.
`initread` still differs from its session, and rightly so. Its `__init__` reads a global and then assigns it. The build runs `__init__` once, and so does the binary. The binary reads what the first run left.

A check does not take the value that its session holds in a global that a start assigns: the session's own start has assigned it. `stdout` is one: at a terminal, a file or a pipe the check would say different things (`test/quick.jl` of the library).

### 7. Where the check and the build disagree (1055)

The review's programs, each asked of the check and of the build (`logs/all-check-memrb.log` against `logs/first-memrb.log`, `second-memrb.log`, `third-memrb.log`):

| Program | Check | Build | The rule | What was done |
|---|---|---|---|---|
| `loopspawn2`, `fielddict` | refused | right | inference: `(i, a) = t` gave `a` the types of all parts of the tuple | repaired (1085, below) |
| `vecmember`, `vecmember2`, `vecmember3` | refused | right | a call of the program's own code that can only raise is refused. The code can make a `Vector{Any}`, and `sizeof(Any)` raises | none: the check is right. `vecmixed`, `vecmixed2`: with members of two kinds the session raises just that error |
| `early4`, `early5` | refused | accepted, and raises | the same rule; the session raises the same `MethodError` | none: no disagreement about what runs |
| `atexit_` | accepted | refused | a binary runs the exit hooks after `main`. The check starts from `main` alone | open (1086) |
| `pkg1` to `pkg4`, `pkg6` | refused | right | none: `check.sh` did not give the check the package | the script is corrected |

**1085, found on the way, and older.** `for (i, a) in enumerate(v)` with `v::Vector{Animal}` was refused by the check and by the build, also without a closure (`eachpair_`, `zipped`).
- `a` was `Union{Int64, Animal}`. With an abstract type in place of the trait it is that type.
- Inference answers `indexed_iterate(t, 2)` by interpreting the callee's code at the constant 2. There it asks whether a member may be a type. The answer "no" needs a record, and this
  interpretation had none. So it took the widest answer, and the result was dropped.
- The rule stood in the code for two of the questions: such code belongs to the frame that asked for it, which keeps the edges. It holds for all of them now (`recording_frame`, `Compiler/src/typeutils.jl`). This changes sessions
  too: the same loop keeps the type there.

**The check's words (1087).** It said of every set it could not list that the set "grows without end". It now gives the cause that the build gives.

### 8. 1056 and 1058

Neither falls out of part 5. `narrow`, `fieldrhs`, `fieldlegs`, `clo1`, `clo2` are refused as before, and `wrapptr` ends with the message.

One program of the review still crashes, before and after this stage: `saturate`. It calls `identity` through the C function `jl_call1`. The binary has no such code, `jl_call1` gives a null pointer, and the program stores it.
The review calls the program doubtful. Not pursued.

### 9. The two simplifications

| | Loses | Decision |
|---|---|---|
| **Places of a frame at constants** (`TakenAnswer.own`) | table +0.02 %, report +0.20 %, plot +0.13 %, ode 0 %, `comp` +0.22 % in size. No error, all output equal (`logs/demo-simp-own-B1.txt` against `demo-B1.txt`) | **built.** One place for each argument and result, 22 lines fewer |
| **Answers from the edges** (`add_edges!`) | the same sizes (`logs/demo-simp-edges-B1.txt`), and correctness: `constcall2` misses a member and ends with the message (`logs/edges-memrb.log`). The function is known at the constant alone, and is inlined, so no edge and no code names it | not built |

**The aim of fewer lines is not met.** `forgotten.jl` had 1496 lines at the start of the stage, 1552 after part A, and 1723 now. The rule of 1051 is about 190 of them.

## Findings

| ID | What | State |
|---|---|---|
| 1085 | A question about a set, asked while inference interprets a callee at constants, had no record and took the widest answer. `(i, a) = t` lost the type of `a`; loops over `enumerate` and `zip` of a vector of a set were refused. Plain Julia has no sets, so not this | repaired |
| 1086 | The check of a program starts from `main`. A binary also runs the exit hooks. So the check accepts a hook that the build refuses (`atexit_`). Proposal: take what `atexit` is given as a task's function is taken. The session's own hooks must not count | open |
| 1087 | The check said "grows without end" of every set it could not list | repaired |
| 1088 | The oracle `record` has 13 more rows on some runs, all of `getproperty` at `Dynamic{ODEProblemTrait…}` in the ODE package | open, cause unknown |
| 1089 | Julia's `test/trimming/trimming.jl` asks for a first program under 1,900,000 bytes; `sites` makes 3,502,912, part A 3,499,488 | open, older |
| 1090 | With the bounds engine on, inference may not end: gate n86, at `Array{T}(::AbstractArray)`. Whether it ends depends on which answers a build of Julia happened to store. See below | open; the engine's, not from this stage |

### 1090: the engine's walk has no bound

At a call at an abstract bound the engine makes a new stand-in type each time (`Opaque{N}`). A recursion through such calls never meets an instance in progress, so inference's own limit on recursion does not apply. It ends only where a stored answer
cuts it. Which answers an image stores differs from build to build. Gate n86 with the engine on, six runs per build, each with another order of the matches of which neither is more specific (`n86seeds.sh`, limit 240 s):

| Build | Ends | Log |
|---|---|---|
| `turn` (`a15ed941b3`) | 6 of 6 | `logs/n86/turn-*.log` |
| part B (`cad32da396`), first build | the gate itself did not end | `logs/n86/memr-first-build.log`, `../oracle-runs/memrB-on` |
| part B (`cad32da396`), **second build of the same commit** | 6 of 6 | `logs/n86/memr-second-build-*.log` |
| part B without `39f6f90297`, the only commit of the stage that changes inference outside a trimmed build | 3 of 6 | `logs/n86/no-recording_frame-*.log` |
| part B with `late` (`b0e918e1c4`) | 6 of 6 | `logs/n86/memr-late-*.log` |

- **What it shows:** one commit ends in one build and not in another, and a build whose inference is `turn`'s source fails too. So the cause is not a rule of this stage.
- **What it does not show:** no build of `turn` itself was seen to fail. Two were tried.
- The first build of part B ended in 1 of 6 such runs, and a second build of `turn` in 6 of 6. Later runs wrote over those logs, so these two numbers have none.
- **Consequence:** any build of `next` may meet it. A passing gate with the engine on is no proof.
- **Proposal:** the engine reuses one stand-in for each bound and depth, so that the recursion meets itself and inference's limit applies. Alternative: a limit of depth in the engine, past which the call is refused with its name. Neither is built.

## Rule choices (all mine)

- **The exit code is 1, by `_exit`, not a signal.** Alternative: `abort()`, as Rust. Julia's own `Process.exitcode` is 0 for a process that a signal ended, so a script that looks at it alone would take the failure for
  a success. No exit hook runs: a hook is the program's code, and may write a wrong result.
- **An opaque closure that codegen cannot name is an error, no longer a warning.** Such a program never ran.
- **The task's check is a list of types compared one by one when a task starts.** A demonstrator has a few. It is only in trimmed binaries.
- **The body of an opaque closure has one place for its captures per source method,** not per frame that makes it. Two frames that make one closure share it. Plain and sound; it costs precision only there.
- **An object of an unlisted type counts after the members have settled.** Alternative: follow every type that a call is given as an argument, and that a call returns, to its values. It was begun (60 lines) and dropped: it treats
  code that the program does not have.
- **A check takes no value of its session for a global that a start assigns.** Alternative: check such a global at its declared type. That refuses every program that prints.
- **Types are named only where a place asks for them.** Alternative: at every place where an object is made. That would name types for over 100 places in each demonstrator, for nothing.
- **Nesting ends at 16.** A type made of its own kind of object grows without end (`newfam2`: a `Box2` in a place that `Box2` reads). Any bound is arbitrary; past it the build refuses, with the type.
- **An object of an unlisted type spoils only the sets with an entry it can match.** Alternative: every set. That refused programs whose sets list each type.
- **A task whose function cannot be listed is refused where the task is made** (`jl_new_task`), since no call names that function.
- **The check keeps refusing a call that can only raise at a counted member** (`vecmember`). Alternative: leave it to the run, as the build does. Then the check would accept a program in which a member lacks a method.
- **Questions of a semi-concrete result go to the frame that asked for it.** Alternative: propagate constants anew where that result is dropped. It costs time, and leaves the rule in two halves.

## How to run

    bash wt/memr-exp/implementation/memr/quickA.sh first second third made missed routes2 routes3 d,1000,0 n345    # the programs, random programs, a gate: a job each
    tools-local/onnode.sh -c 4 -m 40G -t 2:00:00 -- bash wt/memr-exp/implementation/memr/demo.sh A 2             # the demonstrators and comp against `sites`
    tools-local/onnode.sh -c 12 -m 90G -t 0:40:00 -- bash wt/memr-exp/implementation/memr/n86seeds.sh memrb <name>   # gate n86 with the engine on, six orders of the matches
    bash wt/memr-exp/implementation/memr/oracles.sh <label>                                                     # the nine oracles

- `run.sh`, `check.sh`: the review's programs as binaries, and asked of the session's check. `routes.sh`: the review's random programs.
- `made.txt`, `simpler.txt`, `missed.txt`: this stage's programs. `made-driver.jl` counts the objects made at a type not known where they are made; `simpler-driver.jl` builds with one of the two simplifications.
- `patch-driver.jl` tries an edit of `forgotten.jl` without a build. `notread-driver.jl` says who took an answer that was not read.
