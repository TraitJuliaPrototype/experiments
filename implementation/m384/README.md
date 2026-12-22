# m384: the instances' list an image keeps has the layout insertion relies on (finding 384)

- **Build:** julia `m384` 91711cfeda, off `next` 4d0484c6b0 (`src/staticdata.c` only); TraitWorld fcf25c3. Baselines: `next` 4d0484c6b0; plain Julia v1.13.2 (`julia-vanilla` 45b6d15e34) for the trimmed build.
- **State:** built, gate n160, not reviewed, not merged.

## The rule

A method keeps its instances in a list and an index (`Method.specializations`, `speckeyset`). Insertion (`gf.c`, `jl_specializations_get_linfo_`) relies on this layout:

- the instances whose type has a **hash** are at the front, and the index names exactly them;
- those whose type has **none** are at the back, not in the index, found by a scan from the back to the first empty place;
- at least one empty place is between the two.

**Which types have no hash:** a `Union` directly among the arguments, or inside a tuple type among them (`Tuple{typeof(f), Union{Int8,Int16}}`; `jltypes.c`, `typekey_hash`). Finding 384 named types with free variables; on their own they do have a hash (probed: `Tuple{typeof(f),Vector{T},T} where T<:Integer`). So the case is ordinary: a call with a value that may be `nothing` inside a tuple is enough.

An image leaves out a method's instances at the library's stand-ins (traits §14.1); a trimmed image leaves out every instance it does not reach. Both used `jl_prune_idset`, which writes the list full, with every instance in the index.

## What went wrong on `next`

1. **An instance is lost.** The next instance with no hash finds no empty place: it takes the first instance's place, and the others move from under the index.
2. **A wrong value.** A caller in the image rests on the lost instance. When the callee is defined again, the walk over the list does not reach it, and the caller keeps the old value.
3. **A segmentation fault** when the index next grows and reads `nothing` as an instance.
4. **The image cannot be written (finding 400, new).** Where no instance of the method has a hash, its index is Julia's shared empty memory, which the queue of a package's image does not hold. The pruning then wrote before the queue's first element. The writing process ends with `double free or corruption` or `free(): invalid pointer`, and hangs in its own signal handler until it is killed.

## The fix

`jl_prune_method_specializations` builds the list itself: the hashed at the front and indexed, one empty place, the rest at the back. It uses the same test as insertion (`speccache_hash` on the unwrapped type). It never replaces the two shared objects (the empty list, the empty memory) in the queue. About 65 lines of C with comments.

- **One empty place is enough** (read in `gf.c`, for a hole at each end and in the middle; run with assertions on, below). The proposal had two.
- **`jl_prune_idset` stays for a module's bindings,** where it is right as it stands (read in `module.c`): every binding is in the index, and insertion takes the first place after the last binding and grows a full list. A module with a binding never has the shared empty memory for its index.

## Before and after

| probe | `next` (`logs/probes-next.log`, `cores-next.log`, `n160-next.log`) | the fix (`logs/probes-fix.log`, `cores-fix.log`, `n160-fix.log`) |
|---|---|---|
| `table.jl`: 8 shapes of a pruned list as loaded, then 80 insertions of both kinds each | 6 of 8 wrong as loaded; instances lost, places named twice; then a segmentation fault | all right, nothing lost |
| `crash.jl`: 16 to 32 kept instances, one with no hash, 16 with one | segmentation fault in `speccache_hash` at the second method | no crash |
| `stale.jl`: a callee defined again | `caller(1) = 1`, **wrong** | 2 |
| `nohash.jl`: only instances with no hash | the writing process hangs (killed at 90 s) | right |
| `second.jl`: a second image on the first | 24 faulty lists after each load | 0, 0 |
| `library.jl`: a fully typed package as a user writes it | 6 faulty lists; `total([1,2]) = 3`, **wrong** (100 expected) | 0; 100 |
| `library2.jl`: the same, a constructor taking `Tuple{Union{Int,Nothing},Int}` | **the package's precompile hangs** (killed) | right |
| controls (the type is no stand-in) | right | right |

The walk over every method (`layout.jl`), the cores' images written by a process that checked them; faulty lists after the load, and after one more instance per method:

