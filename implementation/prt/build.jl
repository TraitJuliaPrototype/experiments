# julia --project build.jl <outdir> <name> <passes.txt> [part parts]: one program that prints each pair of `passes.txt`, built, run, and compared with the session's text.
# A pair whose text differs is printed with both texts.
using TraitWorld
out, name, passes = ARGS[1], ARGS[2], ARGS[3]; mkpath(out)
part, parts = length(ARGS) > 3 ? parse.(Int, ARGS[4:5]) : (0, 1)
pairs_ = split.(readlines(passes)); vs = unique(first.(pairs_))
mine = [p for p in pairs_ if (findfirst(==(p[1]), vs) - 1) % parts == part]
file = abspath(joinpath(out, name * ".jl"))
open(file, "w") do io
    println(io, "include($(repr(joinpath(@__DIR__, get(ENV, "CASES", "cases.jl")))))")
    println(io, "@noinline function case(f::F, g::G, name::String) where {F,G}\n    println(\"\\n== \", name)\n    try f(g()) catch e; print(\"RAISED \"); showerror(stdout, e) end\n    nothing\nend")
    for (k, ps) in enumerate(Iterators.partition(mine, 50))
        println(io, "function part$k()"); foreach(p -> println(io, "    case(Cases.w_$(p[2]), Cases.v_$(p[1]), \"$(p[1]) $(p[2])\")"), ps); println(io, "end")
    end
    println(io, "function main(args::Vector{String})"); foreach(k -> println(io, "    part$k()"), 1:cld(length(mine), 50)); println(io, "    return 0\nend")
end
include(file)
split_cases(s) = (d = Pair{String,String}[]; for x in split(s, "\n== ")[2:end]; n, t = split(x, "\n"; limit = 2); push!(d, String(n) => String(t)); end; d)
session = joinpath(out, name * ".session"); open(io -> redirect_stdout(() -> Base.invokelatest(main, String[]), io), session, "w")
exe = joinpath(out, name)
t = @elapsed try Base.invokelatest(make_executable, Base.invokelatest(getglobal, Main, :main), exe) catch e; println("BUILD REFUSED ", first(sprint(showerror, e), 6000)); exit(1) end
println("BUILT ", length(mine), " cases, ", filesize(exe), " bytes, ", round(t; digits = 1), " s")
bin = joinpath(out, name * ".binary"); r = run(pipeline(ignorestatus(`$exe`); stdout = bin, stderr = joinpath(out, name * ".err")))
println("exit ", r.exitcode, " ", first(read(joinpath(out, name * ".err"), String), 2000))
s, b = split_cases(read(session, String)), Dict(split_cases(read(bin, String)))
same = 0
for (n, t) in s
    u = get(b, n, "<absent>")
    t == u ? (global same += 1) : println("== ", n, "\n  session: ", replace(t, "\n" => "\n           "), "\n  binary:  ", replace(u, "\n" => "\n           "))
end
println("SAME ", same, " DIFFER ", length(s) - same)
# the same with `stdout` a pipe, and a terminal, where the session's text is a session's at a terminal
out_of(c) = replace(read(ignorestatus(c), String), "\r\n" => "\n")
piped = out_of(pipeline(`$exe`, `cat`)); println("PIPE ", piped == read(bin, String) ? "same as to a file" : "DIFFERS from the file's")
at_terminal(c) = out_of(addenv(`script -qec $c /dev/null`, "TERM" => "xterm-256color"))
prog = "$(join(Base.julia_cmd().exec, " ")) --startup-file=no --project=$(Base.active_project()) -e 'using TraitWorld; include(\"$file\"); main(String[])'"
ts, tb = split_cases(at_terminal(prog)), Dict(split_cases(at_terminal(exe)))
differ = [n for (n, t) in ts if get(tb, n, "<absent>") != t]
println("TERMINAL SAME ", length(ts) - length(differ), " DIFFER ", length(differ), " ", first(differ, 10))
for n in first(differ, 6); println("-- ", n, "\n  session: ", repr(Dict(ts)[n]), "\n  binary:  ", repr(get(tb, n, "<absent>"))); end
