# randshow.jl <seed…>: the programs of rand.jl
s = read(joinpath(@__DIR__, "rand.jl"), String); include_string(Main, replace(split(s, "stat = Dict")[1], "ARGS[3]" => "\"mixed\""))
for x in ARGS; p = gen(parse(Int, x)); println("seed $x"); for j in 1:N; println("  g$j ", p.pol[j], " ", p.ann[j], ": ", p.body[j]); end; end
