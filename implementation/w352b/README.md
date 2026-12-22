# w352b: what the review of stage w352 found, fixed (findings 364 to 367; E-740 to E-747)

The review ([`../w352-review/`](../w352-review/README.md); `writeup/reviews/2026-12-22-w352.md`) held `w352` back: the way a top-level block is inferred again corrupted memory (364), the narrowed cache entry marked its instance wrongly (365), a block still returned a failed member's value beside another task (366), and blocks stalled or hung beside tasks that call a failed member (367). This stage fixes the four, so that `w352` and `w352b` merge together. Written while the design documents are paused (`CLAUDE.md`): the findings and rule choices are in §8 and §9.

- **The fix:** julia `w352b` a842dc7181 off `w352` 21ea90d40f; `src/gf.c`, `src/toplevel.c`. TraitWorld unchanged (fcf25c3, read from `wt/w352b-tw`).
- **Status:** built and checked; stopped before the merge, for the review.
- **Not here:** 368 (its gate n147 stays with the review) and 369, whose rate this stage raises and whose fix is tested but not applied (§5).

## How to run

From the workspace root, `source env.sh`, on a compute node:

    tools-local/onnode.sh -c 16 -m 90G -t 3:00:00 -- bash <this>/all.sh p364 p365 p366 p367 first recheck intr c201 cost sticky paths

- `all.sh <part> …` runs the tables below through `probes.sh` (one program over builds, K processes each; its header says how). `BUILDS` names the builds: `next` 4d0484c6b0 (`julia-next`), `w352` 21ea90d40f (`wt/w352-julia`), `fix` (`wt/w352b-julia`). The logs' headers print the commit stamped in each build. For `w352` they say 4d0484c6b0: it was built from the edited tree before its commit. Its sources are older than its library and the tree is clean at 21ea90d40f, so the code is the commit's. A `*` is an untracked build log in the tree.
- The programs: the review's (`../w352-review/prog/`), and here `prog/`: `endcost`, `c201`, `ocblocks` (E-740), `first` (E-741), `recheck` (E-742), `intr` (E-743).
- `gates.sh`: the four gates on three builds, then n155 and n156 ten times (E-746).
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
  - *Exceptions:* the hook's own throw is caught as before. A throw elsewhere (an interrupt at a lock's release) keeps the check it cut short as failed, which dispatch asks again, puts back the notes not answered, and lowers the count.
  - *The queue's test without a lock* (`member_queue_active`) reads the list, then the count, against a writer that raises the count and then empties the list. The order holds by acquire and release on the list's pointer; its length is a plain read, exact on x86, argued no further for ARM.
- **367: a member with a kept answer that is asked again is no check in progress.** The answer stays "failed" meanwhile, and nobody waits.
  - *The task that asks* sees its own pair in progress (`member_state_get`): the library may really check the member again (a declaration made since), and that check's inference uses its member as a first check's does.
  - *It leaves the method cache alone:* a failed member has no entry there (the cache invariant), so the walk and the drop of the leaf cache at each failed call are gone.
  - *It drains only the notes at its own pair.* Before, it took every task's notes in the middle of their inference.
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

## 5. Finding 369: this stage raises its rate

- **What happens:** a task's inference looks up code that another task's drain then ends; its range becomes empty and inference asserts (`update_valid_age!`). Inference stops with an internal error, the block runs from its consumed source, and raises `TypeError: non-boolean (Bool) used in boolean context`. It is a wrong error, no wrong value, in every run seen.
- **The rate:** `threads shared` with 3 tasks: `next` stops in 3 of 8 processes, `w352` with the root in 2 of 8, this branch in 6 of 6 (`logs/dev/shared-old.log`, build 01b1c7ffc1) and 8 of 8 (`logs/threads.log`, `logs/m384.log`). In `first` it is 4 blocks of about 58,000 (`logs/first.log`).
- **Why more often** (a reading): the tasks no longer stall each other, so more inference overlaps.
- **The fix, tested and not applied,** since 369 was set outside this stage: `prog/ended-edge-369.patch` (one line in `Compiler/src/inferencestate.jl`; needs a full build). An edge that was ended leaves the frame's range alone; the frame's code is ended with it by its edges. On a842dc7181 with the patch (`logs/dev/p369.log`, whose header names the commit without the patch): `shared` 16 of 16 processes run to the end, 0 wrong of about 24,500 blocks, at 3 and 6 tasks; `first fail` 0 wrong of 18,385, no error.
- **Recommendation:** merge the patch with this stage, or as the next one, with its own review.

