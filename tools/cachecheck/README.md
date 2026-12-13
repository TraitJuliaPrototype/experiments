# cachecheck: dispatch cache entries that answer a method dispatch no longer selects

The pattern (compiler C-186; [the review of the load cut](../../../writeup/reviews/2026-12-13-activation-load-cut.md)
§5.4, R11): a membership makes a method at the member's own type apply under a signature that names the set. A cache entry
at the set (made by a call compiled without specializing, `gn(@nospecialize(x::RXn))`) kept answering the set's method
after the type joined the set with a method of its own.

`cachecheck.jl` walks Julia's method cache (`Core.methodtable.cache`). For each live entry it asks the methods matching the
entry's signature in the latest world, most specific first. An entry is stale where the first is not the entry's method
and no guard signature of the entry excludes the meeting.

    include("cachecheck.jl"); cachecheck()   # -> (entries = n, stale = k), and a line per stale entry

The check asks with the lookup's fast stop off (`jl_set_dispatch_fast_stop`, on builds that have it): a method whose fast
path is left set wrongly would otherwise answer for itself in the check's own lookup.

`run.sh <label> [julia tree]` (on a compute node) runs it at the end of R11 (as an image and in a session), of the
library loaded late after E-515's plain work, and of the ODE port's load after the library and a solve.

| Date | Build | Where | Entries | Stale |
|---|---|---|---|---|
| 2026-12-13 | julia `next` 295757faa7 (`logs/cachecheck-heads2.txt`) | R11 as an image / in a session | 3,207 / 3,225 | 1 / 1 (R11's `Tuple{gn, RXn}`) |
| | | the library loaded late after E-515's work | 3,606 | 0 |
| | | the ODE program, then TraitTables and TraitCSV loaded | 3,373 | 0 |
| 2026-12-13 | julia `ftl-load` 8bff51f9dd (the fix of C-186; `logs/cachecheck-b5.txt`) | R11 as an image / in a session | 3,204 / 3,206 | 0 / 0 |
| | | the library loaded late after E-515's work | 3,608 | 0 |
| | | the ODE program, then TraitTables and TraitCSV loaded | 3,372 | 0 |

No instance of the pattern beyond R11 in these sessions. A gate or corpus row that loads packages after calls compiled
without specializing at a set is where it would show.
