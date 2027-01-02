# laws: does a Julia build keep the laws of types and memberships?

The tool draws small worlds at random: traits, abstract types, structs, wrappers with bounds, memberships, types, values. It asks a build each law, makes every violation small, and prints it as a program. The model and the laws: `writeup/plans/2027-01-01-types-as-sets.md`. The first results: [`../../implementation/laws/README.md`](../../implementation/laws/README.md) (E-1024). It repairs nothing.

**Run it** (from the workspace root):

    tools-local/onnode.sh -c 16 -- bash experiments/tools/laws/laws.sh <julia tree> <TraitWorld tree>      # about a minute
    tools-local/onnode.sh -c 16 -- bash experiments/tools/laws/laws.sh <julia tree> plain                  # no traits: also for v1.13.2
    tools-local/onnode.sh -c 30 -t 1:00:00 -- bash experiments/tools/laws/deep.sh <dir> 1 16 4 <julia tree> <TraitWorld tree> --time 240 --jobs 3

`deep.sh` makes one run per seed, here 1 to 16, four side by side, and prints them as one report. Started again, it leaves out the seeds that are done.

| Option | |
|---|---|
| `--seed n` | another sequence of worlds. One seed and world give one case, on any machine |
| `--time s` | the time in seconds, 60 by default: half to draw, the rest to make small |
| `--jobs n` | 8 by default. Each job has three processes: the build, the build again for a fresh session, v1.13.2 |
| `--all` | the build runs with `--compile-by-facts=all` |
| `--law L4` | makes small only what breaks the laws whose name begins so |
| `--case n` | world n alone |
| `--until ID` | takes the worlds in order and stops at the first violation of the rule `ID`: how soon a fault is found |
| `--keep n` | how many violations of each law are made small at most (30) |

**The exit code** is 1 if a violation is new or a repaired fault is back, 0 if all are known or plain Julia's.

**Compare two builds** before a merge:

    tools-local/onnode.sh -c 30 -- bash experiments/tools/laws/compare.sh <julia A> <julia B> <TraitWorld tree> [<TraitWorld tree of B>]

- Both builds are asked the same questions about the same worlds: `<:`, the declared relation, `isa`, whether a meet is empty, whether a join is above both types, whether it is `Any`. Once with the memberships in force, once after they are taken back.
- A table counts the answers that went from yes to no and from no to yes. Below it, each kind of difference has a few smallest programs, with what A and B print.
- It judges nothing: a repair changes answers too. Read the yes→no first.
- It takes `--seed`, `--time`, `--jobs`, `--all`, and `--show n`: how many programs of each kind of difference it prints (12).

## How to read a report

- **The table.** One line per law: in how many worlds it failed, how often, the first world; then how many of these were made small, and how many of them v1.13.2 breaks as well ("plain's"), only the build does ("ours"), or neither when asked alone.
- **NEW.** A violation that no rule in `expected.jl` takes. Its program was run again in a fresh process without the tool, and printed what stands beside it.
- **expected, ID.** A rule we know. Three programs of it at most.
- **plain Julia's.** v1.13.2 breaks the law too, at the same case with no trait: a trait becomes an abstract type, a membership a declared supertype or nothing. These fail no run.
- **depends on what the session did before.** Broken in the tool's long session, twice, and not by the program alone. These fail no run: look at them by hand.
- **finding ID: stands / gone.** Each rule has a witness, a program that shows the fault. "Gone" means that it prints something else now. What it would have taken goes to the next rule that fits and still stands. What no rule takes is listed as new.
- **finding ID: BACK.** The fault is in the list `REPAIRED` of `expected.jl`, and its witness shows it again. This fails the run. Add an ID to the list when its repair is on `next`: 1164, 1228, 1247, 1249, 1250, 1253 and 1256 are there, so a build without them fails.

The names: `<:` asks the memberships, `Base.subtype_declared` the declared types only. Laws that end in `0` ask the second.

## When a violation is new

1. Run its program by hand, and vary it.
2. Name the rule that produces it, not the case. Give it a finding.
3. Add a `Rule` to `expected.jl`: the ID, a sentence, a test of the smallest program, a witness with what it prints.

**The test is an approximation.** It reads the law, the question and the shape of the program. A test that is too wide hides the next fault, so name the laws in it. `merge.jl <dir>` applies the rules afresh to the records of a deep run.

## The files

| File | |
|---|---|
| `gen.jl` | the universe: worlds, types, values, other spellings of a type, wider types |
| `laws.jl` | the laws as questions, a case as a program, the same case without traits |
| `worker.jl` | the process that answers: all laws of one world at once, or the steps of one program |
| `run.jl` | the run: draws, judges, makes small, confirms, reports |
| `reduce.jl` | makes a case small and gives it one order and one set of names |
| `expected.jl` | the rules we know, with their witnesses |
| `merge.jl`, `deep.sh`, `laws.sh` | one report from many runs; many runs; one run |
| `compare.jl`, `compare.sh` | two builds asked the same questions |

- A new law about types in one world: a line in `STATIC` (`laws.jl`), and where the bulk check finds it (`static` in `worker.jl`). A law over a history of memberships: `TIMED`.
- A question that does not end, or ends the session, is a violation of its own (law `answers`, or `L4`). The worker writes its place to shared memory before each question.
- Scratch: `/p/tmp/$USER/tw/laws/` (`LAWS_SCRATCH`): a depot per build, and the programs of each run under `out/`. Delete `out/` when done.

Next: nothing open. What the universe lacks: E-1024's README, "Not covered".
