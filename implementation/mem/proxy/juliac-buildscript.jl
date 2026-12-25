# README §12: the tree's build driver with the build's loop taken from the sources, each round timed; PROXY=1: a later round infers again
# only the instances that read a set that has other members now (`closed_outgrown`, by the notes the answers carry), and their callers, as a check does
const TREE_ = ENV["MEM_TREE"]
source(file) = read(joinpath(TREE_, "Compiler", "src", file), String)
function swap(s, x, y); count(x, s) == 1 || error("not found once: ", x); return replace(s, x => y); end
function part(src, head); a = findfirst(head, src)[1]; return src[a:findnext("\nend\n", src, a)[end]]; end
const PROXY = get(ENV, "PROXY", "0") == "1"
let s = part(source("typeinfer.jl"), "function typeinf_ext_toplevel(methods::Vector{Any}, worlds::Vector{UInt}, trim_mode::UInt8")
    s = swap(s, "    codeinfos = []\n    rounds = 0\n", "    codeinfos = []\n    rounds = 0\n    t0 = ccall(:jl_hrtime, UInt64, ())\n")
    s = swap(s, "        again || break\n        rounds += 1\n", """
        t1 = ccall(:jl_hrtime, UInt64, ())
        Core.println(Core.stderr, "PROXY round ", rounds + 1, " ", Int(div(t1 - t0, UInt64(1000000))), " ms, outputs ", length(codeinfos))
        t0 = t1
        again || break
        rounds += 1
""")
    if PROXY
        s = swap(s, "        closed_build_reinfer!(latest, stale)\n        closed_invalidate_callers!(codeinfos, stale, latest)\n", """
        # (a round for "no member" as a fact infers all again: the flag is no member of a set; so does the saturation's)
        let t = closed_tables(), all = collect(Any, t.operation_instances)
            grown = t.no_member || rounds > 16 ? nothing : closed_outgrown()
            Core.println(Core.stderr, "PROXY   again ", grown === nothing ? length(all) : length(grown), " of ", length(all))
            if grown !== nothing
                empty!(t.operation_instances)
                for mi in grown; push!(t.operation_instances, mi); end
            end
            closed_build_reinfer!(latest, stale)
            closed_invalidate_callers!(codeinfos, stale, latest)
            for ci in stale
                delete!(t.members_read, get_ci_mi(ci::CodeInstance))
            end
            for mi in all; push!(t.operation_instances, mi); end
        end
""")
        r = swap(part(source("abstractinterpretation.jl"), "function closed_read_members!("), "closed_active() isa ClosedCheck && closed_note!", "closed_note!")
        Core.eval(Base.Compiler, Meta.parse(r))
    end
    Core.eval(Base.Compiler, Meta.parse(s))
end
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
include(joinpath(TREE_, "test", "trimming", "juliac-buildscript.jl"))
