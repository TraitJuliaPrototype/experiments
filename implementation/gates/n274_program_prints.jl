# Gate (findings 762, 763, stage prt): the binary of `make_executable` prints what the session prints: arrays, matrices, dictionaries, tuples, named tuples,
# structs with their module, types, missing and unknown elements, with a program's own `:limit` and `:compact`; and reads a file's lines as the session does.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n274_program_prints.jl     (one build)
using TraitWorld
dir = mktempdir(); src = joinpath(dir, "prog.jl")
write(src, """
module M
struct Pt; x::Float64; y::Int; end
struct Own; n::Int; end
Base.show(io::IO, o::Own) = print(io, get(io, :compact, false) ? "O" : "Own#", o.n, " ", get(io, :unit, "-"))
@enum Fruit apple pear
end
function shown(x)
    println(x); println("i \$x"); println(repr(x)); show(stdout, MIME"text/plain"(), x); println()
    show(IOContext(stdout, :limit => true, :compact => true, :displaysize => (10, 40)), MIME"text/plain"(), x); println()
end
function main(args::Vector{String})
    if args[1] == "wrong"
        try show(IOContext(stdout, :unit => 1), M.Own(1)) catch e; showerror(stdout, e) end
        return 0
    elseif args[1] == "lines"
        for l in eachline(args[2]); println("<", l, ">"); end
        println(readlines(args[2]; keep = true)); println(open(io -> readlines(io), args[2]))
        return 0
    end
    shown([1.0, 2.5]); shown([k / 7 for k in 1:60]); shown([i * j / 3 for i in 1:3, j in 1:40]); shown(Union{Missing,Float64}[1.0 missing; 2.5 3.0]); shown(["a", "b\\"c"])
    shown(Any[1, "a", 1.5f0, nothing, [1, 2]]); shown(Dict("a" => [1.0, 2.0])); shown(Dict{String,Any}("n" => 1)); shown((1, "x", M.Pt(1.0, 2))); shown((; a = 1, b = [M.Pt(1.0, 2)]))
    shown([(; c0 = 11.25, k = 0.2)]); shown(M.apple); shown([M.pear]); show(stdout, M.Pt); show(stdout, MIME"text/plain"(), Vector{M.Pt}); println(); shown(Vector{Int}); shown(Ref(1.5)); shown([M.Own(1), M.Own(2)]); shown(Set(["x"])); shown("k" => 1:3)
    show(IOContext(stdout, :unit => "mg"), [M.Own(3)]); println(); println(join((1, "a", 2.5), ", ", " and "))
    return 0
end
""")
include(src)
bad = String[]; must(what, ok) = ok || push!(bad, what)
exe = make_executable(main, joinpath(dir, "prog"))
session(as) = (f = joinpath(dir, "session.txt"); open(io -> redirect_stdout(() -> main(as), io), f, "w"); read(f, String))
binary(as) = read(ignorestatus(`$exe $as`), String)
same(what, as) = (s = split(session(as), "\n"); b = split(binary(as), "\n"); must("$what: $(length(s)) and $(length(b)) lines; $([x => y for (x, y) in zip(s, b) if x != y])", s == b))
same("the values", ["values"])
for (k, t) in enumerate(("a\nb\n", "a\nb", "", "\n\n", "a\r\nü\r\n")); f = joinpath(dir, "f$k.txt"); write(f, t); same("the lines of $(repr(t))", ["lines", f]); end
w = binary(["wrong"]); must("a property of another type is an error that names it: $w", w == "ArgumentError: the property :unit of an IOContext is read as a String in this program, and holds a Int64")
isempty(bad) || (foreach(println, bad); println("n274: FAILED"); exit(1))
println("n274: OK")
