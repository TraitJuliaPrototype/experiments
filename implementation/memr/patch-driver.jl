# The build's driver with functions of the tree's `forgotten.jl` as its source has them now (PATCH="name,name": those edited since the tree was built): to try an edit without the
# 15 minutes of a build (the compiler is compiled again when it runs: some 4 minutes)
const CC = Base.Compiler; const SRC = read(joinpath(ENV["MEM_TREE"], "Compiler", "src", "forgotten.jl"), String)
for name in split(ENV["PATCH"], ',')
    a = findfirst("\nfunction $name(", SRC)[1] + 1; Core.eval(CC, Meta.parse(SRC[a:findnext("\nend\n", SRC, a)[end]]))
end
include(joinpath(ENV["MEM_TREE"], "test", "trimming", "juliac-buildscript.jl"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
