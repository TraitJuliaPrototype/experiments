# W-191: where the closed build's time goes (`city_report` versus `csvdf`)

The question (the user, 2026-12-09): "a build for a simple program taking an hour is completely broken. You need to
profile what is happening there and how to bring down compile times."

Stopped before the end (2026-12-09, the main session: compile-time work waits for the fully typed design). What
follows is what was found so far; nothing here is recorded in the writeup yet.

## How to run

On a compute node, from the workspace root:

    tools-local/onnode.sh -c 8 -t 3:00:00 -- experiments/implementation/e566/buildtime/perfbuild.sh <program> <label> [tree]

- `perfbuild.sh`: the program's trimmed build as `../build1.sh` makes it (images, then the object step under
  `--trim=safe`), with `JULIA_CLOSED_BUILD_REPORT=1`, the object step sampled by `perf record -F 49 -g` with the
  JIT's code named (`ENABLE_JITPROFILING=1`, a jitdump in `out/<label>-<program>/jit`), then linked and run on
  `forks/data/people.csv`. `PERF=0` builds without perf. Default tree `wt/w191-prof` (the round report below needs
  its commits). Logs: `logs/<label>-<program>.build.log`; the profile `logs/<label>-<program>.stacks.txt`, made in the
  job (perf reads the system image's symbols by path, so a later rebuild of the tree spoils a later report).
- `stacks.py`: `perf script -F time,ip,sym | python3 stacks.py [top] [window s]`: each sample's phase (inference,
  the read of a round's code, the invalidation between rounds, the verifier, codegen/LLVM, loading), the part of
  inference (abstract interpretation, optimizer, backedges, IR decode/encode, caching, GC), self and inclusive
  counts, the nearest Julia caller of the runtime's hot spots, and with a window the parts per window.
- `rounds.py <build log>`: the round report of a build as a table (per round: compile and read times, instances,
  instances inferred, the sets that grew, what ended), the new members by type name, and **every flow from a type's
  place** on the new members' paths, with the statements no site was followed for: the tool for the pattern below.
- The round report itself is in the compiler (`closed_round_report`, `closed_report_new_members` on `w191-prof`):
  per round, the new members of each grown set with the place that made each one a member, the instance that
  forgot it there, the chain of flows to the set, and every flow out of a type's place into the set's places.

## Where the time goes

| Build | Profile | Finding |
|---|---|---|
| `city_report` r25, julia-next 9b73c8eb01, after 78 min of the object step (job 3903166, RSS 19 GB) | `logs/r25-attach.stacks.txt` (perf attached 60 s), `logs/r25-eustack.txt` | 99 % inference; within it GC 31 %, `store_backedges` 23 % (`jl_method_table_add_backedge` → `_typename_add_backedge`, a linear scan with `jl_types_equal` per edge: quadratic in the instances), IR decode (`jl_uncompress_ir`) 24 % inclusive |
| `city_report` p1, w191-prof d44ebffe35, rounds 0 and 1 | `logs/p1-city_report.stacks.txt`, `logs/p1-city_report.rounds.txt` | 85 % inference, of which optimizer 38 %, abstract interpretation 27 %, GC 10 %, `store_backedges` 3.5 %; `closed_note_used!` 1.6 %, the invalidation 0.05 %. Ordinary inference: the cost is the number of instances |
| `csvdf` p1 | `logs/p1-csvdf.rounds.txt` | 4 rounds: compile 20.7, 30.4, 28.2, 24.1 s; read 0.4–0.7 s each; verifier 5 s; object step 193 s. Round 3 infers 495 instances and still takes 24 s: each round collects every instance's source again (`ci_has_source` decodes it) |

The rounds of `city_report` (`logs/p1-city_report.rounds.txt`, `logs/d2-city_report.rounds.txt`):

| Round | Compile | Instances | Inferred | `Column`'s members |
|---|---|---|---|---|
| 0 | 54 s | 9,410 | 48,216 | 16 → 220 |
| 1 | 236 s | 38,677 | 160,046 | 220 → 516 |
| 2 | (not reached in the runs; r25 was still in it or later after 78 min) | | | |

`csvdf`: `Column` 16 → 73 → 95, then no growth; instances 4,226 → 8,235. The methods with the most instances in
`city_report`'s round 1: `BoundsError(::Any, ::Any)` 2,364, `throw_boundserror` 2,255, `do_call` 1,748,
`_combine_tables_with_first!` 1,548, `groupreduce!_helper` 1,479: one instance per member of `Column` and more.

## The pattern and the rule

**A wide type's place collects the program, and the members' own code feeds it: members by use with no fixpoint.**

- Rule (compiler §7.6, "Members by use"): a place typed by an abstract type that is no set is its site; "each
  site's values flow to its type's place too: a value whose site the build cannot follow ... counts every value of
  its type". So the place `Any` holds every value the program keeps at any site typed `Any`.
- `BoundsError.a` is such a site: every array whose code checks bounds is there (`Memory{UInt8}`,
  `Vector{Core.CodeInstance}`, `Memory{Base.PkgId}`, ...).
- One value the build did not follow, passed on to a place that reaches `Column`, makes all of them members.
  Found in turn (`logs/d2`, `d3`, `f1`, `f2`, `f3` `.build.log`, "from a type's place"):
  - a call left to dispatch (`keys(x)`, `length(x)` in `_combine_process_pair_astable`, a `@nospecializeinfer` method);
  - the exception a `catch` reads (`_waitall`), pushed into a `Vector{Any}` whose element site feeds `DataFrame(columns::Vector{Any})`;
  - a tuple's element (`getfield(iterate(itr)::Tuple{Any,Int}, 1)` in `copyto!(::Vector, ::DataFrameColumns)`);
  - in all, 530 flows out of a type's place into `Column`'s places in round 0 (`f3`): tuples (`Core.tuple`, `_apply_iterate`), `_svec_ref`, `foreigncall`s returning `Any`, `:new` of a closure family, `apply_type`.
- Each member's code then throws `BoundsError` at its own views and reinterpretations (`SubArray{…, M, …}`,
  `ReinterpretArray{…, M}`): new arrays at `BoundsError.a`, new members in the next round. 16 → 220 → 516; each
  member adds instances of every function on `Column`. The rounds stop only at their bound of 16.
