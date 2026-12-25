# rounds-narrow.jl (S2, proposal 1): the check of the target program with the note of a later round made narrow.
# JK=base: the compiler as it is, with counters. JK=narrow: a call outside a contract at a value known by its trait
# (`abstractinterpretation.jl`:2033) notes its instance only where it goes on to read the set's members (the two
# `if sbits != 0` branches, 2047 and 2065); the other sites as they are. Laid into the running compiler as
# wt/mem-exp/implementation/mem/trial.jl lays its trial. Prints per check: seconds, verdict, the instances each round
# ends, and the types forgotten at places (the members by use), written sorted to ARGS[1] for a diff of the two modes.
const TREE = "/p/projects/coen/julia-trait-bound/wt/ends-julia"
const NARROW = get(ENV, "JK", "base") == "narrow"
let src = read(joinpath(TREE, "Compiler", "src", "abstractinterpretation.jl"), String)
    orig(name) = match(Regex("\\nfunction $name\\(.*?\\nend\\n", "s"), src).match
    renamed(name) = Meta.parse(replace(orig(name), "function $name(" => "function jk0_$name("))
    gf = orig("abstract_call_gf_by_type")
    if NARROW
        a = "    closed_process(interp) && closed_has_set_argument(argtypes) && note_closed_operation!(sv)\n"
        occursin(a, gf) || error("no set-argument note")
        gf = replace(gf, a => "")
        count("if sbits != 0\n", gf) == 2 || error("not two splits")
        gf = replace(gf, "if sbits != 0\n" => "if sbits != 0\n note_closed_operation!(sv)\n")
    end
    Core.eval(Core.Compiler, quote
        const JK_ROUNDS = Int[]                  # per round: the number of instances ended
        const JK_USED = Any[]                    # per check: the types forgotten at places
        $(renamed("closed_build_reinfer!"))
        $(renamed("closed_used_reset!"))
        function closed_build_reinfer!(world::UInt, stale::Union{Nothing,IdSet{Any}} = nothing, @nospecialize(owner = nothing))
            push!(JK_ROUNDS, length(closed_tables().operation_instances))
            return jk0_closed_build_reinfer!(world, stale, owner)
        end
        function closed_used_reset!(t::ClosedTables = closed_tables())
            isempty(t.used_types) || push!(JK_USED, Any[Any[x for x in t.used_types], t.used_pairs])
            return jk0_closed_used_reset!(t)
        end
        $(Meta.parse(gf))
    end)
end
unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())

using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
const TW = TraitWorld
const DOSSIER = "/p/projects/coen/julia-trait-bound/wt/judge-exp/implementation/arch/dossier"
for p in split(read(joinpath(DOSSIER, "session-next.jl"), String), r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
sig = Base.signature_type(Base.invokelatest(getglobal, Main, :main), (Vector{String},))
const CC = Core.Compiler
now_() = ccall(:jl_hrtime, UInt64, ()) / 1e9
TW._build_base()
for n in 1:3
    empty!(CC.JK_ROUNDS); empty!(CC.JK_USED)
    a = now_(); r = TW.fully_typed_by_type(sig; beside = TW._beside_main()); b = now_()
    used = isempty(CC.JK_USED) ? Any[Any[], 0] : CC.JK_USED[end]
    println(ENV["JK"], " check ", n, ": ", round(b - a; digits = 2), " s, ", TW.isfullytyped(r) ? "fully typed" : "REFUSED", ", rounds ", length(CC.JK_ROUNDS) + 1,
            ", instances ended per later round ", CC.JK_ROUNDS, ", types forgotten at places ", length(used[1]), ", pairs and flows ", used[2])
    n == 3 && write(ARGS[1], join(sort!(map(string, used[1])), "\n"), "\n")
    TW.isfullytyped(r) || show(stdout, MIME("text/plain"), r)
    TW._drop_kept_checks!()
end
