# mem: a build counts its members from inferred code (E-989)

The defect is finding 955. The design: [`writeup/plans/2026-12-25-members-counted.md`](../../../writeup/plans/2026-12-25-members-counted.md). The probes it begins from: [`../kept-review/`](../kept-review/) (branch `keep-review`), section 4 of the review.

**Builds of part 1:** julia `next` f62ad2edb9 (`wt/ends-julia`), TraitWorld `unified` 1a8859d, experiments `main` ec254424. None is changed: the trial is laid into the running compiler (`trial.jl`). Every log's first line names its builds.

# Part 1: what could show the rule wrong

## 1. What decides, written before the first run

The trial reads the evidence from each frame's typed code after inference and before the first pass that uses the count (inlining). `MEM` selects what a build or a check then counts from:

| `MEM` | The members are counted from |
|---|---|
| `base` | the optimised code, as today. The trial only counts frames, rounds and time |
| `union` | the optimised code, and the inferred code of every answer the program's code uses |
| `pre` | the inferred code of every answer the program's code uses, and nothing else: the decided rule |
| `all` | the inferred code of every frame inferred, used or not: what a note that is not carried by its answer would give |
| `live` | as `all`, and a member counts from the moment its frame is inferred, not from the end of the round |

| # | Question | The result that changes the design |
|---|---|---|
| 1 | Programs that build today and are refused under `pre` | One that is refused for a member that no run can make: the rule needs an exception, or a finer note. Three or more of all the programs: the rule is wrong |
| 2 | Binary size under `pre` against `base` | More than +3 % in any program |
| 3 | A member that `base` counts and `pre` does not | Each is a place the rule does not read. One that is not explained: the rule is not complete, and (b) may not replace today's reading |
| 4 | A member that `pre` counts and `base` does not, in a port's program | Read by hand. One that a run can make is 955 in a real port. More than 10 % more members of a set at which a call is split: the note needs to be finer than the instance |
| 5 | `all` against `pre` | Where equal, a build needs no carried note; only a kept answer does |
| 6 | Rounds and the time of the first check, `live` against `base` | At least a third fewer rounds, or 20 % less time: the architecture review takes it up. Below that, the rounds are no reason for (b) |
| 7 | The generator, 480 programs, `pre` | More than 0 programs that differ from their session |
| 8 | Shapes outside the generator: a branch dead by the count, a constant's frame, Base's code, an object in the image, a task, a finalizer, `@cfunction`, `invoke`, exceptions, the atomic stores | A binary that dies or answers wrongly under `pre`: the rule as decided does not hold there |

*Nothing above this line is changed after the first run.*

## 2. The answers in short

- **a. No program is newly refused, and none grows by more than 0.65 %.** The six programs, the 484 rows of the corpus and 960 generated programs have the verdict they had.
- **b. The rounds are fewer when a member counts as soon as inference meets it** (4 to 2 in three programs, 4 to 3 in the other three), **but the time falls by 9 % only.** The first round is most of the time.
- **c. No port's binary misses a member by the optimiser.** Seven members are missed in each of the six programs for another reason: they lie deeper in a constant than the count looks.
- **d. The decided rule holds, with three changes:** the note is read from the finished frame and not at each statement; a branch dead by the count need not count; and the list of places has to be closed. Today's list lacks at least seven, and each lets a binary die.

| Criterion of §1 | Result |
|---|---|
| 1, newly refused | 0. The rule stands |
| 2, size | at most +0.65 % (target, 9 955 672 to 10 019 672 bytes). Met |
| 3, counted by `base` and not by `pre` | 0 members in the six programs |
| 4, counted by `pre` and not by `base` | 2 members of `Exception` (33 in place of 31, +6 %), in the target only. Read by hand (§5): no run can make them |
| 5, `all` against `pre` | not equal: up to 57 members more. A build needs the note at its answer to be precise, not to be right |
| 6, rounds | a third fewer or better in 3 of 6 builds, 9 % less time in the check. The first half is met, the second is not: for the architecture review |
| 7, the generator under `pre` | 0 of 480, twice. `base`: 26 and 20 |
| 8, other shapes | `pre` repairs 13 of the 19 that die on the base. Six still die: places that no list has (§3) |

## 3. The places, and whether the optimiser can lose each

Today's list is what `closed_note_used!` reads from optimised code. "Can lose it" is said of the note. It does harm where the value then reaches a split that was laid under the old count.

