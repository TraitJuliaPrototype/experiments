# The Opus review of FT-A3 (a): P9, what a package's check pays for writing the record in every frame (indicative:
# one process per run, a compute node shared with others). `TableCore`'s check (21 entries), its time, the bytes it
# allocates and the bytes live after it (a check kept between calls keeps its code and the records with it).
#     julia -t1 --startup-file=no --project=../fta3a/env tablecore.jl <label>
using TraitWorld, TraitTables
const TW = TraitWorld
GC.gc(); GC.gc(); b0 = Base.gc_live_bytes()
st = @timed TW.check_fully_typed(TraitTables.TableCore; own = true)
GC.gc(); GC.gc(); b1 = Base.gc_live_bytes()
println("P9 ", ARGS[1], ": julia ", Base.GIT_VERSION_INFO.commit_short, " ", gethostname(), " load ",
        join(split(read("/proc/loadavg", String))[1:3], " "), " | check ", round(st.time; digits = 2), " s, gc ",
        round(st.gctime; digits = 2), " s, allocated ", round(st.bytes / 2^20; digits = 1), " MiB, live after - before ",
        round((b1 - b0) / 2^20; digits = 1), " MiB, fully typed ", isfullytyped(st.value))
