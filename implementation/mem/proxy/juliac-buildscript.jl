# README §12: the tree's build driver with the build's loop taken from the sources, each round timed; PROXY=1: a later round infers again
# only the instances that read a set that has other members now (`closed_outgrown`), and their callers, as a check does
const TREE_ = normpath(joinpath(Sys.BINDIR, "..", ".."))
let src = read(joinpath(TREE_, "Compiler", "src", "typeinfer.jl"), String)
    a = findfirst("function typeinf_ext_toplevel(methods::Vector{Any}, worlds::Vector{UInt}, trim_mode::UInt8", src)[1]
    s = src[a:findnext("\nend\n", src, a)[end]]
    swap(s, x, y) = (count(x, s) == 1 || error("not found once: ", x); replace(s, x => y))
    s = swap(s, "    codeinfos = []\n    rounds = 0\n", "    codeinfos = []\n    rounds = 0\n    t0 = ccall(:jl_hrtime, UInt64, ())\n")
    s = swap(s, "        again || break\n        rounds += 1\n", """
        t1 = ccall(:jl_hrtime, UInt64, ())
        Core.println(Core.stderr, "PROXY round ", rounds + 1, " ", Int(div(t1 - t0, UInt64(1000000))), " ms, outputs ", length(codeinfos))
        t0 = t1
        again || break
        rounds += 1
""")
    get(ENV, "PROXY", "0") == "1" && (s = swap(s, "again = rounds < 16 && closed_candidates_grew()", "again = rounds < 16 && !isempty(closed_outgrown())"); s = swap(s, "        closed_build_reinfer!(latest, stale)\n", """
        # (a round for "no member" as a fact infers all again: the flag is no member of a set)
        grown = closed_tables().no_member ? closed_tables().operation_instances : closed_outgrown()
        Core.println(Core.stderr, "PROXY   again ", length(grown), " of ", length(closed_tables().operation_instances))
        if grown !== closed_tables().operation_instances
            empty!(closed_tables().operation_instances)
            for mi in grown
                push!(closed_tables().operation_instances, mi)
                delete!(closed_tables().members_read, mi)
            end
        end
        closed_build_reinfer!(latest, stale)
"""))
    Core.eval(Base.Compiler, Meta.parse(s))
end
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
include(joinpath(TREE_, "test", "trimming", "juliac-buildscript.jl"))