| Place read today | Can the optimiser lose it? | Seen to die on the base |
|---|---|---|
| a field in `:new` | yes: an object taken apart, or never made | d1, d4, d6, `const1`, `dead1` to `dead3`, `gen1`, `invoke1`, `invoke2`, `opaque1`, `base1` (a `Ref`) |
| `setfield!`, `swapfield!` | yes, with the object | by the same way; not seen apart |
| a call's arguments, a call's result | yes: the callee inlined | not seen: the value is then read where it goes |
| φ-node, π-node, `typeassert` | yes: folded, or without a use | not seen |
| a tuple's `getfield` at an index not known | yes: no use, or the index folded | not seen |
| a constant an operand holds | yes: the operand folded away | not seen |
| a global read, for the image's value | yes: no use | not seen |
| `memoryrefset!`, `memoryrefswap!` | no: a memory is not taken apart in this version | |
| stores to globals | no | |
| `throw`, the raising foreign calls | only in a branch that is dead | |
| a split's result at its declared result | noted by inference already, but also of answers that are not used | |

**What no list has.** Each case is a program of `probes/`; the base accepts it and the binary dies with a `MethodError` (`logs/probes.txt`). The optimiser has no part in them.

| Finding | What is not counted | Case | Confirmed by |
|---|---|---|---|
| 943 | stores by `replacefield!`, `setfieldonce!`, `modifyfield!`, `memoryrefsetonce!`. From reading, untested: `memoryrefreplace!`, `memoryrefmodify!`, `modifyglobal!` | `atom3` to `atom6` | right under `pre`, which reads them |
| 944 | the image's value of a global that is no constant: it is asked for in the compiler's own world, where no global of a package or a program exists. `global zoo::Animal = Pet(3)` is enough. And from reading: a read at a concrete type is not noted at all | `image4`, `image6` | right when asked in the latest world |
| 945 | what a constant holds more than 3 objects deep, or after its 4096th element. The walk stops without a word | `image2`, `image3` | right when all is walked |
| 946 | a task's result, which the runtime stores (`src/task.c`) | `task1` | right when it is a place |
| 947 | an element of a tuple stored where the type is a tuple of wider ones: `(Pet(n), 1)` in a `Vector{Tuple{Animal,Int}}` | `tuple2` | right when it is counted |

`MEM_PLACES=1` (mode `pre+places`) reads these too. It costs nothing that can be seen: +0.6 kB in each program, the same rounds.

**The pattern: the count gives up in silence.** A limit, a store it does not know or a value from the runtime ends in "no member", and the verdict stays "fully typed". The principled rule is the reverse: **where the count cannot follow a value, the set is saturated** (its calls stay dynamic, and the check refuses), and a builtin that stores and is on no list is an error of the compiler. The mechanism exists (`closed_note_saturated!`).

## 4. a: what is refused, what grows

Rounds, frames, sizes, members for each mode and each program: `logs/summary.txt` (`summary.py`). All are accepted with 0 errors, equal output and equal pictures, in every mode.

| Program | Members, `base` / `pre` / `pre+places` | Bytes, `base` | `pre` | `pre+places` | Rounds, all three |
|---|---|---|---|---|---|
| table | 24 / 24 / 31 | 4 748 640 | −488 | +136 | 4 |
| report | 54 / 54 / 61 | 7 191 984 | −48 | +584 | 4 |
| plot | 41 / 41 / 48 | 6 728 224 | −64 | +488 | 4 |
| ode | 25 / 25 / 32 | 6 539 824 | −32 | +560 | 4 |
| target | 94 / 96 / 103 | 9 955 672 | +64 000 | +64 616 | 4 |
| comp, `closed.jl` | 16 / 16 / 23 | 6 130 160 | −64 | 0 | 4 |

- **Per set** the members are the same but for: `Exception` +2 in the target; the error hints' set +7 everywhere under `pre+places` (§5).
- **comp's own program** (`prog.jl`) is refused on the base, with 26 errors, and with 26 in every mode (`logs/comp.log` at commit d189d218). comp's README has it refused too, with 8 errors on an older Julia (its finding 662).
- **The corpus** (`logs/corpus-base.log`, `corpus-pre.log`, `corpus-pre+places.log`): 366 of 484 rows pass in all three, with the same line for each row. The rows are checks in a session; none was built as a binary.
- **The quick build** shares the count by the session's check only; by its README its binary runs over an image with everything in it, so a missed member cannot make it die. It was not run.
- **Build time** cannot be compared here: each build compiles the trial first. In a session where the trial is compiled, reading the notes takes 0.13 s and applying them 0.17 s, of a check of 6.4 s (`logs/target-pre.log`, second and third check). Built into the compiler it should cost less: applying now walks all answers again after each round.

