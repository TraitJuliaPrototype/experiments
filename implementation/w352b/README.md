# w352b: what the reviews of stage w352 found, fixed (findings 364 to 367, 369, 392, 393, 435, 436, 438, 439; E-740 to E-749)

The review of `w352` ([`../w352-review/`](../w352-review/README.md); `writeup/reviews/2026-12-22-w352.md`) held it back for four findings, 364 to 367. The recheck of this stage's first head ([`../w352b-review/`](../w352b-review/README.md); `writeup/reviews/2026-12-22-w352b.md`) found two wrong values more. This stage fixes them all, so that `w352` and `w352b` merge together. Written while the design documents are paused (`CLAUDE.md`): the findings and rule choices are in §8 and §9.

- **The final head:** julia `w352b` 89d9f2c4a3, on `next` 91711cfeda, which can fast-forward to it. `src/gf.c`, `src/toplevel.c`, `src/datatype.c`, `src/staticdata.c`, `Compiler/src/`. TraitWorld unchanged (fcf25c3, read from `wt/w352b-tw`).
- **Status:** built and checked; stopped before the merge.
- **Two heads in this file.** §1 to §5 give the reasons and the comparison with `next` and `w352`, measured on the first head, a842dc7181 ("the first head"). §7 gives the final head's results.
- **Not here:** 368 (its gate n147), 391 and 437 (interrupts; a stage of their own).

## The invariant

**No code that rests on an unanswered or a failed member runs outside a check.** It holds by one list and one count.

- **The list, `jl_member_pending`: the notes.** A note is one use of a member with no answer: the member, the set, the code that rests on it. Inference makes it, under the queue's lock, before anyone can call that code. Who made it does not matter: a compile, an ask of the hook, reflection.
- **The count, `member_checks_running`: the answers under way.** Two raise it.
  - A drain, before it takes notes from the list. It lowers the count once each is answered: the member passed, or the code is ended in every world.
  - A check at a member's first use, before its state says "in progress". It lowers the count once it has drained the notes that waited for it. Notes at a member under check stay in the list meanwhile.
- **So a note is at every moment in the list or behind the count, until it is answered.** Reading the list empty, and then the count at zero, says that every note made before is answered.
- **A task about to run code waits for exactly that** (`member_wait_queue`): after its outermost inference, at a constant's code, at the first run of code compiled lazily. Where the count is zero and the list is not empty, nobody need come, so it drains the list itself.
- **Failed:** answering a note with a failure ends its code and that code's callers. Code found before the ending is tested again before it runs, and a compile hands out no code whose edges name ended code. A top-level block keeps no edges. It is ended where `member_failed_notes` moved since its inference began: each failed note adds to it, and so does an inference that takes ended code.
- **`member_asks` keeps nobody waiting.** It is the number of calls of the hook under way, and says only whether a task may be inside a check.

*Where it does not hold:*

- *Inside a check:* its own code uses members under check. That is the rule.
- *An interrupt* can leave the count raised (437), after which other tasks wait for ever, or the inference depth raised (391), after which that task drains nothing. An earlier text here said that the count is left right on every way out. That is false.
- *A task that holds a runtime lock, or runs a finalizer,* does not wait.
- *Compiled code entered before the failure* runs on.

*Checked, and only read:* the probes of §7 check the invariant from outside, by wrong values. Its argument, the memory order among it, is read against the code and was not run on ARM. One order of events is known to pass it: a drain puts back a note whose check began at dispatch in between, and that check ends in a finalizer, where it may not drain. The note is then back in the list, but a task between its two reads can miss it.

## How to run

From the workspace root, `source env.sh`, on a compute node:

    tools-local/onnode.sh -c 16 -m 90G -t 3:00:00 -- bash <this>/all.sh p364 p365 p366 p367 first recheck intr c201 cost sticky paths

