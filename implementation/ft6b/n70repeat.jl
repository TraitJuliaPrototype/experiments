# Gate n70_member_threads (compiler §10.4, C-31's threads part, C-179) run N times (FT-6b's README).
#     julia --startup-file=no n70repeat.jl gate N        the gate file itself, N processes: passes counted, each failing
#                                                         run's RESULT lines printed
#     julia --startup-file=no n70repeat.jl <case> N      one case of the gate at 3 threads, N child processes, each RESULT
#                                                         line printed and the lines counted; <case>:
#                                                         closures   the gate's closures case, `use70(W70(1.0))`
#                                                         barrier    the same with the argument hidden from inference,
#                                                                    `use70(W70(Base.inferencebarrier(1.0)))` (the probe
#                                                                    that decides C-179 between concrete evaluation in
#                                                                    inference and a path the wait misses)
#                                                         constant   the gate's constant case
# A RESULT line is `RESULT <first raises> <second raises> <second's value>`; the gate asks `true true`.
const GATE = joinpath(@__DIR__, "..", "gates", "n70_member_threads.jl")
const PROJ = joinpath(@__DIR__, "..")
mode = ARGS[1]
N = parse(Int, ARGS[2])
nt = length(ARGS) >= 3 ? parse(Int, ARGS[3]) : 3

# the gate's sources, read from the gate file, so that the cases stay the gate's
src = read(GATE, String)
prelude = match(r"const PRELUDE = raw\"\"\"\n(.*?)\"\"\""s, src)[1]
closures = match(r"const CLOSURES = PRELUDE \* raw\"\"\"\n(.*?)\"\"\""s, src)[1]
constant = match(r"const CONSTANT = PRELUDE \* raw\"\"\"\n(.*?)\"\"\""s, src)[1]

function main()
tally = Dict{String,Int}()
if mode == "gate"
    pass = 0
    for i in 1:N
        buf = IOBuffer(); run(pipeline(ignorestatus(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $GATE`); stdout = buf, stderr = buf)); out = String(take!(buf))
        ok = occursin("n70_member_threads: OK", out)
        pass += ok
        lines = [m.match for m in eachmatch(r"RESULT \w+ \w+ [^\n:]*", out)]
        println("run ", i, ": ", ok ? "pass" : "FAIL", isempty(lines) ? "" : "  " * join(lines, " | "))
    end
    println("gate n70_member_threads: passes ", pass, " of ", N)
else
    body = mode == "closures" ? closures :
           mode == "barrier" ? replace(closures, "use70(W70(1.0))" => "use70(W70(Base.inferencebarrier(1.0)))") :
           mode == "constant" ? constant : error("unknown case $mode")
    code = prelude * body
    pass = 0
    for i in 1:N
        out = read(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -t $nt --project=$PROJ -e $code`), String)
        m = match(r"RESULT (\w+) (\w+) ([^\n]*)", out)
        line = m === nothing ? "no RESULT: " * first(out, 300) : m.match
        ok = m !== nothing && m[1] == "true" && m[2] == "true"
        pass += ok
        tally[line] = get(tally, line, 0) + 1
        println("run ", i, ": ", line)
    end
    println("case ", mode, " at ", nt, " threads: passes ", pass, " of ", N)
    for (l, n) in sort!(collect(tally); by = last, rev = true)
        println("  ", n, " × ", l)
    end
end
end
main()