## 5. c: the members that only the trial counts

- **`TOML.ParserError` and `UndefKeywordError` in the target** (+64 kB). Both are met in the first round only. There a call at a set without members yet has a wide type, and the wide type's methods lead to `Base.parsed_toml` and to `==(::AbstractMatrix, ::UniformScaling)`. From the second round on no call leads there. The count never shrinks, so they stay. `base` does not have them, since it reads only what was compiled. They are too many, not missing.
  (§16 has the reason in full, and the rule that ends it.)
- **The seven error hints of Base** (`UndefVarError_hint`, `fielderror_listfields_hint_handler`, …), in all six programs under `pre+places`. They are values in the image's table `Base.Experimental._hint_handlers`, five objects deep, so finding 945 hides them. On the base the set has the three handlers that TraitWorld names itself. I found no run that dies by it: the two small programs I wrote to print such an error are refused in every mode (`hint1`, `hint2`, `logs/late1-hints.log`).
- So 955's own shape, a member lost by the optimiser, is in none of the six.

## 6. b: the rounds

`live`: a member counts from the moment its frame is inferred. `+nm`: the last round, "no member is a fact", is made only where the round before it met a split without a member; today one such split in any round is enough.

| | Frames inferred, `base` | `live` | `live+nm` |
|---|---|---|---|
| table | 12 572 in 4 rounds | 8 373 in 2 | the same |
| report | 16 455 in 4 | 10 844 in 2 | the same |
| plot | 14 463 in 4 | 9 673 in 2 | the same |
| ode | 21 081 in 4 | 17 853 in 3 | the same |
| target, the build | 27 336 in 4 | 24 290 in 3 | the same |
| comp | 14 847 in 4 | 12 716 in 3 | 9 930 in 2 |
| target, the check in a session | 19 210 in 4 | 17 769 in 3 | the same |

The time of the target's check, five modes in turn on one node, three processes each (`logs/rounds.log`, `rounds.py`):

| | Round 1 | 2 | 3 | 4 | All, median of 6 |
|---|---|---|---|---|---|
| `base` | 3.91 s | 1.42 | 0.57 | 0.44 | 6.36 s (6.00 to 6.67) |
| `live` | 4.92 s | 0.48 | 0.32 | | 5.77 s (5.63 to 6.29) |
| `pre` | 3.80 s | 1.43 | 0.56 | 0.42 | 6.36 s (6.20 to 6.67) |

- **The upper limit is known by this:** a check in one round would save at most the 2.4 s after the first, 38 %. `live` saves 0.6 s of them, 9 %.
- The times leave out the trial's reading and applying. With them `live` is slower than `base` (7.7 s against 7.0 s for the whole check), since it reads unoptimised frames in the middle of inference and I did not make that fast.
- **A build gains more than the check:** its later rounds infer again every instance with a split, and all their callers, whatever set grew. In the target's build rounds 3 and 4 find no new member and are 5.8 of 14.1 s. `keep` knows which sets an answer read. Inferring again only what read a set that grew was not measured.
- **Do not take `+nm` alone.** On the base it makes a wrong binary of `late1` (`logs/late1-hints.log`): a set's count is overwritten by the last split of a round, so a member found between two splits is not seen to have grown. The fourth round hides it today (finding 948). The new count must keep the smallest number a set was split with. `live` does, and is right.

## 7. d: is the rule right?

**Yes: count from inferred code, held with the answer.** Under it 0 of 960 generated programs differ, and every case that the optimiser broke is right.

**Why it is enough.** Let S be the members at the end. Each statement that can run is in the inferred code of an answer that its caller took, and that code was inferred under S. Each value that such a statement forgets is noted, and the notes add nothing to S. So by induction over the run no value of another type reaches a split. The argument needs that every place is noted; §3 is where it breaks.

**Three changes to the rule as decided:**
1. **Read the note when a frame is finished, not at each statement.** Inference works on slots, where the origin of a value is not known, so everything typed `Any` would flow together. The finished frame in SSA form, before inlining, names the origins. A constant's frame has such code too, so the plan's objection to (a) does not hold; it is (a)'s code with (b)'s carrying. Semi-concrete interpretation needs no note of its own: the general answer's notes cover it. Of a compile-time evaluation only the result counts, as a constant.
2. **A branch that inference proves dead by the count need not count.** If its condition can become true, the count has grown, and the branch is inferred again (`dead1` to `dead3`).
3. **A union that flows into a union flows part by part.** Without it the error hints' set had 46 members in place of 3.

