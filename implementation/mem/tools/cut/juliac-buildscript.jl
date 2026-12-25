# a build with one part of the rule cut out (CUT), for the gates and trim.jl: DRIVER=<this file>. A part whose cut makes no gate, probe or generated program
# fail is not needed by them (README §16). `made` is the control of README §13: "an object made at a type that is not concrete belongs to the frame that makes it"
const CUTS = Dict(
    "none" => :(nothing),
    "made" => :(forgotten_objects!(r::ForgottenReader, @nospecialize(O), how::Symbol, @nospecialize(at = forgotten_key(r.result))) =
                    closed_keeps_type(O) || how === :made ? O : forgotten_site!(r, WideField(O, nothing, how, at), 0, O)),
    "errors" => :(forgotten_errors!(r::ForgottenReader, idx::Int, @nospecialize(f), args::Vector{Any}, @nospecialize(T), nomethod::Bool) = nothing),
    "applied" => :(forgotten_applied!(r::ForgottenReader, @nospecialize(x)) = nothing),
    "same_object" => :(closed_same_object!(w::WideField, @nospecialize(P), sites::IdDict{Any,Any}) = nothing),
    "compiled" => :(taken_compiled!(out::Vector{Any}, mi::MethodInstance) = nothing),
    "from_c" => :(closed_called_by_c!(mi::MethodInstance) = nothing),
    "parameters" => :(closed_note_parameters!(T::DataType) = nothing),
    "pointer" => :(forgotten_pointer!(places::Vector{Any}, r::ForgottenReader) = places),
    "same_field" => :(closed_same_field(w::WideField, v::WideField) = w.name !== :element! || v.name !== :element!),
    "wide_type" => :(closed_wide_type(w::WideField) = Any),
    "tasks" => :(closed_task_functions!(queue::CompilationQueue) = false),
    "missed" => :(closed_missed_set(@nospecialize(T), world::UInt) = nothing),
    "listed" => :(closed_listed(@nospecialize(X), depth::Int) = false),
    "elements" => :(closed_count_elements!(w::WideField, @nospecialize(P), done::BitSet) = nothing),
    "constants" => :(forgotten_operand!(r::ForgottenReader, @nospecialize(x)) = nothing),
    "types" => :(forgotten_types!(r::ForgottenReader, @nospecialize(f)) = Any),
)
# `source:<function>`: the function as the tree's source has it, where that is newer than the build
function of_source(name)
    src = read(joinpath(ENV["MEM_TREE"], "Compiler", "src", "forgotten.jl"), String); a = findfirst("function $name(", src)[1]
    return Meta.parse(src[a:findnext("\nend\n", src, a)[end]])
end
for c in split(get(ENV, "CUT", "made"), ','); Core.eval(Base.Compiler, startswith(c, "source:") ? of_source(c[8:end]) : CUTS[c]); end
include(joinpath(ENV["MEM_TREE"], "test", "trimming", "juliac-buildscript.jl"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
