# The build's driver, printing each answer that the count reaches and that carries no reading at all (`forgotten_of(x) === nothing`), which the stage skips in silence, and
# each whose reading was never made and whose instance has no code read either
const SRC = read(joinpath(ENV["MEM_TREE"], "Compiler", "src", "forgotten.jl"), String)
let a = findfirst("function closed_reached_forgotten(", SRC)[1], s = SRC[a:findnext("\nend\n", SRC, a)[end]]
    p = "        if f === nothing || !f.read\n"; @assert count(p, s) == 1
    s = replace(s, p => p * "            f === nothing && Core.println(Core.stderr, \"NONOTES \", use_const_api(x) ? \"const \" : \"\", get_ci_mi(x))\n            f === nothing || Core.println(Core.stderr, \"UNREAD \", f.mi)\n")
    Core.eval(Base.Compiler, Meta.parse(s))
end
include(joinpath(ENV["MEM_TREE"], "test", "trimming", "juliac-buildscript.jl"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
