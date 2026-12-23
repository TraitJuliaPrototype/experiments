# w352b-review: the recheck of stage w352b (findings 364 to 367) and of its merge candidate

The review: design repository, `writeup/reviews/2026-12-22-w352b.md`. The runs are of 2026-12-22, those of `final` of 2026-12-23, on compute nodes shared with other jobs (each log's header gives the node and the load), library TraitWorld fcf25c3.

## Builds

| Label in the logs | Tree | Commit |
|---|---|---|
| `next` | `julia-next` | `next` before the stage's merge |
| `w352` | `wt/w352-julia` | 21ea90d40f |
| `fix` | `wt/w352b-julia` | a842dc7181, the stage |
| `cand` | `wt/w352c-julia` | b5098d8b5d, the first candidate |
| `cand2` | `wt/w352c-julia` | the text of 4548bc5390 (`logs/cand2-working-tree.patch` on b5098d8b5d is the same diff; measured before it was committed) |
| `final` | `wt/w352c-julia` | 89d9f2c4a3, the final head (2026-12-23) |
| `vanilla` | `julia-vanilla` | plain v1.13.2 |
| `r` | `wt/w352r-julia` | a842dc7181 with `prog/probe-build.patch` |

The logs `gates-cand2b.log` and `gates-cand2c.log` ran on the library file of 23:21:44, built as 4548bc5390 was committed. The tree then also held an uncommitted reordering in `jl_type_infer_policy` (391's), which that file may hold.

The probe build's switches: `W352R_ASK=1` (an ask that notes a member is a check in progress until a full drain: 435 and 436), `W352R_DROP=1` (an ended block's source dropped). Its remedies for interrupts (437, 391) are always on. `jl_w352r_state` reads the counts, `jl_w352r_drop` ends the code left to dispatch at a failure.

## How to run

- `tools-local/onnode.sh -c 16 -- env K=2 TH=3 BUILDS="next fix" bash <this directory>/probe.sh <log> <program> [args]`. Programs are looked up here, then in `../w352-review/prog`.
- `gates.sh <label> <tree> <gate> …` runs w352b's gates from an export in `wt/w352r-depot/w352b-export` (`git archive w352b implementation/{gates,src,w352,w352-review,w336-review,w336b,w194,m305}` and the files of `implementation/`), and the two gates here.
- `new1.sh` to `new22.sh`: the batches as they ran.

## Experiments

| ID | Question | Programs | Logs | Outcome |
|---|---|---|---|---|
| E-785 | Does a check at dispatch answer every note its inference made? | `left.jl`, `left2.jl`, `left3.jl` | `left`, `askfix-*` | No (436): in code inferred to a constant the failing use gives `1.5`, for good, on `fix`, `cand`, `cand2`; `next`, `w352` raise; `r` with the fix raises |
| E-786 | What keeps a member failed after its declaration? | `stay.jl` | `stay` | 392 located: the check reads code left to dispatch at the failure. Wrong on `next`, `w352`, `fix`, `cand`; right on `cand2` |
| E-787 | Does another task run code of a failed member asked again? | `asked.jl` | `asked`, `asked-valid`, `askfix-*` | Yes on `fix` (7 of 8) and `cand` (16 of 16) (435); 0 on `next`, `w352`, `cand2`, and on `r` with the fix |
| E-788 | Are the counts right after interrupts? | `intr2.jl`, `intr3.jl` | `intr3`, `intr3-r`, `intr3-r2` | No, on every build (437). `intr2` is void: it left interrupts outside its `try` |
| E-789 | The programs of 364 to 367 on the fix and the candidate; the memory of an ended block; 392 at one remove | `../w352-review/prog`, `first.jl`, `endcost.jl`, `dep.jl` | `natural`, `gcblocks`, `bits`, `pass`, `known`, `threads`, `shared`, `shared-err`, `cand-*`, `cand2-*`, `endcost`, `dep` | 364 to 367 fixed; 369 stops `cand`, not `cand2`; 170 to 291 kB a block, the source is no part of it that matters |
| E-810 | Does a task that waits for the queue ever wait for ever? | `hang.jl`, `conc.jl`, `lease.jl`, `hanggdb.sh`, `leasegdb.sh` | `hang`, `hang-r`, `hang24`, `hang24-nor`, `hang-gdb`, `conc`, `lease`, `lease-gdb` | Not in the stage's wait. With reflection on 8 threads plain Julia's own deadlock (461); the library's unlocked records raise (460) |
| E-811 | A check that waits for another task's compile | `chkwait.jl` | `chkwait` | Hangs on every build at a first use; a process that ends by signal 15 there is a hang, since its watchdog waits too |
| E-812 | What does a check leave on a task that did not ask for it? | `surface.jl` | `surface` | Nothing but its time |
| E-813 | The cost for plain code; does it starve beside tasks that make notes? | `ccost.jl`, `starve.jl` | `ccost`, `starve` | As `next`; no |
| E-814 | 393 by other ways to reflect and to run | `refl2.jl` | `refl2`, `refl-final` | 0 of 128 wrong on `final`, 38 on `next` and `fix` |

## Gates

| Gate | `next` | `w352` | `fix` | `cand` | `cand2` | `r`, `W352R_ASK=1` |
|---|---|---|---|---|---|---|
| `gates/n178_check_answers_its_notes.jl` (435, 436; three threads) | pass | pass | FAIL | FAIL | FAIL (part a, 436) | pass |
| `gates/n179_declared_after_a_failure.jl` (392) | FAIL | FAIL | FAIL | FAIL | pass | FAIL |

- **On `cand2`** these also pass: n24 n70 n92 n92b n98 n122 n139 n140 n142 n143 n144 n145 n146 n155 n156.
- **On `r`** with `W352R_ASK=1`: n24 n70 n84 n90 n91 n92 n92b n98 n122 n130 n136 n137 n139 n140 n142 n143 n145 n146 n155 n156 (`gates-r.log`).
- **Failures in the logs that are no verdict:**
  - n144 on node csp14c08: its child has no HOME and the node cannot name the user's home directory. It passes on csp14c07 (`gates-cand2b.log`).
  - n142 on `cand`, and n70, n122, n139 in `gates-cand2.log`: the export lacked files. They pass once it has them (`gates-cand2.log` for n142, `gates-cand2b.log`, `gates-cand2c.log`).
  - n178 in `new6.out`: an earlier text of the gate, void.
- `bits.log` and `pass.log` are cut to a few lines per run. The verdict of the first is n146's; the medians are in `pass-r.log` and `askfix-*.log`.
- `gates-final-void.log` and the gates in `new18.out` are void for n91 (its old text) and n158 (not in the export then). `gates-final.log` holds the run on the export of 089f4247.
- `new14.out` holds first texts of `surface`, `refl2`, `starve` and `hang` in which every case shared one member type, so its first failure settled the rest: void for those programs. `hang.log` and `hang24.log` are of a text in which a task ended at an error of 460; `hang-r.log` is of the present text.