**(c), the assertion, works,** where it asks: is this a value of a known type, of a set that was split, and not a counted member of it? Asked only whether a method exists, it raises false alarms, since a split's `isa` is not always folded.
- On the base it names all 20 generated programs that differ, and 3 more that do not differ at the arguments run (`logs/differs-base-2000.log`; I did not look at the 3). It names each of the 12 cases that the optimiser broke.
- Under the new rule it names none, in 960 programs.
- It sees none of the ten cases of §3's second table: there the type is lost before the split. So it cannot replace the list. For those the split's last branch should say, when it runs, that the build missed a member, and not raise a `MethodError` that looks like the program's.

**What was asked about:**

| | |
|---|---|
| a branch dead by the count so far | right (`dead1` to `dead3`) |
| code inferred at constants | right (`const1` to `const3`) |
| a value forgotten in Base's code | right (`base1` to `base4`, `base6`, `base7`; `base5` is refused on both) |
| a member only in a global or a constant of the image | **wrong until 944 and 945 are repaired** (`image2` to `image4`, `image6`); `image1`, `image5` right |
| kept code of other packages' images | not met by a demonstrator. **Corrected by the review (1057):** some answers had no notes: constants, and what inference kept for one call. Stage memr reads the constants and asserts the rest (`../memr/README.md` §4). Only `keep`'s kept checks bring code from elsewhere, and they need the note stored with the answer |
| `invoke`, `invokelatest`, finalizers, `@cfunction`, opaque closures, generated functions | right; **corrected by the review (1054):** an opaque closure only where what it captures is of a known type, until stage memr (`../memr/README.md` §2) |
| tasks | a value stored in a task is right (`task2`); its **result is wrong until 946** (`task1`) |

**What would break it:** an answer that reaches the program without its notes; a place not on the list; a value made by C code. The first is `keep`'s one function. For the other two the count must saturate, as §3 says.

**Also found:** the comment in `typeinf_ext_toplevel` says that none of a build's code is inferred before its rounds. 5555 frames are, for a small program, by the closed rules and with no member counted. Their notes are needed (`all` and `live` made wrong binaries of every accepted probe without them, `logs/kept-probes.log` at commit d189d218). I found no wrong binary by it today (`early1`).

## 8. What I recommend for part 2

1. The rule as in §7, its notes on the `InferenceResult` beside `keep`'s.
2. The five missing places, 943 to 947, in the same stage: they are the same promise, and cost nothing.
3. Saturation in place of every silent limit, and a gate that lists the storing builtins and fails at one that no place reads.
4. The assertion, as an error of the build.
5. The smallest count per set and round (948).
6. `live`, and inferring again only what read a set that grew: to the architecture review, with §6.

## 9. What I did not look at

- comp's other programs (`pnb1` to `pnb9`), the quick build, the corpus' rows as binaries.
- The build time, but for the note in §4.
- Values that C code makes, other than a task's result; `WeakRef` is right in one case (`weak1`).
- b1 and b3 (finding 952) die under `pre` as on the base: they are `keep`'s repair. Under `live` they are right.
- `live` over the corpus: its list of frames grows with every check of a session, and I stopped it.

## 10. How to run

Each script says its own command in its head; `MEM` as in §1, `+nm` and `+places` as above.

| | |
|---|---|
| `demo.sh`, `target.sh`, `comp.sh`, then `summary.py` | the six programs |
| `rounds.sh`, `rounds.py` | the check's rounds, timed |
| `probes.sh`, then `verdicts.sh` | small programs, session against binary |
| `differs.sh <seed> 12 40` | the review's generator |
| `corpus.sh` | the must-refuse corpus |

The logs of `demo-all`, `demo-live*`, `target-all`, `target-live*` and `rounds.log` are from commit d189d218, the others from d03b1f74, which adds `MEM_PLACES` and the assertion's condition; for the modes both have, the rounds and members are the same. `differs-base.log` and `differs-pre.log` (seeds 1000) are from the first commits.

# Part 2: the rule built

**Builds:** the base is `keep`'s work in progress, julia 580bb7066a and TraitWorld 5df2936; the stage is branch `mem` on it. Every log's first line names its builds. `MEM=built` in the scripts: no trial, the rule is in the compiler.

## 11. What decides, written before the first run