- `all.sh <part> …` runs the tables below through `probes.sh` (one program over builds, K processes each; its header says how). `BUILDS` names the builds: `next` 4d0484c6b0 (`julia-next`), `w352` 21ea90d40f (`wt/w352-julia`), `fix` (`wt/w352b-julia`, the first head); a suffix `-c436` names the working build of the final code, `-f` the final head (`wt/w352c-julia`). The logs' headers print the commit stamped in each build. For `w352` they say 4d0484c6b0: it was built from the edited tree before its commit. Its sources are older than its library and the tree is clean at 21ea90d40f, so the code is the commit's. A `*` is an untracked build log in the tree.
- The programs: the review's (`../w352-review/prog/`), and here `prog/`: `endcost`, `c201`, `ocblocks` (E-740), `first` (E-741), `recheck` (E-742), `intr` (E-743), `constcall`, `endedge` (E-748), `late`, `refl` (E-749). The recheck's (`../w352b-review/prog/`): `left3`, `asked`, `intr3`.
- `gates.sh`: this stage's gates over builds, then some of them ten times (E-746).
- `where.sh`: gdb samples of the main thread beside tasks that call a failed member.
- `logs/dev/`: logs of earlier builds of this branch, named where they are used.

## 1. The fix, rule by rule

- **364: the ended block's CodeInstance is rooted** (`jl_as_global_root`, one line in `jl_toplevel_eval_flex`).
  - The JIT keys emitted code by the CodeInstance's address and drops the key when the code is compiled. An ended block is never compiled, so its key stays; a rooted instance's address is never reused.
  - *What else the JIT holds on this path:* the CodeInstances of the callees the block reached. Inference puts each in its MethodInstance's cache before it is emitted (`add_codeinsts_to_jit!`), so its method keeps it. A method that only the block holds is an opaque closure's; the block's literals are rooted when it is emitted (`jl_optimize_roots`), the closure's method among them, and probed (`ocblocks`, §2). The MethodInstance and the consumed source are held by no address in the JIT; the rooted CodeInstance keeps them.
  - *What it keeps alive:* §4.
  - *The alternatives:* compiling the ended block, so that the JIT drops it as it does a block that ran (built first, 01b1c7ffc1; sound, but it compiles code that never runs, and a block with many failing uses took clearly longer; no log was kept, so no figure is given); taking it out of the JIT's four tables (not built: about 25 lines in `jitlayers.cpp` and its exports, by estimate; it would free what the root keeps).
- **365: the instance's bit is set only from a lookup at the instance's own signature** (`cache_method`). The lookup's other uses were read, not probed:
  - the guards and the world bounds go to the entry, whose signature the lookup was asked at: right;
  - `cache_with_orig` is kept on the instance ("do not revisit") although the lookup was at one entry's signature. It only makes later entries exact, which is always right: a cost, no wrong value.
- **366: a block is ended where any noted use failed since its inference began, whichever task failed it** (`member_failed_notes`), and **a note is never out of sight** (`member_checks_running`). The argument, in the order the code runs:
  1. A note is made during inference, before the code that rests on it can be used by anyone.
  2. The count is raised before a check's state says "in progress", and before a drain takes notes; it is lowered once the notes that waited for the check are drained, and once a drain has ended the code of every note it took. A failure is added to `member_failed_notes` after its code is ended and before the count is lowered.
  3. A block's compile, after its inference, drains the queue. The drain takes the queue's lock, so for each note the block rests on: it finds the note and answers it, or another drain took it earlier, whose raise of the count this lock orders before what follows. A note it puts back (a check in progress) belongs to a check that has raised the count and drains it before lowering.
  4. Then it waits until it reads the count at zero (acquire). All of the above have then lowered it, so their failures are in `member_failed_notes`, read next.
  - *Exceptions:* the hook's own throw is caught as before. A throw elsewhere (an interrupt at a lock's release) keeps the check it cut short as failed, which dispatch asks again, puts back the notes not answered, and lowers the count, but for 437.
  - *The queue's test without a lock* (`member_queue_active`) reads the list, then the count, against a writer that raises the count and then empties the list. The list's first publication is a release store. The order holds by acquire and release on the list's pointer; its length is a plain read, exact on x86, argued no further for ARM.