## 6. With stage m384 in the build

`next` has moved to 91711cfeda (m384, `src/staticdata.c` alone), which this branch does not hold. A scratch build of a842dc7181 with that one file changed, not committed, ran beside the fix (`logs/m384.log`; both headers print a842dc7181): `recheck`, `bits warm`, `intr`, `natural`, `first fail` and `threads shared` give the same kinds of answer on both. No probe here is found to depend on m384. 392 shows with m384 too, so it is not finding 384. The gates and the oracles were not run on that build; they are due on the merge.

## 7. Gates and oracles (E-746, E-747)

| Gate | `next` | `w352` | the fix |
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

## 8. Findings

- **390** (cost, no wrong value; seen, its cause a reading). Code inferred while a failed member is asked again, whose use was left to dispatch, can miss the invalidation when the member passes at that moment on another task. It stays dynamic (`return_types` says `Any`), its values are right. Seen in `recheck par`, in one round of 40 in 2 of 11 processes (`logs/recheck.log`, `logs/m384.log`).
- **391** (wrong value, on every build, `next` too; the cause is a reading). After an interrupt inside inference, later blocks of the same task return a failed member's value: 9 to 179 of about 2,500 uses on the fix, 24 to 328 on `next`, 41 to 67 on `w352` (`logs/intr.log`, `logs/intr-exit.log`, `logs/m384.log`). Reading: the throw leaves `reentrant_timing` raised, so the task's later inferences are not outermost and no drain follows. It ends by itself: after the interrupts 0 wrong. Proposal: restore the counter on the exception's way out.
- **392** (a wrong error; not located). A member used by several tasks before its `@implement` can stay failed after the declaration (`ImplementError`), in `recheck par`: on `w352` and on `w352` with the root in 2 of 6 processes each (`logs/dev/recheck-old.log`), on the fix with 369's patch in 1 of 8 (`logs/dev/p369.log`), on the fix with m384 in 1 of 8 (`logs/m384.log`). The fix as committed did not show it in 11 processes (`logs/recheck.log`, `logs/m384.log`), 4 of which stopped earlier by 369; nothing here fixes it. On `next` the program stops by 369 first. Reading: the library's check reads code that another task inferred while the member was failed.
- **C-208** (deviation, memory): an ended block stays in memory for the session (§4). Proposal: take it out of the JIT's tables.
- **369**: its rate is raised here; a tested fix (§5).

### Corrections to the README of w352

- *C-201, "its first module stays emitted in the JIT, unreached":* false. The JIT reaches it by the address of the freed CodeInstance (364). With the root it is unreached.
- *C-201, "failed any use, or waited for another task's":* now: a block is ended where any noted use failed since its inference began, by any task. Waiting alone no longer ends it. It is still over-eager: the failed use may be another block's.
- *"whichever drain failed it":* true of functions, whose edges tell; false of blocks beside another task (366), until this stage.
- *361, "no path reaches such code":* a narrow window stays (reasoned, not seen). `jl_fptr_wait_for_compiled` and `jl_fptr_const_return` test for ended code only after a wait, so code failed between the lookup and its first run would run. `threads func`: 0 wrong of 5,234.

## 9. Rule choices (mine)

- **A member with a kept answer that is asked again is no check in progress:** its answer stands for every task but the one that asks. Finding 338 is unchanged.
- **A block is ended where any noted use failed since its inference began,** whichever task failed it.
- **A check at dispatch answers only the notes at its own pair;** other notes wait for the drain of the inference that made them.
- **An ended block's instance is kept for the session.**
- **An interrupt that cuts a check short leaves the member failed,** and its next use asks again.
