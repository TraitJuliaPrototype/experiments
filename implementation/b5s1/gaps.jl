# entries that pass the check and read or write values of no known type inside Julia's code
module Gaps
using TraitWorld
@warn_not_fully_typed @trait_module
export ctl_ok, anyabs, printany, stringany, sortany, eqany, hashany, joinany, dictany, sumany, caught, caughtshow, syncs, spawns, timers, final, logs, parses, reprs, files, sortby, dates, regex, showself, fmt, dyncat, kwany, tasklocal, lockit, broadcastany, runcmd
struct P; x::Int; y::Any; end
ctl_ok(x::Int)::Int = x + 1
anyabs(x::Int)::Int = length(map(abs, Any[x]))
printany(x::Int)::Nothing = println(stdout, Any[x, "a"])
stringany(x::Int)::String = string(Any[x, "a"])
sortany(x::Int)::Int = length(sort(Any[x, 1]))
eqany(x::Int)::Bool = isequal(Any[x], Any[1])
hashany(x::Int)::UInt = hash(Any[x])
joinany(x::Int)::String = join(Any[x, "b"], ",")
dictany(x::Int)::Int = length(Dict{Any,Any}(x => 1, "a" => 2))
sumany(x::Int)::Int = length(string(sum(Real[x, 1.5])))
function caught(s::String)::Int
    try return parse(Int, s) catch; return -1 end
end
function caughtshow(s::String)::String
    try return string(parse(Int, s)) catch e; return sprint(showerror, e) end
end
syncs(x::Int)::Int = (@sync begin end; x)
spawns(x::Int)::Int = (t = Threads.@spawn 1 + 1; wait(t); x)
timers(x::Int)::Int = (sleep(0.0); x)
final(x::Int)::Int = (r = Ref(x); finalizer(identity, r); x)
logs(x::Int)::Int = (@info "x" x; x)
parses(s::String)::Float64 = parse(Float64, s)
reprs(x::Float64)::String = repr(x)
files(p::String)::Vector{String} = readlines(p)
sortby(v::Vector{String})::Vector{String} = sort(v; by = length)
dates(x::Int)::String = string(1 // x, " ", big(x))
regex(s::String)::Bool = occursin(r"a+", s)
showself(x::Int)::String = string(P(x, "q"))
fmt(x::Float64)::String = string(round(x; digits = 2))
dyncat(x::Int)::Int = length(vcat(Any[x], [1.0]))
kwany(x::Int)::String = sprint(show, x; context = :compact => true)
tasklocal(x::Int)::Int = (task_local_storage(:a, x); x)
lockit(x::Int)::Int = (l = ReentrantLock(); lock(l); unlock(l); x)
broadcastany(x::Int)::Int = length(Any[x] .== 1)
runcmd(x::Int)::Int = (run(`true`); x)
end