| # | Question | Passes where |
|---|---|---|
| 1 | The generator, `differs.sh`, seeds 1000 to 1479, 2000 to 2479 | 0 programs differ |
| 2 | 480 programs with new seeds, of the generator widened by globals, tuples in containers, tasks, atomic stores, deep constants | 0 differ. The base must differ in some, else the generator is not wide enough |
| 3 | Every probe of part 1 that dies on the base, and the new ones (`atom7`, `atom8`, `glob1`, `cell1` to `cell3`, `tuple4`, `idd1`, `idd2`, `weak2`, `exc1`, `svec1`, `ptr1`, `old1`, `error1`, `error2`, `barrier1`, `made2`) | right, or refused with a line that names the place and the set. None dies |
| 4 | `made1` (a value made by C code) and `rounds17` (a set that still grows after the last round) | refused, by that line |
| 5 | The table of the storing builtins | the gate fails when a row is taken out |
| 6 | Saturations over the four programs, the target, comp and the corpus | counted and named. A program that builds on the base and is refused stops the work, and is reported |
| 7 | The four programs and the target: size | at most +3 % |
| 8 | The four programs and the target: build time | at most +10 % |
| 9 | The first check in a new session | at most 10 % slower than the base |
| 10 | 953's 15 programs, 952's b1 and b3 | as the base leaves them, or better |
| 11 | The assertion | names no program that is right (the generator, the probes, the ports) |
| 12 | The full oracles on the merged heads; `comp`'s verdicts | as the base; as `../rec/logs/comp` |

*Nothing above this line is changed after the first run of part 2.*

## 12. A proxy asked for by the architecture review, written before its run

Asked by the main session, from the architecture review (`writeup/reviews/2026-12-25-architecture.md`, proposal 5, part 1). It runs only once the rule stands and its gates
pass. It is not built into the stage.

- **What:** in a later round of a build, infer again only the instances that read a set that grew, by the notes the answers carry, with their callers. Today's build infers every noted
  instance again.
- **How:** `rounds.sh`, three runs by turns against the build as it is, on one node.
- **Refuted if** the later rounds fall by less than a third, or if `late1` or a probe of `kept-probes` gives a wrong binary.

## 13. The two later parts of the rule, attacked

**The parts.**
- *An object made at a type that is not concrete belongs to the frame that makes it.* `(x, n)` with `x` known as `Animal` alone is such an object. What is put in it is not
  a value of every `Tuple`: it is read back only where the object itself arrives. A varargs method's tail is one too.
- *A call that no answer resolves gives no value.* The build refuses every program that holds such a call, so nothing it gives is counted.

**How the first is attacked:** `escape.jl` makes 37 ways by which such an object leaves its frame, each with 7 readings of it where its type is not known.
- The ways: a global, a `Ref{Any}`, a field of type `Any`, `setfield!` through a value of another static type, a field of one of two types, a vector, a dictionary, an `IdDict`,
  a captured variable, a closure's field, a task, a channel, a finalizer, an address and back, an exception's field, the raised value itself, keywords, a conversion, splats,
  tails, `Base.setindex`, `map`, `ntuple`, `merge`, a `Pair`, an object in an object, one place that two frames reach, a φ-node, `compilerbarrier`, `invokelatest`.
- `HIDE=1`: `hide` gives its argument at the set, as inference knows it. `HIDE=2`: through a place that forgets it. Only `HIDE=1` can fail a build: with the other the type is at the set already.
- Gate n308 runs all 259 programs. `widen.jl` with `WIDE=2` puts the ways between the generator's others, up to three in a row.

**What it found, each repaired at the rule:**
- *A field of one of two types* (`either`): an object made at a union of concrete types is stored to at each of them.
- *An exception's field* (`raised`): the build infers a cached answer again when it needs its source, and keeps the new code with the old answer. The second inference knows less of
  what is raised, so the new code forgets more. Its evidence was not counted. Now the code in the output counts, whichever inference made it (`ClosedTables.made_again`; probe `raise1`).
- *A field that is read where its type is known* (`made3`, `made4`): what is put in an object made at a family is in the fields of the family's concrete types too.

**The controls:**

| Build | Ways that differ, of 37 (`HIDE=1`) | Log |
|---|---|---|
| the base with `drops` | 19 (132 programs) | `logs/escape-drops.log` |
| this stage with the first part cut out (`tools/cut/`) | 15 (15 programs: the reading by `(a, b) = t::Tuple{Any,Any}`) | `logs/escape-cut.log` |
| this stage | 0 | `logs/n308.log` |

