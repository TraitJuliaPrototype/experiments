# the corpus's rows in one session (../must-refuse/run.jl), as many as ROWS says (default 178), under the profiler: seconds per row, what the process holds
# after every tenth, and at the end where the time went (a flat profile by function, C's too).      ROWS=178 q.sh one_session.jl
using TraitWorld, Profile
const D = joinpath(@__DIR__, "../must-refuse"); const N = parse(Int, get(ENV, "ROWS", "178"))
fs = filter(endswith(".jl"), sort(readdir(joinpath(D, "rows"))))
ids = [Base.include(Module(), joinpath(D, "rows", f)).id for f in fs][1:N]
const B = TraitWorld.Bounds
chain(mi) = (n = 0; c = isdefined(mi, :cache) ? mi.cache : nothing; while c !== nothing; n += 1; c = isdefined(c, :next) ? c.next : nothing; end; n)
function holds_now()
    top = (0, nothing); tot = 0
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m); mi isa Core.MethodInstance || continue; k = chain(mi); tot += k; k > top[1] && (top = (k, mi)); end
    end
    string("worlds ", length(B.CACHE), ", lookups ", sum(length, values(B.LOOKUPS); init = 0), ", JRT ", length(B.JRT), ", code instances ", tot, ", the longest chain ", top[1], " of ", first(string(top[2]), 80),
           ", heap ", round(Base.gc_live_bytes() / 1e9; digits = 2), " GB, full collections ", Base.gc_num().full_sweep, ", collecting ", round(Base.gc_num().total_time / 1e9; digits = 1), " s")
end
# (a line of run.jl's, with the seconds since the last)
const T0 = Ref(time()); const T00 = time(); const K = Ref(0)
struct Tee <: IO end
rows_out = Pipe(); real = stdout
redirect_stdout(rows_out); 
rd = Threads.@spawn for l in eachline(rows_out)
    if occursin(r"^[A-Z][A-Za-z0-9-]* .* must (refuse|report|pass) ", l)
        t = time(); K[] += 1
        println(real, rpad(first(split(l)), 6), lpad(round(t - T0[]; digits = 1), 7), " s, ", lpad(round(t - T00; digits = 1), 7), "  ", occursin(" PASS ", l) ? "PASS" : "-"); T0[] = t
        flush(real)
    end
end
Profile.init(n = 5 * 10^8 ÷ 8, delay = 0.02); Profile.clear()
append!(empty!(ARGS), ids)
t = @elapsed @profile Base.include(Main, joinpath(D, "run.jl"))
redirect_stdout(real); close(rows_out.in); wait(rd)
println("== ", N, " rows in ", round(t; digits = 1), " s; entries checked again ", B.RECHECKED[]); println("== the process holds: ", holds_now())
buf = IOBuffer(); Profile.print(IOContext(buf, :displaysize => (10^6, 260)); format = :flat, sortedby = :overhead, C = true, mincount = 20)
ls = split(String(take!(buf)), '\n'); println("== by self time"); foreach(println, last(ls, 60))
buf = IOBuffer(); Profile.print(IOContext(buf, :displaysize => (10^6, 260)); format = :flat, sortedby = :count, C = true, mincount = 20)
ls = split(String(take!(buf)), '\n'); println("== by time with callees"); foreach(println, last(ls, 220))
