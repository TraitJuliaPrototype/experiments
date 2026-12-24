# rule 5 (`why_raised`): Julia's code raises on purpose at the stand-in, by a test of the type's identity or kind, and returns at a member; what stands after the call
f(sig, body, r = "Int", w = "") = "export g\nfunction g($sig)::$r$(isempty(w) ? "" : " where {$w}")\n$body\nend\n"
BADEND = "x === x || return 0\nreturn \"a\" + 1"
for (n, T, call, arg) in (("bitstring", "T <: FloatLike", "bitstring(x)", "1.0"), ("bitstring-any", "T", "bitstring(x)", "1.0"), ("reinterpret", "T <: FloatLike", "reinterpret(Int64, x)", "1.0"),
        ("reinterpret-v", "T <: FloatLike", "reinterpret(Int64, [x])", "1.0"), ("sizeof", "T <: FloatLike", "sizeof(T)", "1.0"), ("read", "T <: FloatLike", "read(IOBuffer(zeros(UInt8, 8)), T)", "1.0"),
        ("write", "T <: FloatLike", "write(IOBuffer(), x)", "1.0"), ("typemax", "T <: IntegerLike", "typemax(T)", "1"), ("rand", "T <: FloatLike", "rand(T)", "1.0"), ("parse", "T <: FloatLike", "parse(T, \"1\")", "1.0"),
        ("reduce-empty", "T", "Base.reduce_empty(&, T)", "true"), ("checked", "T <: IntegerLike", "Base.checked_add(x, x)", "1"), ("fieldcount", "T", "fieldcount(T)", "1.0"), ("instances", "T", "Base.instances(T)", "1.0"),
        ("unsafe-ref", "T", "Ref{T}(x)", "1.0"), ("float", "T <: Number", "float(x)", "1.0"), ("hash", "T", "hash(x)", "1.0"), ("one", "T", "one(T)", "1.0"), ("zeros", "T <: FloatLike", "zeros(T, 2)", "1.0"),
        ("only", "T", "only([x])", "1.0"), ("extrema", "T <: FloatLike", "extrema([x])", "1.0"), ("sum0", "T <: FloatLike", "sum(T[])", "1.0"), ("maximum0", "T <: FloatLike", "maximum(T[])", "1.0"),
        ("codeunits", "T", "Base.elsize(Vector{T})", "1.0"), ("padding", "T", "Base.padding(T)", "1.0"), ("elsize", "T", "Base.aligned_sizeof(T)", "1.0"), ("bswap", "T", "bswap(x)", "1"))
    c("P:$n/after", :refuse, f("x::T", "$call\nreturn \"a\" + 1", "Int", T), "g($arg)")
    c("P:$n/try", :refuse, f("x::T", "try\n$call\ncatch\nreturn 0\nend\nreturn \"a\" + 1", "Int", T), "g($arg)")
    c("P:$n/right", :pass, f("x::T", "$call\nreturn 1", "Int", T), "g($arg)")
end
# a missing method, caught: `catch; nothing`
c("P:catch-nomethod", :refuse, "struct No; end\n" * f("x::Int", "try\nNo() + x\ncatch; end\nreturn 1"), "g(1)")
c("P:catch-purpose", :pass, f("x::Int", "try\nerror(\"a\")\ncatch; end\nreturn 1"), "g(1)")
c("P:catch-open", :refuse, f("x::T", "try\nx + \"a\"\ncatch; end\nreturn 1", "Int", "T <: FloatLike"), "g(1.0)")
c("P:catch-julias", :any, f("v::Vector{T}", "r = try\nmaximum(v)\ncatch\nnothing\nend\nreturn r === nothing ? 0 : 1", "Int", "T"), "g([1])", "g([nothing, 1])")
c("P:catch-julias-after", :refuse, f("v::Vector{T}", "r = try\nmaximum(T[])\ncatch\nnothing\nend\nreturn r === nothing ? \"a\" + 1 : 1", "Int", "T <: FloatLike"), "g([1.0])")
c("P:raise-after", :refuse, f("v::Vector{T}", "try\nsum(T[]; init = nothing)\ncatch\nend\nreturn 1", "Int", "T <: FloatLike"), "g([1.0])")
c("P:mixed-raise", :any, f("v::Vector{T}", "try\nreduce(+, T[])\ncatch\nend\nreturn 1", "Int", "T"), "g([\"a\"])")