**How the second is attacked:** `open1` to `open8` hold a call that no answer resolves, in code that only `invokelatest`, a task, an `atexit` hook, a finalizer, a C callback, a
`Threads.@threads` loop or a splat reaches, and in a branch that inference does not ask. All are refused, with `Error #1: unresolved …` and the line (gate n309).
- The verifier reads every code instance of the output, whatever reaches it. A call it lets through without an answer is one that raises always, so it gives no value.

## 14. A crash of plain Julia, found by a probe (finding 972)

`plain/pointer.jl` crashes in a plain session of v1.13.2 (`julia-vanilla`), and on `next` before this stage.
- It makes a mutable object, keeps it with `GC.@preserve`, passes `pointer_from_objref` of it to a function, and reads it back there with `unsafe_pointer_to_objref(p)::Animal`.
- The program is allowed by the documentation of both functions, so it is worth a line in the findings.
- It is not repaired here: plain Julia has it, and nothing of this stage makes it worse. The probe `ptr3` has a form that does not meet it.
- Run it with `ulimit -c 0`: it leaves a core file otherwise. The one it left in the workspace's root is removed.

## 15. The rule as built

**A build counts a member where code forgets its type, and reads that code once: when its inference has finished, before the optimiser changes it.**
- The reading (`Compiler/src/forgotten.jl`, `read_forgotten!`) notes each value that goes to a place that does not keep its type, and each flow from one such place to another. It holds
  the notes with the answer, and with them the answers that the code's calls took.
- After each round the build counts the notes of the code in its output, and of every answer that code took, inlined, evaluated or compiled (`closed_note_used!`).
- One table says for each builtin what it stores where, one for each function of the runtime (`CLOSED_STORES`, `CLOSED_RUNTIME_STORES`). Gate n310 goes through all builtins.
- A constant's objects are walked to the end, each once, wherever the program gets the constant from: the last part only since stage memr (**the review disproved it for a φ-node, a statement's result and a call's constant answer, 1050**; `../memr/README.md` §1). There is no limit of depth or length (finding 945): the 603 constants of the target's session take 41 ms together, the largest,
  of 12,871 objects, 12 ms (`logs/walk.log`).
- **A set whose members cannot be listed is saturated:** calls at it stay dynamic, and the build refuses the program with the set, the place and who makes the value. Three causes: a value
  that C code makes, a set that still grows after round 16, more than 1024 members.
- **A member that was missed all the same ends the build or the program with an error that says so.** The verifier refuses a call that a member not counted reaches. A split's last branch
  names the set and the value's type (`Core._split_rest`), in place of a `MethodError` that looks like the program's own. **Corrected by the review (1052):** as an error that raises it could be
  caught, or swallowed by a task, and a wrong value came out. Since stage memr it ends the process (`../memr/README.md` §3).
- 948: the smallest number of candidates is kept for each set and round.

**What it does not see, by assumption.** Code that the program evaluates when it runs (`eval`, `include`). The check's answer lists each line of the program, or of a package outside Julia
and TraitWorld, that evaluates code (`eval1`: the binary ends with the message above; never with a wrong value only since it ends the process, stage memr).

**Choices, marked mine:**
- The evidence is no kind of `keep`'s notes and is not taken by `take_notes!`. `keep` hands notes over while it infers, when this evidence does not exist yet. The reading links each
  statement to the answers it took in the end, so an answer thrown away on the way counts nothing.
- An object made at a type that is not concrete belongs to the frame that makes it (§13). Before that rule every such tuple shared one place, and the target's second round met every type at
  every set (`logs/carry-before.log`, `logs/carry-after.log`).
- A call that no answer resolves gives no value (§13).
- A field read or stored to where the object's type is not known joins the fields of the objects that arrive there, by name.
- The fields of Julia's own errors that hold a value (`TypeError.got`, `BoundsError.a`, `MethodError.f` and `args`) are places.
- A finished task in a global or a constant is not walked: no image can hold one (`task5` to `task7`: refused, "Task cannot be serialized").
- A C function of a library keeps only what it is given as `Any`; a pointer stores objects only as `Ptr{Any}`; `jl_call_in_typeinf_world` gives no value of the program.

## 16. The merged build, and what decided

**Builds.** julia `mem` 782ecc1d85 (`next` 0b4faef7e2 merged), TraitWorld `mem` (`unified` 4e093c2 merged), the ports of the merged library. The base is stage price's trees: julia 0b4faef7e2,
TraitWorld 4e093c2 (`ARM=price`). A log that names julia 8c51356798 with a star is of the same sources, built before their commit. The logs are in `logs/final/` where no other place is named.

