# The build's driver with one of the review's two simplifications, to measure what it loses (README §B.5). SIMPLER=edges: a call's answers are what its edges name (`add_edges!`), in place of the
# list by kind of `CallInfo`. SIMPLER=own: no sites of a constant's frame's own
const CC = Base.Compiler; const SRC = read(joinpath(ENV["MEM_TREE"], "Compiler", "src", "forgotten.jl"), String)
part(h, last = "\nend\n") = (a = findfirst(h, SRC)[1]; SRC[a:findnext(last, SRC, a)[end]])
if ENV["SIMPLER"] == "own"
    Core.eval(CC, Meta.parse("forgotten_key(result::InferenceResult) = result.linfo"))
    s = part("function taken_answer!(out::Vector{Any}, @nospecialize(x))"); p = "x.overridden_by_const === nothing ? nothing : forgotten_of!(x)"; @assert count(p, s) == 1
    Core.eval(CC, Meta.parse(replace(s, p => "nothing")))
else
    Core.eval(CC, Meta.parse("""function taken_answers!(out::Vector{Any}, @nospecialize(info::CallInfo))
        es = Any[]; add_edges!(es, info)
        for e in es; e isa Union{CodeInstance,MethodInstance} && taken_answer!(out, e); end
        return out
    end"""))
end
include(joinpath(ENV["MEM_TREE"], "test", "trimming", "juliac-buildscript.jl"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
