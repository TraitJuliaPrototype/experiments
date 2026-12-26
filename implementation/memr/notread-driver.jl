# The build's driver, printing each instance that the count reaches and whose code was never read, with who took it and by what call (1057): `NOTREAD <instance> | in <frame> | <info>`
const CC = Base.Compiler; const F = joinpath(ENV["MEM_TREE"], "Compiler", "src", "forgotten.jl"); const SRC = read(F, String)
part(h) = (a = findfirst(h, SRC)[1]; SRC[a:findnext("\nend\n", SRC, a)[end]])
Core.eval(CC, :(const TOOK = IdDict{Any,Any}()))
Core.eval(CC, Meta.parse(replace(part("function forgotten_answers!("), "        x isa Const ?" => "        x isa MethodInstance && (TOOK[x] = (r.result.linfo, r.out, typeof(info), info isa MethodMatchInfo ? (length(info.results), any(e -> e === nothing, info.edges)) : 0))\n        x isa Const ?")))
Core.eval(CC, Meta.parse(part("function closed_code_forgotten!(")))
Core.eval(CC, :(const NSEEN = Int[0]))
Core.eval(CC, Meta.parse(replace(part("function closed_reached_forgotten("), "    return out\n" => "    Core.println(Core.stderr, \"COUNTED \", length(out), \" answers, instances \", count(x -> x isa MethodInstance, seen))\n    return out\n")))
Core.eval(CC, :(function closed_not_read(@nospecialize(x))
    NSEEN[1] += 1; t = get(TOOK, x, nothing); k = 0; c = isdefined(x, :cache) ? x.cache : nothing
    while c !== nothing; k += 1; Core.println(Core.stderr, "NOTREAD   code owner ", c.owner, " max_world ", c.max_world == typemax(UInt) ? "all" : "ended", " const ", use_const_api(c), " notes ", forgotten_of(c) !== nothing); c = isdefined(c, :next) ? c.next : nothing; end
    Core.println(Core.stderr, "NOTREAD ", x, " | codes ", k, " | in ", t === nothing ? "?" : t[1], t === nothing ? "" : " | ", t === nothing ? "" : t[3], t === nothing ? "" : t[4])
end))
for name in split(get(ENV, "PATCH", ""), ','; keepempty = false); Core.eval(CC, Meta.parse(part("function $name("))); end
include(joinpath(ENV["MEM_TREE"], "test", "trimming", "juliac-buildscript.jl"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