- The secondary costs grow faster than the instances: `_typename_add_backedge`'s scan, the decode of every
  instance's IR in every round, GC on a 19 GB heap.

## The commits on `w191-prof` (wt/w191-prof, from `next` 9b73c8eb01; not pushed)

| Commit | What | Measured |
|---|---|---|
| d44ebffe35 | The round report: phases' times, instances, instances inferred, sets that grew, methods with most instances; verifier time | p1 (both programs) |
| f2088d9b75 | The report names each new member, the place that made it one, the chain of flows | d2 |
| 974a9d72c1 | The report names the flows from a type's place on the new members' paths, with the statements not followed | d3 |
| e2c0db9d51 | **Fix:** a call left to dispatch passes no value on (the verifier refuses it; once resolved, its targets' results are its sites) | f1: `csvdf` 0 errors, 185 s; `city_report` still 16 → 220 (next source: `the_exception`) |
| 4ca6a3fb73 | **Fix:** the exception a `catch` reads is a place, the values `throw` is given; an assertion's, `ifelse`'s, `compilerbarrier`'s value is its operand's | f2: still 220 (next source: a tuple's element) |
| 7c7a18f194 | The report lists every flow out of a type's place into a set's places | f3: 530 such flows |
| f0f34141a6 | **Fix at the rule:** a value no site was followed for, typed by an abstract type that is no set, counts no value (also a tuple's element read at an unknown index, and an operation's result with no branch yet); the report counts and lists each such flow | f4, below |

f4 (the last commit), `logs/f4-*.rounds.txt`:
- `city_report`: round 0 54 s, `Column` 16 → **77** (was 220); round 1 131 s (was 236 s), 20,125 instances (was 38,677),
  `Column` 77 → **107** (was 516). Stopped in round 2 when the work was halted: no end-to-end time.
- `csvdf`: 4 rounds, 0 errors, object step 186 s (r25: 188 s), linked, runs (`rows 10000 columns 7`, `first 1`); 13,577
  flows from values no site was followed for, in 136 places by type and code (listed in the log).
- Not run: the gates on the tree; `city_report` to its end and its binary.

## What remains

- The last fix trades the fallback "every value of its type" for "no value": a type that reaches a set only through
  a statement the build does not follow raises `MethodError` at the branch (G1). It is a tension between build time and
  completeness, for the main session to record. The principled complement is to follow more: **a tuple's element as a
  place** (the iteration protocol makes it the most common source), then `_svec_ref` and the foreign calls.
- Even with the fix `Column` grows over rounds (77 → 107 → ?) and round 1 costs 131 s: the per-member instances of
  `BoundsError`/`throw_boundserror`, `do_call`, `groupreduce!_helper`, `_combine_tables_with_first!` remain.
- Each round collects and decodes every instance's source again (`csvdf` round 3: 24 s for 495 instances inferred);
  keeping the round's sources for instances that did not end would make a round cost what it re-infers.
- A closed build stores backedges that nothing can use (nothing joins later, §7.6): `_typename_add_backedge`'s
  linear scan was 23 % of r25's late profile.

## Logs

- `logs/r25-eustack.txt`, `logs/r25-attach.perf.data`, `logs/r25-attach.stacks.txt`: the main session's r25 build.
- `logs/p1-*`: the profiles with the round report (`.stacks.txt`, `.rounds.txt`, `.build.log`).
- `logs/d2-*`, `d3-*`, `f1-*` … `f4-*`: the diagnostic and fixed builds (`.build.log`; `.rounds.txt` where summarized).
- `logs/build-tree-*.out`: the tree's builds (each `BUILD EXIT 0` but the first, which lacked the stdlib artifact files
  copied from julia-next).