- **367: a member with a kept answer that is asked again is no check in progress.** The answer stays "failed" meanwhile, and nobody waits.
  - *The task that asks* sees its own pair in progress (`member_state_get`): the library may really check the member again (a declaration made since), and that check's inference uses its member as a first check's does.
  - *It leaves the method cache alone:* a failed member has no entry there (the cache invariant), so the walk and the drop of the leaf cache at each failed call are gone.
  - *On the first head it drained only the notes at its own pair.* That is the cause of 436; the final head drains them all (§5).
  - *Is it enough without 366's part?* No: the first use has no kept answer, and there `w352` returns `1.5` in 1,605 to 2,750 of 4,349 to 5,851 blocks (§3, `first`).

## 2. 364 and 365: the tables (E-740, E-744)

All with one thread. "Holds" is the rule: a failed member's use raises, everything else has its value.

| Changed condition | Program | `next` | `w352` | the fix | Log |
|---|---|---|---|---|---|
| the ended block's instance is rooted | `natural`, 2,000 blocks, 4 processes | fails: all 2,000 return `1.5` | fails: 4 of 4 end in a segmentation fault | **holds**: 0 wrong, 4 of 4 | `logs/natural.log` |
| the same, forced collections | `gcblocks fail`, 200 blocks, 8 processes | fails: all 200 | fails: 8 of 8 processes | **holds**: 0 of 1,600 | `logs/gcblocks.log` |
| the same, an opaque closure in the block | `ocblocks`, 200 blocks, 6 processes | fails: all 200 | fails: 6 of 6 processes | **holds**: 0 of 1,200 | `logs/ocblocks.log` |
| a block that is not ended | `gcblocks pass`, `plain`, 8 processes each | holds | holds | **holds** | `logs/gcblocks.log` |
| the bit only from the instance's own signature | `bits warm` | holds: bits 0, value 7 | fails: bits 2, value 1 | **holds**: bits 0, value 7 | `logs/bits.log` |
| the same, nothing compiled before | `bits cold` | holds | holds | **holds** | `logs/bits.log` |

## 3. 366 and 367: the tables (E-741, E-742, E-743)

