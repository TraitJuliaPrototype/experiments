# the shortest way by which a round of a build reaches the code of a method: from an answer in the output, by the answers its calls took, to a method
# named in WHYM (a comma between two); each round, on stderr as `WHY` lines. The driver of target.jl: SCRIPT=<this file>
const NAMES_ = split(ENV["WHYM"], ','); const ROUND_ = Ref(0)
const TREE_ = ENV["MEM_TREE"]
let src = read(joinpath(TREE_, "Compiler", "src", "forgotten.jl"), String), a = findfirst("function closed_note_used!(", src)[1], b = findnext("\nend\n", src, a)[end]
    Core.eval(Base.Compiler, Meta.parse(replace(src[a:b], "closed_note_used!(" => "closed_note_used_0!("; count = 1)))
end
@eval Base.Compiler function closed_note_used!(codeinfos::Vector{Any})
    g = closed_note_used_0!(codeinfos)
    Core.invokelatest(getglobal(Main, :why_round), codeinfos)
    return g
end
function why_round(codeinfos)
    CC = Base.Compiler; ROUND_[] += 1
    of(x) = x isa CC.Forgotten ? x.mi : x isa Core.CodeInstance ? CC.get_ci_mi(x) : x
    from = IdDict{Any,Any}(); done = Set{Any}()
    work = Any[c for c in codeinfos if c isa Core.CodeInstance && !CC.use_const_api(c)]; foreach(x -> from[x] = nothing, work)
    println(stderr, "WHY round ", ROUND_[], ": ", length(work), " in the output, sets with no member: ", join([string(first(string(X), 60)) for (X, n) in CC.closed_tables().candidate_counts if n == 0], "; "))
    while !isempty(work)
        x = popfirst!(work); m = of(x).def; n = m isa Method ? String(m.name) : ""
        if n in NAMES_ && !(m in done)
            push!(done, m); y = x; println(stderr, "WHY round ", ROUND_[], " ", n)
            while y !== nothing; println(stderr, "WHY    ", first(string(of(y)), 260), y isa CC.Forgotten ? " (at constants)" : from[y] === nothing ? " (output)" : ""); y = from[y]; end
        end
        if x isa Core.MethodInstance
            next = Any[]; CC.closed_code_forgotten!(next, x)
        else
            f = x isa Core.CodeInstance ? CC.forgotten_of(x) : x
            next = f === nothing ? Any[] : f.read ? f.answers : Any[f.mi]
        end
        for z in next; haskey(from, z) || (from[z] = x; push!(work, z)); end
    end
end
include(joinpath(TREE_, "test", "trimming", "juliac-buildscript.jl"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
