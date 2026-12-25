# Finding 955's cause, shown by taking it out: no semi-concrete interpretation of a call in a closed build (blunt; the rule should be narrower)
let src = read(joinpath(dirname(ENV["RV_DRIVER"]), "..", "..", "Compiler", "src", "abstractinterpretation.jl"), String)
    m = match(r"\nfunction semi_concrete_eval_call\(interp::AbstractInterpreter,.*?\nend\n"s, src)
    ex = Meta.parse(replace(m.match, r"\)\n" => ")\n    closed_build(interp) && return nothing\n"; count = 1))
    Core.eval(Core.Compiler, ex)
end
unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
