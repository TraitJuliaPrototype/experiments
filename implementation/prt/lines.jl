# `readlines`, `eachline` and what is near them (criterion 2), checked, built, run, and compared: j.sh <log> lines.jl <outdir>
using TraitWorld
out = abspath(ARGS[1]); mkpath(out)
module L
const FILES = ["a\nb\nc\n", "a\nb\nc", "", "\n", "a\r\nb\r\n\r\nü", "one"]
all_(p) = println(readlines(p))
kept(p) = println(readlines(p; keep = true))
each(p) = (for l in eachline(p); println("<", l, ">"); end)
eachkept(p) = (for l in eachline(p; keep = true); print("<", l, ">"); end; println())
stream(p) = open(p) do io; for l in eachline(io); println("<", l, ">"); end; println(isopen(io)); end
streamlines(p) = open(p) do io; println(readlines(io)); end
buffer(p) = (for l in eachline(IOBuffer(read(p, String))); println("<", l, ">"); end)
numbered(p) = (for (i, l) in enumerate(eachline(p)); println(i, " ", l); end)
first_(p) = (for l in eachline(p); println(l); break; end)
counted(p) = println(countlines(p), " ", length(readlines(p)))
collected(p) = println(collect(eachline(p)))
mapped(p) = println([length(l) for l in eachline(p)])
joined(p) = println(join(eachline(p), "|"))
splits(p) = (for l in eachline(p); println(split(l, ',')); end)
twice(p) = (e = eachline(p); println(collect(e)); println(isopen(e.stream)))
missing_(p) = try readlines(p * ".none"); catch e; println(e isa SystemError); end
until(p) = open(p) do io; while !eof(io); println(readline(io)); end; end
own(p) = (n = Ref(0); io = open(p); for l in EachLine_(io, () -> (n[] += 1; close(io))); println(l); end; println(n[], isopen(io)))
EachLine_(io, f) = Base.EachLine(io; ondone = f)
own2(p) = (e = Base.EachLine(open(p); ondone = () -> println("done")); println(collect(e)); println(isopen(e.stream)))
backward(p) = (for l in Iterators.reverse(eachline(p)); println(l); end)
last2(p) = println(last(eachline(p), 2))
const FS = (; own2, backward, last2, all_, kept, each, eachkept, stream, streamlines, buffer, numbered, first_, counted, collected, mapped, joined, splits, twice, missing_, until, own)
end
ok = Symbol[]
for (n, f) in pairs(L.FS)
    r = fully_typed(f, (String,))
    isfullytyped(r) ? push!(ok, n) : println("NO ", n, " ", replace(isempty(r.causes) ? string(first(r.nomethods)) : (c = first(r.causes); string(c.what, " ", c.why)), r"\s+" => " "))
end
println("PASS ", length(ok), " of ", length(L.FS), ": ", ok)
files = [(f = joinpath(out, "f$i.txt"); write(f, s); f) for (i, s) in enumerate(L.FILES)]
@eval function main(args::Vector{String}); for a in args; $([:(println("== ", $(string(n))); L.$n(a)) for n in ok]...); end; return 0; end
session = joinpath(out, "lines.session"); open(io -> redirect_stdout(() -> main(files), io), session, "w")
write(joinpath(out, "lines-main.jl"), "")
file = joinpath(out, "prog.jl"); src = read(@__FILE__, String)
write(file, src[findfirst("module L\n", src)[1]:findfirst("ok = Symbol[]", src)[1]-1] * "function main(args::Vector{String})\n    for a in args\n" * join("        println(\"== $n\"); L.$n(a)\n" for n in ok) * "    end\n    return 0\nend\n")
m = Module(:Main2); exe = joinpath(out, "lines")
run(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) -e "using TraitWorld; include(\"$file\"); make_executable(main, \"$exe\")"`)
bin = joinpath(out, "lines.binary"); run(pipeline(`$exe $files`; stdout = bin))
s, b = readlines(session), readlines(bin)
println(s == b ? "SAME $(length(s)) lines" : "DIFFER"); s == b || foreach(i -> get(s, i, "") == get(b, i, "") || println(i, ": ", get(s, i, "-"), " | ", get(b, i, "-")), 1:max(length(s), length(b)))
