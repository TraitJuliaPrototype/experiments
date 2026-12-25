# turnabout.jl: several programs of one session, each asked for again after the others: the time, and whether the question was asked again from nothing
# because code that is kept hid a recursion (`_hidden_recursion`)
const FIRST = true
include(joinpath(@__DIR__, "session.jl"))
const programs = Any["target" => M1, "second" => M2]
for a in ("hello", "table", "plot", "csvdf", "report", "ode")
    try
        m = Module(Symbol(a)); Core.eval(m, :(include(x) = Base.include($m, x)))
        redirect_stdout(() -> Base.include(m, joinpath(@__DIR__, "..", "w135", "apps", a * ".jl")), devnull)
        push!(programs, a => Base.signature_type(Base.invokelatest(getglobal, m, :main), (Vector{String},)))
    catch e; println("not read: ", a); end
end
for i in 1:3
    for (n, s) in programs; a = TW._EMPTY_ENTRY[]; (r, t) = ask(s); print("  ", n, " ", t, " ms", TW._EMPTY_ENTRY[] === a ? "" : " AGAIN"); end
    println()
end
