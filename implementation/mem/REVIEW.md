# Review of stage `mem` (2026-12-26)

**The rule holds for the code it reads. The stage may be merged after three named repairs: findings 1050, 1054 and 1052.**

- Reviewed: julia e846fe6e54 with TraitWorld 272ff7a ("the stage"), against fb7cd8f45d with 4e093c2 ("next"). Tools, programs and logs: [`review/`](review/). A log named below is in `review/logs/`; `-mem` is the stage, `-next` is next.
- "Dies": the build accepts the program, and its binary ends with an error where the session gives a value.
- **confirmed**: a program shows it. **read**: from the code only.

## 1. Is the rule right?

Yes: read each frame once, before the inliner, where a value's static type is lost, and follow the places.
- 960 random programs over my own routes are right on the stage (`routes2-mem.log`, `routes3-mem.log`). On next 77 of the first 480 differ (`routes2-next.log`).
- The README's list of premises lacks three:
  - (a) some code that is read names the type of every value (1051);
  - (b) nobody catches the error of a missed member, and somebody looks at a failed task (1052);
  - (c) an `__init__` that assigns a global does so always, and before any read (1053).

## 2. Findings, by weight

**1050. What a constant holds is counted only where the constant is an operand of an ordinary statement. Confirmed; a regression in part. Repair before the merge.**
- Right on next, and dies on the stage: `phi1`, `phi4`, `phi5`, `qual4`, `qual5`, `cbranch`, `cbranch2`, `cclo2`, `cscope`, `cval` (`fifth`, `seventh`, `tenth`, each `-mem` and `-next`; `cbranch2`: `fifth-*-cb2`). `pair7` prints a wrong 0 and exits with 0 (`eleventh-*`).
- `phi1` and `qual5` are ordinary fully typed code: `n > 0 ? LARGE : SMALL`, and `registry(::Type{Int})::Reg = INTS`.
- Dies on both: `phi2`, `qual1`, `qual7`, `cbranch3`, `cdispatch`, `cfinal`, `ctask`, `ctask2`, and `pkg5` (a package's table by its qualified name; `eighth-*`).
- The session's check accepts each of these that it was asked (`check5`, `check7`, `check8`, `check10`, `check11`; it did not load `cbranch2`).
- Three causes:
  - an operand of a φ-node, an upsilon, a narrowing or a scope is not visited for its constant;
  - `forgotten_operand!` leaves out a statement's result, also where it is a constant (`M.TABLE`);
  - an answer replaced by its constant has no code to read, and nothing walks the constant where it is taken, or at `Task.result`.
- A trial repair of three small edits (`review/repaired-driver.jl`) makes all 18 of these right; `pair7` and `pkg5` were not tried (`repaired.log`). 11 of the 18 ran with all three edits, 7 with the two they need. The stage's gates and oracles were not run with it.
- README §15, "a constant's objects are walked to the end", is not true for these. Gate n342: 14 of 18 fail on the stage, 4 controls pass (`n342.log`).

**1054. What an opaque closure captures reaches no place. Confirmed; a regression. Repair or refuse before the merge.**
- `opaque`, `opq2`, `oc1`, `oc2`, `oc3` build with a warning and die with "Internal error: during type inference". All are right on next (`first`, `second`, `sixth`, each `-mem` and `-next`).
- `read_forgotten!` has no branch for `:new_opaque_closure`. In `oc1` the set then has 0 members, where next counts `Pet{Int64}` (`opaque.log`).
- My trial that sends the captures to the environment's fields does not repair it: the set still has 0 members (`opaque.log`). The body seems to read the environment at another place. So the full cause is open.
- A captured value of known type is right (`opq1`, `second-mem.log`); one of unknown type is not. README's row "opaque closures … right" needs that limit.

**1052. "Never with a wrong value" does not hold. Confirmed. Repair before the merge, since it is the stage's safety net.**
- The error of a missed member is an ordinary exception.
  - A `catch` in the program turns it into a value: `caught` prints -1 (`third-mem.log`); `pair6` and `pair7` print 0 (`eleventh-mem.log`).
  - A task or timer swallows it with no `catch` in the program: `pair5` and `timer2` print 0 and exit with 0 (`eleventh-mem.log`, `second-mem.log`).
- A split at a `Callable`, and a task's function, do not give the build's message. They give a `MethodError` or an internal error (`clo3`, `clo4`, `clo8`, `loopfs`, `pair1`, `task_`, `pair4`). By reading: `split_counted_types` knows only `member_unions`, which a `Callable`'s split does not fill.
- Repair: end the process instead of raising, and give the `Callable` split the same last branch.
- Next dies or gives the same wrong values on these, except `pair7`. The claim is new, not the fault.

**1051. A value whose type is made when the program runs is never a member, and nothing says so. Confirmed; older than the stage.**
- A closure over a variable that the frame knows by a set is made at `F{typeof(x)}`. `forgotten_type!` drops a type that is not concrete, in silence.
- 17 programs die or print a wrong 0, on both sides: `loopfs`, `loopspawn`, `loopspawn2`, `fielddict` (`fourth-*`), `clo3`, `clo4`, `clo8`, `task_`, `timer2`, `atexit2` (`second-*`), `atexit_`, `timer` (`first-*`), `clofix` (`eighth-*`), `pair1`, `pair4`, `pair5`, `pair6` (`eleventh-*`).
- `loopfs`, `loopspawn`, `pair1` and `pair4` are fully typed and idiomatic: a `Callable`, or a `Threads.@spawn`, for each element of a `Vector{Animal}`. **So this should be the next work: it breaks "what the check accepts runs" for code users will write.**
- Least repair: refuse where an object made at a type that is not concrete reaches a set or `Task.code`. Better: name its types from the members at the captured field's place. Count first how many demonstrators the refusal would hit; I did not.
- Gate n343: 14 of 19 fail, 5 controls pass (`n343.log`). It takes a refusal as right.

**1053. A global that any `__init__` assigns loses the value it has in the image. Confirmed; older.** Also where the assignment is conditional, or follows a read: `initmod`, `initread` (`first-*`), `inittyped` (`fourth-*`), `caught` (`third-*`). Repair: always count the image's value too; it costs precision alone.

**1055. The check and the build disagree. Confirmed; the deaths are older.**
- The check refuses, the build accepts, and the binary dies: `fielddict`, `loopspawn2` (`check1`), `early4`, `early5` (`check10`).
- The check refuses, and the binary is right: `vecmember`, `vecmember2`, `vecmember3` ("can only raise", at a branch for a member that never comes).
- The other way, both accept what dies: 1050, and most of 1051.
- Keeping code between checks adds no fault. Over 827 questions after random edits, the kept check and one from nothing give the same 9 wrong acceptances, all of 1050's kind (`kept-mem.log`, `kept-fresh-mem.log`). Next gives 20 (`kept-next.log`).

**1057. An answer without a reading is skipped in silence. Confirmed that it happens; no wrong binary found.** README §9 says that every answer reached had its notes. `closed_reached_forgotten` met 154 to 162 without in each of three small programs (`nonotes.log`). They are constant answers and answers taken inside recursive functions. Nine recursive programs are right, and one is refused on both (`seventh-*`). Make it an assertion with the known exceptions.

**1056. Too coarse, in places. Confirmed; older.** `a isa Pet ? loud(a) : …` at a family is refused (`narrow`, `eighth-*`), and so is a closure of unknown type given to a `Callable` field (`fieldrhs`, `fieldlegs`, `fourth-*`; `clo1`, `clo2`, `second-*`). Machines of 10 and 20 states and a chain of 19 units build and are right.

**1058. `unsafe_wrap(Array, Ptr{Any}(address of a field), 1)`, read back, dies. Confirmed; older; exotic** (`wrapptr`, `first-*`).

## 3. Attacked, and held

- Loads through pointers, `jl_get_nth_field`, splats, varargs, wide instances, `invoke`, recursion.
- `try` and upsilons, exception stacks, failed tasks, finalizers, `yieldto`, `Threads.Condition`, atomics, `OncePerProcess`, a `qsort` callback, names computed at run time.
- Package images: `pkg1` to `pkg4` and `pkg6` are right; next dies on `pkg1`.
- The stage repairs `foldable`, `initmaybe`, `modify`, `names`, `typearg`, `rec8`, `qual3`, `qual10`, `pkg1`, `fieldexit` and `fieldtimer`, which die or are wrong on next.

## 4. Simplifications (proposed, not built or measured)

1. **One visit of every operand of every statement, and of every constant answer,** in place of the rules by kind of statement. It closes 1050, and would have shown 1054's missing statement. Loses: a little precision, as more constants are walked. Binaries grew by 512 to 8,520 bytes in the three I compared (`repaired.log`).
2. **Take a call's answers from its edges** (`add_edges!`) in place of the list by kind of `CallInfo` (`taken_answers!`). Loses: the results of frames inferred at constants.
3. **Drop the sites of frames inferred at constants** (`TakenAnswer.own`). Loses: precision for functions called at constants.

## 5. Not done

- The stage's gates and oracles with the trial repairs; the demonstrators.
- 1054's full cause. A package with kept code over 1050.
- Random programs with a call at `Union{Int, Animal}`: 6 of 16 files of seed 1 were refused for it, and later seeds leave it out. Of the 300 programs of seed 1 that were built, 7 differ, all by 1051 (`routes1-mem.log`); later seeds leave that route out too. So the 960 do not hold the shapes of 1050 and 1051 that fail.
- `saturate` (a `ccall` of `jl_call1`) crashes on both; my program is doubtful, and I did not pursue it.

## 6. Lines for the findings list

- 1050: a constant's members are missed at a φ-node, a constant result and a constant answer (stage mem; regression in part; n342).
- 1051: a closure or object made at a run-time type is no member, and nothing says so (older; n343).
- 1052: the missed-member error can be caught or swallowed; a `Callable`'s split and a task lack its message.
- 1053: a global that an `__init__` assigns loses its image value (older).
- 1054: an opaque closure's captures reach no place (stage mem; regression).
- 1055: the check refuses what the build accepts at a callable struct's conversion, and at a branch for a member that never comes.
- 1056: a set narrowed by `isa` to a family is refused (older).
- 1057: an answer without a reading is skipped in silence.
- 1058: `unsafe_wrap` over a field's address is not followed (older).
