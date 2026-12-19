# FT-A3 (b), E-601: the reports users see, before and after reader 12 moves onto the record: `fully_typed`'s output
# (sites, root causes, the result's cause, the calls a session leaves to run time, pirates, "no method") and
# `verify_main`'s, on a few programs of the library's tests and E-596's two session programs (RT12, RT12b).
#     julia --startup-file=no --project=<the library> reports.jl > logs/reports-<label>.log
using TraitWorld
say(xs...) = (println(xs...); flush(stdout))
say("# E-601 reports: julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ",
    readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`), ", node ", gethostname())

struct Holder
    data::AbstractVector
end
sink(x) = x
total(h::Holder) = sum(sink, h.data)
nested(h::Holder) = deeper(h)
deeper(h::Holder) = first(h.data) + 1
getdata(h::Holder) = h.data
pick(v::Vector{Any}, b::Bool) = (x = b ? v[1] : 2.0; x + 1)          # a variable joined from paths of different types
viaglobal() = GV[] + 1
const GV = Ref{Any}(1)
@trait Lengthy begin
    llen(x::Lengthy)::Int
end
struct Rope; n::Int; end
llen(r::Rope) = r.n
@implement Lengthy Rope
eany(xs::Vector{Any}) = llen(xs[1])
let q = quote
        module PirOwner
        pf(x) = 0
        end
        module PirOther
        import ..PirOwner
        PirOwner.pf(x::Int) = 1
        end
    end
    Core.eval(Main, Expr(:toplevel, q.args...))
end
usespf(x::Int) = Main.PirOwner.pf(x)
nomethod_int(x::Int) = x + "a"

const RT12 = raw"""
module RT12
using TraitWorld
@trait_module
export g
struct Holder; data::AbstractVector; end
g(x::Int) = x + 1
g(x::Float64) = x + 2.0
hidden(x::Int) = x + 1
hidden(x::Float64) = x + 2.0
@noinline mk(b::Bool) = Holder(b ? [1, 2] : [1.0, 2.0])
const TABLE = Any[1, 2.0]
function main(args::Vector{String})
    v = Any[1, 2.0]
    s = 0.0
    for x in v
        s += g(x)
        s += abs(x)
    end
    h = mk(isempty(args))
    s += sum(h.data)
    s += hidden(TABLE[1])
    return s
end
end
"""
const RT12b = raw"""
module RT12b
using TraitWorld
@trait_module
g(x::Int) = x + 1
g(x::Float64) = x + 2.0
function main(args::Vector{String})
    v = Any[1, 2.0, "x"]
    s = 0.0
    for x in v
        x isa String && continue
        s += g(x)
    end
    return s
end
end
"""
include_string(Main, RT12); include_string(Main, RT12b)

function show_report(name, f, T)
    say("\n== fully_typed(", name, ")")
    r = Base.invokelatest(fully_typed, f, T)
    say(sprint(show, MIME"text/plain"(), r))
    say("-- isfullytyped: ", isfullytyped(r), ", in a session: ", isfullytyped(r; session = true), "; sites ",
        length(r.sites), ", session sites ", length(r.session_sites), ", pirates ", length(r.pirates), ", nomethods ",
        length(r.nomethods), ", complete ", r.complete)
    for (what, xs) in (("site", r.sites), ("session site", r.session_sites))
        for s in xs
            say("   ", what, " ", s.kind, " ", s.file, ":", s.line, " ", s.call, " | ", join(s.cause, " <- "))
        end
    end
    isempty(r.result_cause) || say("   result ", r.result, ": ", join(r.result_cause, " <- "))
end
for (name, f, T) in (("total", total, (Holder,)), ("nested", nested, (Holder,)), ("getdata", getdata, (Holder,)),
                     ("pick", pick, (Vector{Any}, Bool)), ("viaglobal", viaglobal, ()), ("eany", eany, (Vector{Any},)),
                     ("usespf", usespf, (Int,)), ("nomethod_int", nomethod_int, (Int,)),
                     ("RT12.main", Main.RT12.main, (Vector{String},)), ("RT12b.main", Main.RT12b.main, (Vector{String},)))
    try
        show_report(name, f, T)
    catch e
        say("  raised: ", first(sprint(showerror, e), 400))
    end
end

@trait Shape2 begin
    area2(s::Shape2)::Float64
end
struct Circ; r::Float64; end
struct Sq; a::Float64; end
area2(c::Circ) = 3.0 * c.r^2
area2(s::Sq) = s.a^2
@implement Shape2 Circ
@implement Shape2 Sq
total2(xs::Vector{Shape2}) = (s = 0.0; for x in xs; s += area2(x); end; s)
applyf(f::Callable{Tuple{Float64}, Float64}, x::Float64) = f(x)
double(x::Float64) = 2x
main1(n::Int) = total2(Shape2[Circ(1.0), Sq(Float64(n))]) + applyf(double, Float64(n))
sloppy(v::Vector{Any}) = sum(v)
scaled2(s::Shape2, k::Float64) = k * area2(s)
wrapsum(xs::Vector{Shape2}) = (s = 0.0; for x in xs; s += scaled2(compiled_for(x), 2.0)::Float64; end; s)
for (name, f, T) in (("main1", main1, (Int,)), ("sloppy", sloppy, (Vector{Any},)), ("wrapsum", wrapsum, (Vector{Shape2},)),
                     ("usespf", usespf, (Int,)))
    say("\n== verify_main(", name, ")")
    try
        r = Base.invokelatest(verify_main, f, T)
        say(sprint(show, MIME"text/plain"(), r))
        say("-- targets: ", join(sort(string.(r.targets)), "; "))
        say("-- entrypoints: ", join(sort(string.(r.entrypoints)), "; "))
    catch e
        say("  raised: ", first(sprint(showerror, e), 400))
    end
end
