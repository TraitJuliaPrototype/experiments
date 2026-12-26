# the cases of the list before the switch that one module shows (929 a and 450 in lengths.jl too); harness: ../ne9-review/harness.jl
A[] = ""
c("929a", :refuse, "total(x::Vector{Float64}) = length(x)\ne(dims::Int...) = total(zeros(dims...))", "e(2, 2)")
c("450-N", :refuse, "o(::Val{N}) where {N} = N > 1 ? push!(Int[], \"x\")[1] : 1\ne(a::Vararg{Int,N}) where {N} = o(Val(N))", "e(1, 2)")
c("450-nfields", :refuse, "e(xs::Int...)::Int = nfields(xs) > 1 ? push!(Int[], \"x\")[1] : 1", "e(1, 2)")
c("484-gen", :refuse, "@generated e(a::Int...) = length(a) > 1 ? :(push!(Int[], \"x\")[1]) : 1", "e(1, 2)")
const REC = "mutable struct Rec; n::Int; s::String; end\nexport Rec\n"
c("544", :refuse, REC * "kput(r::Rec; name::Symbol, v::Union{Int,String}) = (setproperty!(r, name, v); nothing)\nfunction e(r::Rec, x::Int)::Nothing\n    y = x > 0 ? \"a\" : 1\n    kput(r; name = :n, v = y)\n    return nothing\nend", "e(X_544.Rec(1, \"\"), 1)")
c("544-second", :refuse, REC * "kput(r::Rec; v::Union{Int,String}, name::Symbol) = (setproperty!(r, name, v); nothing)\nfunction e(r::Rec, x::Int)::Nothing\n    y = x > 0 ? \"a\" : 1\n    kput(r; v = y, name = :n)\n    return nothing\nend", "e(X_544_second.Rec(1, \"\"), 1)")
c("544-named", :refuse, REC * "function e(r::Rec, x::Int)::Nothing\n    y = x > 0 ? \"a\" : 1\n    t = (name = :n, v = y)\n    setproperty!(r, t.name, t.v)\n    return nothing\nend", "e(X_544_named.Rec(1, \"\"), 1)")
c("544-ok", :pass, REC * "kput(r::Rec; name::Symbol, v::Union{Int,String}) = (v isa Int ? setproperty!(r, name, v) : nothing; nothing)\nfunction e(r::Rec, x::Int)::Nothing\n    y = x > 0 ? \"a\" : 1\n    kput(r; name = :n, v = y)\n    return nothing\nend", "e(X_544_ok.Rec(1, \"\"), 1)")
const M418 = "struct M; x::Int; end\nBase.:(==)(a::M, b::M)::Bool = a.x == b.x\nBase.hash(a::M, h::UInt)::UInt = h\n@implement Base.Equatable M\nexport M\n"
c("418", :refuse, M418 * "helper(x) = 1\nhelper(x::M) = \"s\"\ne(x::T) where {T<:Base.Equatable} = push!(Int[], helper(x))[1]", "e(X_418.M(1))")
c("418-decl", :refuse, M418 * "helper(x) = 1\nhelper(x::M) = \"s\"\nfunction e(x::T)::Int where {T<:Base.Equatable}\n    return helper(x)\nend", "e(X_418_decl.M(1))")
c("418-vec", :refuse, M418 * "helper(x) = 1\nhelper(x::Vector{M}) = \"s\"\ne(x::Vector{T}) where {T<:Base.Equatable} = push!(Int[], helper(x))[1]", "e([X_418_vec.M(1)])")
c("418-other", :refuse, "struct M; x::Int; end\nexport M\nhelper(x) = 1\nhelper(x::M) = \"s\"\ne(x::T) where {T} = push!(Int[], helper(x))[1]", "e(X_418_other.M(1))")
c("418-ok", :pass, M418 * "helper(x) = 1\nhelper(x::M) = 2\nfunction e(x::T)::Int where {T<:Base.Equatable}\n    return helper(x)\nend", "e(X_418_ok.M(1))")