| Changed condition | Program | `next` | `w352` | the fix | Log |
|---|---|---|---|---|---|
| a failure by another task's drain ends the block; known member, block folds it | `known fold`, 40 s, 6 processes at each of 2 gaps | fails (inference stops with internal errors) | fails: a value in 4 of 12 processes; 4 to 296 blocks in 40 s | **holds**: 0 of about 57,600 | `logs/known.log` |
| the same through a function | `known func`, 6 processes | fails: 1 to 12 of 207 to 320 | holds: 0 of 1,851 | **holds**: 0 of 18,758 | `logs/known.log` |
| the same at a FIRST use, two other tasks | `first fail`, gap 0, 4 processes | fails: 7,428 to 8,711 of 7,788 to 9,003 | fails: 1,605 to 2,750 of 4,349 to 5,851 | no value returned in 19,403 blocks; 3 raised a `TypeError` (369) | `logs/first.log` |
| the same, gap 3,000 and 20,000 | `first fail`, 4 processes each | fails: nearly all | fails: hundreds, and corrupted processes (364) | no value in 38,619; 1 `TypeError` (369) | `logs/first.log` |
| passing first uses | `first pass`, 3 gaps, 4 processes each | holds | holds | **holds** | `logs/first.log` |
| a failed member asked again keeps nobody waiting: 1 task | `pass 1`, 40 blocks, 3 processes | 17 to 24 ms a block | 3 of 3 give no result in 60 s | **holds**: 2.8 to 2.9 ms | `logs/pass.log` |
| 2 tasks, 4 tasks | `pass 2`, `pass 4` | no end in 60 s, 3 of 3 each | no end in 60 s, 3 of 3 each | **holds**: 2.9 to 5.2 ms | `logs/pass.log` |
| no such task; a task that makes passing first uses | `pass 0`, `pass -1` | 2.8; 3.0 to 4.2 ms | 2.8; 2.9 to 4.4 ms | 2.8 to 5.7; 2.8 to 3.0 ms | `logs/pass.log` |
| failing blocks beside 3 such tasks | `threads refail` | no end, 3 of 3 | no end, 3 of 3 | **holds**: 0 of 1,767 | `logs/threads.log` |
| three tasks share members, through functions | `threads func`, 4 processes | fails: 1 to 5 of about 1,100 | holds | **holds**: 0 of 5,234 | `logs/threads.log` |
| the same, in blocks | `threads shared`, 4 processes | fails: 234 and 240 wrong; 2 of 4 stop (369) | 4 of 4 stop (3 by 369) | **fails: 4 of 4 stop by 369** (§5) | `logs/threads.log` |
| a member declared after its failure passes | `recheck seq` | fails | holds | **holds** | `logs/recheck.log` |
| the same beside 3 tasks | `recheck par`, 3 processes | fails | no end in 120 s, 3 of 3 | 1 clean, 1 with one round of 40 left dynamic, its values right (390), 1 stops (369) | `logs/recheck.log` |
| finding 338 as it stands: a member whose method is fixed stays failed | `recheck seq` | holds | holds | **holds** | `logs/recheck.log` |
| an interrupt leaves no count raised | `intr`, 20 s, 4 processes | holds where it ends (§7, 391) | holds | **holds** where it ends: 40 blocks in 0.8 s after about 105 interrupts, 0 wrong | `logs/intr.log` |

- **The one slow row**, `pass 0` at 5.7 ms in one process of three, is the node: over ten processes the medians are 2.82 to 3.29 ms on the fix, 2.80 to 3.19 on `w352`, 2.88 to 3.29 on `next` (`logs/t0.log`).
- **`first` shows that 367's fix is not enough:** a first use has no kept answer, so the count of failed notes has to tell.
- **The review's other ways** (`paths`, `blocks1`): the fix gives `w352`'s lines, compared line by line; the only differences are a blank at a line's end (`logs/paths.log`, `logs/blocks1.log`).
- **`intr` ends early** with an interrupt that arrives outside the program's own `try` (`display_error`, "no exception handler available") in 5 of 16 processes on the fix, 3 of 10 on `next`, 0 of 4 on `w352` (`logs/intr.log`, `logs/intr-exit.log`, `logs/m384.log`). Those runs say nothing about the count. That the program and not the fix is the cause is a reading.

## 4. Costs (E-740, E-745)

- **Plain code:** 42.69 to 42.71 G instructions for the plain blocks of `sticky` on the fix, 42.69 to 42.77 on `next`; blocks beside the library with no failure 44.02 to 44.04 against 44.04 to 44.08 on `next` and 44.08 to 44.14 on `w352` (`logs/sticky.log`). A plain compile adds one atomic read per outermost inference, and for a block a second.
- **A block with failing uses** (`c201`, median of 3 processes, ms): 1 use 13.7 against 14.5 on `w352` and 11.1 on `next`; 20 uses 159 against 162 and 129; 200 uses 1,562 against 1,607 and 1,660 (`logs/c201.log`). `next` returns wrong values there.
- **What the root keeps alive:** one CodeInstance per ended block, with its MethodInstance, its inferred source and what those name, for the session. Resident memory per ended block (`endcost`, 400 blocks, 3 processes; `logs/endcost.log`):

