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

## Rule choices (all mine)

- **The exit code is 1, by `_exit`, not a signal.** Alternative: `abort()`, as Rust. Julia's own `Process.exitcode` is 0 for a process that a signal ended, so a script that looks at it alone would take the failure for
  a success. No exit hook runs: a hook is the program's code, and may write a wrong result.
- **An opaque closure that codegen cannot name is an error, no longer a warning.** Such a program never ran.
- **The task's check is a list of types compared one by one when a task starts.** A demonstrator has a few. It is only in trimmed binaries.
- **The body of an opaque closure has one place for its captures per source method,** not per frame that makes it. Two frames that make one closure share it. Plain and sound; it costs precision only there.

## Part B

In work, on branch `memrb`.

## How to run

    bash wt/memr-exp/implementation/memr/quickA.sh first second third missed routes2 routes3 d,1000,0 n344     # the programs, random programs, a gate: a job each
    tools-local/onnode.sh -c 4 -m 40G -t 2:00:00 -- bash wt/memr-exp/implementation/memr/demo.sh A 2             # the demonstrators and comp against `sites`
    bash wt/memr-exp/implementation/memr/oracles.sh <label>                                                     # the nine oracles

- `run.sh`, `check.sh`: the review's programs as binaries, and asked of the session's check. `routes.sh`: the review's random programs.
- `patch-driver.jl` tries an edit of `forgotten.jl` without a build. `notread-driver.jl` says who took an answer that was not read.
