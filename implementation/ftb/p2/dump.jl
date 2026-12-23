# dump.jl, included by driver.jl where P2_DUMP names a file: every instance the output's compile hands to code generation, in its order,
# written before the verifier runs. Tab-separated: index, name, the method's module's root, the roots its types name, whether its code
# names the program (an invoked instance or a type of `Main`'s), Julia's inference time of its own (s; with the optimizer), statements,
# whether it has code of its own, the instance.
module P2Dump
const CC = Base.Compiler
rootname(m::Module) = string(nameof(Base.moduleroot(m)))
function roots!(s::Set{String}, @nospecialize(T), depth = 0)
    depth > 12 && return s
    T = Base.unwrap_unionall(T)
    if T isa DataType
        push!(s, rootname(T.name.module))
        for p in T.parameters; roots!(s, p, depth + 1); end
    elseif T isa Union
        roots!(s, T.a, depth + 1); roots!(s, T.b, depth + 1)
    elseif T isa TypeVar
        roots!(s, T.ub, depth + 1)
    elseif T isa Core.TypeofVararg
        isdefined(T, :T) && roots!(s, T.T, depth + 1)
    elseif T isa Module
        push!(s, rootname(T))
    end
    return s
end
function miroots(mi)
    s = Set{String}(); d = mi.def
    push!(s, rootname(d isa Method ? d.module : d)); roots!(s, mi.specTypes)
    return s
end
names_main(@nospecialize(x), d = 0) = d > 6 ? false :
    x isa Core.CodeInstance ? "Main" in miroots(CC.get_ci_mi(x)) : x isa Core.MethodInstance ? "Main" in miroots(x) :
    x isa Type ? "Main" in roots!(Set{String}(), x) : x isa GlobalRef ? rootname(x.mod) == "Main" :
    x isa QuoteNode ? names_main(x.value, d + 1) : x isa Expr ? any(a -> names_main(a, d + 1), x.args) :
    x isa Core.ReturnNode ? isdefined(x, :val) && names_main(x.val, d + 1) : x isa Core.PiNode ? names_main(x.typ, d + 1) : false
function write_(io, codeinfos)
    i = 0; ci = nothing
    for item in codeinfos
        if item isa Core.CodeInstance
            ci === nothing || row(io, i += 1, ci, nothing)
            ci = item
        elseif item isa Core.CodeInfo && ci !== nothing
            row(io, i += 1, ci, item); ci = nothing
        end
    end
    ci === nothing || row(io, i += 1, ci, nothing)
end
function row(io, i, ci, src)
    mi = CC.get_ci_mi(ci); d = mi.def
    nm = d isa Method ? string(d.name) : "top"
    uses = src === nothing ? false : any(names_main, src.code) || (src.ssavaluetypes isa Vector{Any} && any(names_main, src.ssavaluetypes))
    t = Float64(reinterpret(Float16, ci.time_infer_self))
    println(io, join((i, nm, d isa Method ? rootname(d.module) : rootname(d), join(sort!(collect(miroots(mi))), ","), uses, t,
                      src === nothing ? 0 : length(src.code), src !== nothing, replace(string(mi), '\t' => ' ', '\n' => ' ')), '\t'))
end
# more specific than the compiler's `verify_typeinf_trim(io::IO, ...)`, for the stream the build passes; it dumps, then runs the compiler's
function install(file)
    @eval function CC.verify_typeinf_trim(io::Union{Base.IOStream,Base.LibuvStream,Core.CoreSTDERR,Base.Filesystem.File}, codeinfos::Vector{Any}, onlywarn::Bool)
        open(f -> P2Dump.write_(f, codeinfos), $file, "w")
        return invoke(CC.verify_typeinf_trim, Tuple{IO,Vector{Any},Bool}, io, codeinfos, onlywarn)
    end
end
end
P2Dump.install(ENV["P2_DUMP"])