### Who made the TOML error a member

- Code that is inferred while the build's driver loads the program is inferred before the first round. No set has a member then.
- One such function is `_built_message` of TraitWorld's `build_errors.jl`. It calls `showerror(io, e)` with `e::Exception`.
- The set had no member, so the call was inferred at the set itself. It took all of some 60 methods of `showerror` as its answers, TOML's among them.
- What those methods forget was counted, and the count never shrinks. The tool is `tools/why/`: the shortest way by which a round reaches a method.
- **The rule (mine): a call at a set that has no member yet takes no answer and gives no value** (`forgotten_no_member`). It cannot run: no value of the set exists. The count that inference read is
  kept for the first round, so the code is inferred again once a member is known.
- The target's binary was 1.02 % larger than the base's before the rule (julia 84ce7766e8), and is 0.34 % larger with it.

### The conditions

| | Result | Log |
|---|---|---|
| Gates n308, n309, n310 | pass | `n308.log`, `n309.log`, `n310.log`; `../oracle-runs/mem` |
| The same gates on the base | all three fail | `gates-on-price.log` |
| The control: §13's first part cut out | n308 fails (`exc1`, `tail2`) | `cut-made.log` |
| The generator, seeds 1000 and 2000 (480 programs each) | 0 differ | `differs-1000.log`, `differs-2000.log` |
| The generator, new seeds, `WIDE=1` and `WIDE=2` (480 each) | 0 differ | `differs-21000-wide1.log`, `differs-22000-wide2.log` |
| The target's binary | +0.34 % (10 225 624 against 10 190 632 bytes) | `turns.log` |
| The four programs | table +0.16 %, report +0.09 %, plot +0.11 %, ode −0.08 %; 0 errors, equal output and pictures | `../demo-mem`, `../demo-price` |
| The first check in a session, three by turns | 5.94, 6.05, 6.03 s against 5.81, 5.84, 7.59 s: +3 % by the medians, on a shared node | `turns.log` |
| The second and third check | 2.14 and 1.88 s against 2.04 and 1.88 s (medians) | `turns.log` |
| The target's build | 46.0 against 43.7 s, +5 % (medians) | `turns.log` |
| comp's test | each verdict and each trimmed build as in `../join/logs/comp`. That reference is of julia 569d9b62df, older than the base | `../comp-final` |

### Every part has a program that fails without it

Each part was cut out of the build (`tools/cut/`), and n308 run (`cuts-n308.log`, `parts.log`).

| Part cut | What fails |
|---|---|
| `made`: an object made at a type that is not concrete is its frame's | `exc1`, `tail2` |
| `applied`: a splatted tuple's elements | `tuple5` |
| `constants`: what the image holds | `const3`, `image2` to `image6` |
| `errors`: the fields of Julia's errors | `error1`, `error3`, `error4` |
| `from_c`: a callback's arguments | `cfun2` |
| `parameters`: a type's parameters | `param2` |
| `pointer`: an object's address | `ptr2` |
| `tasks`: a task's function | `task3`, `task4` |
| `elements`: a memory whose element type is not known | `elem1` (new) |
| `same_object`: an object made at a type held as a value, read where its type is known | `made6` (new); the base's binary dies on it too |

**Four parts had none, and are deleted:**
- *the list of what gives a type.* Such a value may be of any kind, `Any` says it;
- *the type of what a wide field stores.* The place is `Any`;
- *the name of a field against its number, by the object's type.* A name and a number may be one field;
- *the instance at the compileable signature, where a method's parameter is not known.* In the two programs written for it (`param4`, `param5`) it counts nothing even when it is there, and both are right without
  it. I did not find out why the narrow instance is the one that runs. If a program needs it, its binary ends with the message of a missed member.

The target's size with the first three cut one by one and together: 10 224 792 to 10 224 976 bytes, 10 224 976 with none cut (`cuts-target.log`). So they were no precision either.

### The size of `forgotten.jl`

| Part | At the merge | Now |
|---|---|---|
| the places | 65 | 65 |
| the table of builtins | 51 | 47 |
| the runtime's functions | 26 | 21 |
| the walk (what a frame forgets) | 883 | 853 |
| the flow and the count | 553 | 510 |
| all | 1578 | 1496 |

**The stage adds more than it removes:** julia +1812 −478 lines against the base, of it `forgotten.jl` +1496; TraitWorld +35 −7, the reason's line apart.

