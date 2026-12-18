# The Opus review of FT-A3 (e) and (a): its probes (E-606)

The probes behind [the review](../../../writeup/reviews/2026-12-19-fta3a.md) of FT-A3's steps (e), the mode value, and
(a), the record of each inferred call in shadow (W-192, move 3), before their merge. By the reviewer (one Opus agent,
no further agent). Nothing here changes the stage's branches.

| What | Tree |
|---|---|
| julia under review | `fta3a` 61c6ba31b3 (`wt/fta3a-julia`, the stage's build, run as built) |
| the control | julia `next` fbf12a7546 (`julia-next`) |
| the library | TraitWorld `fta3a` a1892da (`wt/fta3a-tw`; a1892da changes a comment of f5dd4f1, on which the stage ran) |
| depots | `wt/fta3a-review-depot` (fta3a), `wt/fta3a-review-depot-next` (next); n75 reads the stage's `wt/fta3a-depot` behind this review's, never writing it |

## How to run

On a compute node, from the workspace root:

```
tools-local/onnode.sh -c 4 -m 32G -t 0:40:00 -- bash <this>/run.sh <label> probes threads image imgcount nest
tools-local/onnode.sh -c 4 -m 32G -t 0:50:00 -- bash <this>/run.sh <label> tablecore n75
tools-local/onnode.sh -c 4 -m 48G -t 1:00:00 -- bash <this>/run.sh <label> odecore
```

Each writes `logs/<probe>-<label>.log`; a preempted job is run again with a new label.

| Probe | Script | What it asks |
|---|---|---|
| P1 | `probes.jl` | does a plain session write a record (every code instance of the session counted before and after a plain workload); does a fully typed method's code carry one |
| P2 | `image.jl`, `RecPkg/` | a small package in a fully typed mode (warn): are its records written into its image, loaded intact (an instance whose trees are discarded included), alike with a record made again on demand; are their targets the code its instances' caches hold, valid, edges of the caller; is the memo "settled below" kept in the image |
| P2b | `imgcount.jl` | do the ports' images carry records (TraitWorld and `TableCore` loaded from their images) |
| P3 | `probes.jl` | a kept program's check of Base code (three entries): every record of the check's code, the constant frames' records its rows hold; their own objects' bytes (`Base.summarysize`, types, instances, code instances, methods, modules, symbols, functions and the check's state excluded), against the stage's packing model (16 bytes a row, 8 an argument type, 4 a target) and against the same instances' optimized code compressed (`jl_compress_ir`) |
| P7 | `probes.jl` | rule 12 per call: each row marked to be inlined, and whether the check's optimized code inlined the callee at that statement or left an `:invoke` of it |
| P4 | `probes.jl` | an error thrown mid-check (the verifier called in world 1): the register of the check in progress after it |
| P5 | `nest.jl` | a check started inside a check (by a generated function's generator) |
| P6 | `threads.jl` | the register read by a session's inference on another thread: program checks in a loop on thread 2; thread 1 infers fresh callers of a `@nospecializeinfer` method (a session widens its instance to `Any`, a closed build's rules keep the call's types) and of a function joining six result types; on fta3a and on next |
| P8 | `run.sh n75` | gate `n75_load_compiles` on julia `fta3a` 61c6ba31b3 |
| P9 | `tablecore.jl`, `odecore.jl` | a package's check with the record written in every frame against next: time, bytes allocated, bytes live after (the check is kept between calls); one process a run, alternating builds; indicative |

## Results (2026-12-19)

Compute nodes csp14c01, csp14c03, csp14c05 (QoS standby; loads 15 to 52 of 128, csp14c05 93 of 128); one thread but P6.

| Probe | Result | Log |
|---|---|---|
| P1 | the system image and a fresh session 77,689 code instances, 0 with a record; after a plain workload 79,382, 0; after a fully typed method's precompile 1 (that method's) | `logs/probes-r1.log` |
| P2 | 7 of 7 instances of `RecPkg` with a record, in the process that writes the image and in a fresh one that loads it (`f`, `big`: trees discarded, record kept); a record made again on demand alike with the image's for `f`, `cp`, `splatv`; every target code instance in its instance's cache, valid, an edge of the caller; the memo "settled below" loaded as written (`g` 1, `pick` 0) | `logs/image-r1.log`, `logs/image-r5.log` |
| P2b | TraitWorld and TraitTables loaded: 0 methods in a fully typed mode, 81,538 code instances, 0 with a record | `logs/imgcount-r3.log` |
| P3 | `prog`: 2,190 code instances, 2,190 records, and 1,448 constant frames' records held by their rows; 22,139 rows; **2,735,216 bytes, 123.5 a row**; the packing model 411,200; the code compressed 586,441: **records 4.66× the code**, the model 0.70×. `prog2`: 179 records (+106), 904 rows, 138,640 bytes (153.4 a row), model 17,444, code 20,294: 6.83×, model 0.86×. `w3` (`sprint(show, ::Tuple)`): 1,229 (+873), 11,543 rows, 1,457,912 bytes (126.3 a row), model 216,844, code 280,901: 5.19×, model 0.77× | `logs/probes-r1.log` |
| P7 | rows marked to be inlined: 40, 2, 20; inlined by the check's optimizer 40, 2, 20; an `:invoke` of the callee left 0; rows read at both 33, 0, 0 | `logs/probes-r1.log` |
| P4 | the verifier's `MethodError` propagated; the register `nothing` and the joins Julia's before and after (restored) | `logs/probes-r1.log` |
| P5 | not exercised: Julia refuses inference from a generator ("Entering inference from a generated function with an invalid world"), so a check cannot nest that way; the outer check's faults 2, as without | `logs/nest-r2.log` |
| P6 | alike on fta3a and next: alone, 0 instances of the `@nospecializeinfer` method at a call's types; beside the checks, 9 (of 20 callers' types): a session's inference on another thread follows the closed rules while a check runs. The six-type join gives the union of six either way (no difference shown by it) | `logs/threads-r2.log` (`threads-r1.log`: the join alone) |
| P8 | fails as on next: the same 8 compiles at the load | `logs/n75-r1.log` |
| P9 `TableCore` | next 11.92, 11.94, 12.00 s; fta3a 12.14, 12.22, 12.25 s; allocated 1,780.4 against 1,854.6 MiB (+4.2 %); live after the check 28.2 against 37.4 MiB (+9.2 MiB) | `logs/tablecore-r1.log` |
| P9 `ODECore` | next 70.68, 70.17 s; fta3a 71.27, 71.73 s; allocated 13,184 against 13,618 MiB (+3.3 %); live after the check 203.0 against 257.3 MiB (+54.3 MiB); node csp14c05 at load 93 of 128 | `logs/odecore-r4.log` |