| Block | `next` | `w352` | the fix |
|---|---|---|---|
| one failing use | 15 to 21 kB | 151 kB | 174 to 180 kB |
| one failing use and 40 statements | 15 to 17 kB | 227 to 229 kB | 284 to 298 kB |
| the same two, passing (not ended) | 8 to 17; 23 to 29 kB | 19 to 31; 21 to 37 kB | 23 to 25; 23 to 31 kB |

  - Most of it is there on `w352` too: the module the JIT keeps for an instance it never compiles. The root adds about 25 to 65 kB.
  - It is paid once per ended block, that is per block with a failed use. A session that retries a failing block a thousand times keeps 0.2 to 0.3 GB. Taking the block out of the JIT's tables would free all of it: recorded as **C-208**, not built.

## 5. What the final head adds to the first

- **436, 435, 393: the task about to run code answers the notes.**
  - *The cause:* on the first head a note counted only while its maker was between inference and drain, and a check at dispatch drained its own pair alone. A note left by a check's inference, or by reflection, made no one wait. Code inferred to a constant runs with no compile, so no drain came before it.
  - *The fix:* the invariant above. It removes a count (`member_inferring`) and the drain of one pair, and adds none.
  - *Against the recheck's rule* (an ask that has noted a member is a check in progress until a full drain): that rule needs a mark per task, and it covers asks only. `refl.jl` makes the same wrong value with no ask at all, by `Base.return_types`, on `next`, `w352` and the first head (`logs/refl.log`; gate n158).
  - *Against the smaller proposal* (a full drain after a first check): it leaves both a failed member really checked again (435) and reflection.
  - Neither of the two was built here. The recheck measured the first.
  - *367's speed stays:* a kept answer asked again makes no note and raises no count (§7, `pass`).
- **369: two causes, both in Julia's reading of worlds.** An inference's worlds became empty, and it stopped with an internal error.
  - *Code:* a failed check on another task ends code that an inference has found (`update_valid_age!`). The frame keeps its worlds, and its code is ended by that edge, since ended code ends what names it (`codeinst_as_edge`, `jl_promote_cis_to_current`).
  - *A method lookup:* it found a method-cache entry that the failed check then ended, and took the entry's empty bounds (`ml_matches`). It reads the bounds once and falls through to the full lookup where they do not hold the world.
  - *The one-line patch this directory held was wrong:* it ignored every empty range, so it hid the second cause, and the match's first world was lost. The patch is removed. With the first cause alone fixed, `threads shared` still stopped in 6 of 6 processes, and n157 failed in 9 of 10 runs (`logs/dev/c369.log`, `logs/gates-c369.log`).
- **392, 390: a membership that comes into force takes the kept failures back** (`jl_member_states_reopen`), and ends the code compiled around them. It is no matter of threads: `late.jl` shows 392 with one task on `next`, `w352` and the first head (`logs/dev/c392.log`; gate n179).
- **438: and once more right after the world counter's store,** under the same lock, at a declaration and at a load. By reading; not reproduced.
- **439: inference that takes ended code adds to `member_failed_notes`,** so a block that folds it is ended. One line in `update_valid_age!`. By reading; not reproduced. A window of a few instructions stays: a block takes the code after its worlds are stored and before its fill ends them.
- **Ended code is tested before it runs, waited or not** (`member_code_dropped`). Before, code failed between a call's lookup and its first run was returned. By reading; not seen.

## 6. The first head's gates and oracles (E-746, E-747)

| Gate | `next` | `w352` | the first head |
|---|---|---|---|
| n145, the ended block is kept (364) | FAIL | FAIL | PASS |
| n146, the instance's bit (365) | PASS | FAIL | PASS |
| n155, a failed member asked again (367): 1, 2, 4 tasks, each at most 60 s | FAIL at 2, 4 | FAIL at 1, 2, 4 | PASS, 10 of 10 runs, 3 to 5 s |
| n156, a failed note ends the block (366): 10 s | FAIL: 1,543 of 2,095 | FAIL: 985 of 1,842 | PASS, 10 of 10 runs, 11 to 12 s |