| | `next` | the fix |
|---|---|---|
| `ODECore`, the library as users get it | 163, 129 | 0, 0 |
| `ODECore`, the bounds engine compiled in | 218, 162 | 0, 0 |
| `TableCore`, as users get it | 12, 10 | 0, 0 |
| `TableCore`, the engine compiled in | 15, 11 | 0, 0 |
| written with no check, as users get it | 0 | 0 |
| written with no check, the engine compiled in | 3 (TraitWorld's own image) | 0 |

- `walk` also looks up every instance at its own type: with the fix each is found, so the hashes hold across a load. No index is rebuilt at a load; the runtime asserts that a type's hash is the stored one (`staticdata.c`).
- **With assertions on** (`logs/probes-fix-debug.log`, `trimmed-fix-debug.log`: `make julia-cli-debug julia-src-debug`, and the release build's `sys-o.a` linked against the debug libraries as `sys-debug.so`, removed since): the plain packages' probes and the trimmed build pass. The two library probes stop earlier, at another assertion (finding 402).

## Plain trimmed builds

`trimmed.jl`, a program without the library, on plain Julia v1.13.2 (`logs/trimmed-vanilla.log`) and on `next` (`trimmed-next.log`):

- **The defect reaches them:** the binary's list of `nohash` is full (`nn`), with both instances in the index. With the fix it is `.nn` and not indexed (`trimmed-fix.log`).
- **No failure was seen.** A trimmed program would have to make another instance of such a method at run time.
- **Reasoned, not seen to fail:** there the queue does hold the shared empty memory, and the pruning puts the method's index in its place. In the program's binary the shared empty memory is right all the same: a later method with no kept instance puts it back (read from the code and the lists printed).
- The binary's size: 3,915,336 bytes on `next`, 3,911,952 with the fix.

## Images with no check

- **By the code:** the changed function runs only for a method with an instance at a stand-in, or under `--trim`.
- **Bytes** (`logs/same.log`, both runtimes on `next`'s system image): an image's `.so` is not reproducible, one runtime against itself included, so bytes prove nothing. The `.ji` sizes are equal. The `.so` sizes: `ODECore` 3,896,312 and 3,888,896 by `next` twice, 3,889,216 by the fix; `TraitWorld` 10,098,232 and 10,092,600, and 10,099,416.
- **Load** (`logs/loads.log`, in turn on one node, medians of 7): `TraitWorld` 172.0 and 164.6 ms, `ODECore` (checked) 629.2 and 616.2 ms, `next` and the fix.

## What else changes these lists, or leaves something out of an image

Read in `staticdata.c`, not probed unless said:

| where | verdict |
|---|---|
| a single instance, no list | the field becomes Julia's empty list: right (probed: `single`) |
| no survivor | a list of one empty place, right for insertion (probed: `none`). `next` wrote Julia's empty list |
| the queue's replaced entries | the sizes are recorded after the replacement; the collector is off for the whole write: right |
| instances inserted at a load | by the same insertion code: right on a right list, and a second corruption on a wrong one |
| type caches (hashed, linear) | rebuilt by Julia's own insertion; compacted with empty places at the end: right |
| backedges of instances, type names, method tables, bindings | compacted lists without an index: right |
| the global roots | rebuilt by Julia's own insertion: right |
| a method table's contents, dispatch caches | replaced by the empty ones a new table starts with: right |
| a system image with stand-ins, no `--trim` | keeps its instances at stand-ins: no layout problem; not probed |

No other structure was found that breaks its insertion's invariant.

## The oracles

The full matrix on 91711cfeda and TraitWorld fcf25c3 (`oracles-full/summary.md`; the experiments tree had uncommitted logs of this stage): **no FAIL.**

- PASS: the four trimmed builds (0 errors, outputs and PNGs equal), the static check of GC roots (0 findings).
- KNOWN: the corpus (189 of 206, 17 known), the gates (180 of 181, `n75` as open issue 289; n160 among them), the library (309), the suites (E-373), Base's files (304), the scan (301, E-615), the record (299, 308, T-207, T-208).

`--quick` was not run apart: the full matrix ran on the only commit and holds it.

## Findings

| ID | finding | state |
|---|---|---|
| 384 | an image written after a check holds instance lists that a later inference corrupts: with the library as users get it, a wrong value (`library.jl`) and lists of the shape that crashes; a crash with a plain package (`crash.jl`) | fixed on `m384` |
| 400 | a package cannot be precompiled: a method whose instances all have a `Union` among the arguments, one of them at a stand-in, makes the write overwrite memory and hang (`library2.jl`) | fixed on `m384` |
| 401 | plain Julia v1.13.2 writes the same wrong lists under `--trim`; no failure seen. For upstream | fixed on `m384`; not reported |
| 402 | a debug runtime stops while TraitWorld is precompiled: `subtype.c`, `ijl_subtype_env`, the quick answer and the full one differ (`logs/probes-fix-debug.log`). A release build takes the quick answer. `subtype.c` is `next`'s; whether the quick answer is the wrong one was not checked | open, not looked into |
| 403 | the image of a package checked by the present check loads slower: `ODECore` about 620 ms for 230, `TableCore` 88 for 14 (`logs/cores-fix.log`); not so with the engine (`ODECore`, one load each: 236 and 236 ms) | open, not looked into; the same on `next` |

## Rule choices

None that changes what users see.

## How to run

Each script names its command at its top: `probes.sh`, `cores.sh`, `trimmed.sh`, `gate.sh`, `same.sh`, `loads.sh`. The gate is `../gates/n160_pruned_instances_layout.jl`; it runs the programs here. E-750: the probes; E-751: the cores; E-752: the trimmed build; E-753: size and load.