**What the rule makes unnecessary, all deleted in this stage:**
- the reading of optimised code: the old `closed_note_used!`, `closed_note_value!`, `closed_origins!`, `closed_note_held!`, `closed_note_raised!`, `closed_raising_foreigncall`,
  `closed_global_read!`, `closed_note_global_store!`, `closed_startup_instances`;
- the walk of a constant with its limit of depth: the old `closed_note_constant!`, `closed_holds_none`;
- the note of a split's result, made while inferring: `closed_note_result!` and `ClosedCheck.results`;
- one place for a field of a whole family: `closed_field_site`;
- of this stage's own: the step that took the notes out of the image. An image leaves inference's results out by itself.

### What `next` accepts and this build refuses

| Program | Message | Verdict |
|---|---|---|
| `made1` | `saturated: Main.Animal: a value made by the C function jl_call1, whose type the program does not name, can reach it` | True: at `n > 5` the value is of a type that no code names. The base's binary is right only because the runs do not go there |
| `rounds17` | `saturated: Main.Animal: it still has new members after the last of 16 rounds` | True: the base's binary dies with a `MethodError` |

- No program of the demonstrators, the target, comp, the corpus or the generator is newly refused.
- **The session's check now refuses what the build always refused** (finding 1031): `nest1` to `nest3`, where each member is wrapped in a new one and put back in a vector of the same type. The set has no last member. On `next` the
  check says "fully typed" and the build refuses with 36 members, still growing. Gate n299 held such a program as one that passes; it now holds it as one that a build refuses.
- `made3`, `made4`, `open1` to `open8`, `task5` to `task7`, `base5`, `error2`, `hint1`, `hint2`, `scope1` are refused on both.

### The oracles

`../oracle-runs/mem`, beside `../oracle-runs/price`. Every failure is a known one. Gates, corpus, lib, suites and mbuilds ran on TraitWorld 272ff7a, the final head. Base, scan, record and sagc ran on 05b5b11, which differs by
the wording of one message.

| Oracle | This stage | price |
|---|---|---|
| gates | 307 of 309 (n75, n130) | 304 of 306 (the same two) |
| corpus, engine off | 366 of 484 | the same rows |
| lib | 28 of 29 (`declsigs.jl`) | the same |
| suites, mbuilds, base, scan, sagc | as price | |
| record | 713 known rows, of them 19 new (finding 1032) and 14 more of a known kind in the compiler's own code | 680 |

- The corpus with the engine on (470) was not run.
- **The 19 new rows** are of four programs. This stage compiles the functions that a task may run, so Julia's `wait_forever` and what it prints are in the check. The oracle asks the check without the library's replacements for a build, and
  there the printing is refused. Built, such programs are accepted and right (`io/`, `io.log`).
- **Three gates failed in the first round.** n297 needed the ports' environment in this stage's root. n241 wanted the new file's questions about types classed. n299 is the growing set, above.
- Findings 952 and 953: 960 of 960 generated programs are accepted and none rests on ended code; `b1` to `b3`, `c1`, `c2` are right (`rests.log`).

### The proxy of §12

Refuted, by the criterion of §12 (`proxy.log`, three runs by turns):

| | Round 1 | 2 | 3 | 4 | 2 to 4 (medians) |
|---|---|---|---|---|---|
| all instances again | 4.76 s | 4.56 | 2.98 | 3.23 | 10.9 s |
| only those that read a set that grew | 5.10 s | 4.87 | 3.41 | 3.13 | 11.3 s |

- 98 of 323 instances are inferred again in round 2 and 53 of 362 in round 3, yet the rounds are no shorter. All 394 are in round 4, the round for "no member" as a fact.
- `late1` and 14 of the 17 probes of `../kept-review/trim` are built and right with it. `a1` to `a3` are refused with it, without it and on the base, with the same first errors (`refused-a.log`).
- Where the time of a later round goes was not profiled.

### Choices of this part, marked mine

- The rule of a call at a set without a member, above.
- The four deletions, above.
- The check's reason at such a set says "at most 64 members, and over none of a set that grows without end". The build's line has the cause itself.
- n299's program is refused in place of passing: the check follows the build.
- The new rows of `record` are known by finding 1032 and not repaired: the function that a task runs is a root of the output, so no caller's record names it.

### Not done

- `next` went on while this ran (stage edge and later). Those heads are not merged here: a trial merge of 89c4464655 has no conflict. `split_case_edge!` is not touched.
- comp was not run on the base price, only compared with join's logs.