- `logs/gates.log`. n145 and n146 are the review's proposals; n145 fails on `w352` by a corrupted value (a `MethodError` in the gate's own code), as 364 does. n147 (368) stays with the review. n142 to n144 and the hook's other gates pass (`oracles-quick/`).
- **Oracles, the full matrix** on julia a842dc7181 and TraitWorld fcf25c3 (`oracles-full/`): no new FAIL.
  - PASS: mbuilds, sagc (`gf.c`, `toplevel.c`: 0 findings).
  - KNOWN rows only: corpus (180 of 190), gates (289; 186 passed, 1 failed), lib (309; 25 of 26 files), suites (E-373), base (304), scan (301, E-615), record (299, 308, T-207).
  - `--quick` before it: the same verdicts for its four parts (`oracles-quick/`).

## 7. The final head

Julia 89d9f2c4a3, a full build, TraitWorld fcf25c3. The logs end in `-f`.

| Rule | Program | The final head | Before |
|---|---|---|---|
| what a check notes of another member is answered (436) | `left3`, 3 ways | raises | `1.5` for good on the first head; `next` and `w352` raise |
| what reflection notes is answered (393) | `refl` | raises | `1.5` for good on `next`, `w352`, the first head |
| a failed member really checked again (435) | `asked again 30 20`, 9 processes | 0 wrong of 72 rounds | 7 of 8 on the first head (the recheck) |
| the same at a first use; a member that is right | `asked first`, `asked again … valid`, 9 each | 0 of 72; 0 of 72 | |
| tasks share members, in blocks (369) | `threads shared` 6 tasks, 8 processes; 3 tasks, 4 processes | 0 stop; 0 wrong of 15,026 and 6,470 blocks | the first head stops in every process |
| the same through functions; beside failing tasks | `threads func`, `threads refail` | 0 of 5,779; 0 of 2,072 | |
| a failed member asked again keeps nobody waiting (367) | `pass` 1, 2, 4 tasks | 2.8; 2.8; 2.8 to 3.4 ms a block | 2.8 to 5.2 ms on the first head |
| no such task; a task that makes passing first uses | `pass 0`, `pass -1` | 2.8; 2.9 ms | |
| another task's failure ends the block (366) | `known fold`, 2 gaps, `known func`, 6 processes each | 0 of 72,503; 0 of 22,880 | |
| the same at a first use | `first fail`, `first pass`, 3 gaps, 4 processes each | 0 of 54,772; 0 of 149,647; no error | |
| the same, a constant's code called or folded | `constcall func`, `block`, 2 gaps, 6 processes each | 0 of 16,366; 0 of 15,691 | |
| the ended block's instance is kept (364) | `natural`, `gcblocks`, `ocblocks` | 0 wrong; every process ends | |
| the instance's bit (365) | `bits` | as the rule | |
| a member declared after its failure (392, 390) | `late`; `recheck seq`, `par` | 7 each time (`late-full-f.log`); 0 wrong | refused for good on every build before |

