# the code that the first round of the target's check infers anew in a session: one line each (../check_parts.sh with NAMES=1)
src0 = read(joinpath(@__DIR__, "..", "..", "kept", "rounds.jl"), String); dir = joinpath(@__DIR__, "..", "..", "kept")
s = replace(src0, "@__DIR__" => repr(dir)); s = s[1:first(findfirst("for (what, sig)", s))-1]
s = replace(s, "clock(\"\\\"inferred\\\"\")" => "\"rounds == 1 && foreach(c -> Core.println(\\\"OWN \\\", c isa Core.CodeInstance ? c.def : c), owner.codes);\"")
include_string(Main, s); ask(M1)