- **Costs:** as the first head's, within the runs' spread, all four builds side by side (`endcost`, `c201`, `sticky`). Plain blocks: 42.57 to 42.65 G instructions, `next` 42.74 to 42.77. An ended block keeps 176 to 184 kB with one use and 292 to 301 kB with 40 statements.
- **Interrupts are as before** (391, 437): `intr` gives 16 to 231 wrong of about 2,800 uses in 3 processes, and the fourth ends early.
- **Gates** (`logs/gates-f.log`): n145, n146, n155, n156, n157, n158, n178, n179 pass; n155, n156, n157 and n178 in 10 of 10 runs. Each new gate was seen failing where it should (`logs/gates-old.log`, `logs/gates-c369.log`): n178 on the first head; n158 and n179 on `next`, `w352` and the first head; n157 on b5098d8b5d.
- **Gate n91 was changed.** It failed in the first run (`oracles-final/gates-n91-before.log`). It makes three notes by hand in three statements and expected them unanswered until its own drain; under the invariant the next statement's calls answer them. It now makes them in one call. Its order of events and its other assertions are the same, and it passes on `next`, `w352`, the first head and this one (`logs/n91-f.log`).
- **Oracles, the full matrix** (`oracles-final/`), each part a job of its own: no new FAIL.
  - PASS: mbuilds, sagc (4 files, 0 findings).
  - KNOWN rows only: corpus (189 of 206), gates (289; 192 passed, 1 failed), lib (309; 25 of 26 files), suites (E-373), base (304), scan (301, E-615), record (299, 308, T-207, T-208).
  - `summary-before-n91.md` holds all nine verdicts, gates with n91 failing. `summary.md` holds the gates alone, run again on the experiments head with n91 changed.

## 8. Findings

- **390** (cost, no wrong value). Code whose use was left to dispatch while a member had failed could stay dynamic after the member passed. **Fixed** with 392: the code's own instance is kept with the failed use, and ended.
- **391** (wrong value, every build, `next` too): after an interrupt inside inference, later blocks of the same task return a failed member's value. **Open, not touched here.** The cause is confirmed by the recheck: `reentrant_timing` stays raised. A trial patch is kept for its stage, `prog/interrupt-391.patch`: it restores the depth before the inference lock's release. On 4548bc5390 with it, 1 to 3 wrong uses of about 1,750 stay in 5 processes, and the sixth ends early (`logs/dev/p391.log`), so it is not the whole answer.
- **392** (a correct member refused for good; one task is enough). **Fixed** (§5).
- **393** (wrong value for good, one task; every build, `next` too): `Base.return_types(g, …)` infers `g` to a constant that rests on a failing member; `g` is then called with no compile between and returns the value. **Fixed** (§5); gate n158.
- **435, 436, 438, 439** (the recheck's): **fixed** (§5); 438 and 439 by reading only.
- **437** (a hang after an interrupt, the recheck's): **open, not touched here.** Single interrupts, then another task: it does not end in 3 of 8 processes on the working build of the final code, 5 of 8 on the first head, 7 of 8 on `w352`, 1 of 8 on `next`, whose other 7 return wrong values. After 300 interrupts: 8 of 8 on each (`logs/intr3.log`).
- **C-208** (deviation, memory): an ended block stays in memory for the session (§4). Proposal: take it out of the JIT's tables.
- **369**: **fixed** (§5); gate n157.

### Corrections to the README of w352

- *C-201, "its first module stays emitted in the JIT, unreached":* false. The JIT reaches it by the address of the freed CodeInstance (364). With the root it is unreached.
- *C-201, "failed any use, or waited for another task's":* now: a block is ended where any noted use failed since its inference began, by any task. Waiting alone no longer ends it. It is still over-eager: the failed use may be another block's.
- *"whichever drain failed it":* true of functions, whose edges tell; false of blocks beside another task (366), until this stage.
- *361, "no path reaches such code":* it was false. Code failed between a call's lookup and its first run was tested only after a wait. The final head tests it always (§5).

## 9. Rule choices (mine)

- **A member with a kept answer that is asked again is no check in progress:** its answer stands for every task but the one that asks. Finding 338 is unchanged.
- **A block is ended where any noted use failed since its inference began,** whichever task failed it.
- **The task about to run code answers what is unanswered,** whoever noted it. So a member's check can run on a task that does not use the member, as a compile's drain already did.
- **A use noted by reflection counts as any other:** `Base.return_types` can bring a check forward to the next call of a constant's code.
- **A membership that comes into force makes each failed member it declares unanswered again.**
- **An ended block's instance is kept for the session.**
- **An interrupt that cuts a check short leaves the member failed,** and its next use asks again.
