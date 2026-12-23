# points 2, 3, 5: what a caller knows, and where it is lost or wrong. The other owner's module, checked:
A[] = raw"""
export Rec, put, sel, kput, kputu
mutable struct Rec; n::Int; s::String; end
put(r::Rec, s::Symbol, v::String) = (setproperty!(r, s, v); nothing)
sel(b::Bool, r::Rec, v::String) = (setproperty!(r, b ? :s : :n, v); nothing)
"""
R(ex; pre = "", T = "Int") = "$pre\nfunction e(x::$T)::Int\n    r = Rec(1, \"a\")\n    $ex\n    return 0\nend"
raising(n, ex; pre = "", call = "e(1)") = c(n, :refuse, R(ex; pre), call)
fine(n, ex; pre = "", call = "e(1)") = c(n, :pass, R(ex; pre), call)
O = "o(r::Rec, s::Symbol) = put(r, s, \"one\")"
# the module's own functions between
raising("own", "o(r, :n)"; pre = O)
raising("own-constprop-none", "o(r, :n)"; pre = "Base.@constprop :none " * O)
raising("own-foldable", "o(r, :n)"; pre = "Base.@assume_effects :foldable " * O)
raising("own-foldable-all", "o(:n)"; pre = "Base.@assume_effects :foldable o(s::Symbol) = put(Rec(1, \"a\"), s, \"one\")")
raising("own-total-all", "o(:n)"; pre = "Base.@assume_effects :total !:nothrow o(s::Symbol) = put(Rec(1, \"a\"), s, \"one\")")
raising("own-nospecializeinfer", "o(r, :n)"; pre = "Base.@nospecializeinfer o(@nospecialize(r::Rec), @nospecialize(s::Symbol)) = put(r, s, \"one\")")
raising("own-kw", "o(r)"; pre = "o(r::Rec; s::Symbol = :n) = put(r, s, \"one\")")
raising("own-kw-given", "o(r; s = :n)"; pre = "o(r::Rec; s::Symbol = :s) = put(r, s, \"one\")")
raising("own-invoke", "invoke(o, Tuple{Rec,Symbol}, r, :n)"; pre = O)
raising("own-invoke-ok2", "invoke(o, Tuple{Rec,Symbol}, r, :n)"; pre = O * "\nexport g\ng(x::Int)::Int = (o(Rec(1, \"a\"), :s); 1)")
raising("own-latest", "invokelatest(o, r, :n)"; pre = O)
raising("own-val", "o(r, Val(:n))"; pre = "o(r::Rec, ::Val{S}) where {S} = put(r, S, \"one\")")
raising("own-struct", "o(r, K(:n))"; pre = "struct K; f::Symbol; end\no(r::Rec, k::K) = put(r, k.f, \"one\")")
raising("own-struct2", "o(r, K(J(:n), 2))"; pre = "struct J; f::Symbol; end\nstruct K; j::J; n::Int; end\no(r::Rec, k::K) = put(r, k.j.f, \"one\")")
raising("own-splat", "o(r, (:n, :s)...)"; pre = "o(r::Rec, s::Symbol...) = put(r, s[1], \"one\")")
raising("own-mutual", "o(r, :n, 3)"; pre = "o(r::Rec, s::Symbol, n::Int) = n == 0 ? put(r, s, \"one\") : q(r, s, n - 1)\nq(r::Rec, s::Symbol, n::Int) = o(r, s, n)")
raising("own-rec-swap", "o(r, :s, :n, 3)"; pre = "o(r::Rec, s::Symbol, t::Symbol, n::Int) = n == 0 ? put(r, s, \"one\") : o(r, t, t, n - 1)")
raising("own-rec-tuple", "o(r, (:n,), 3)"; pre = "o(r::Rec, s::Tuple, n::Int) = n == 0 ? put(r, s[1], \"one\") : o(r, (s[1], s...), n - 1)")
raising("own-ret", "put(r, o(1), \"one\")"; pre = "o(i::Int) = (:s, :n)[i + 1]")
raising("own-ret-noinline", "put(r, o(), \"one\")"; pre = "@noinline o() = :n")
raising("own-type", "o(r, Int)"; pre = "o(r::Rec, ::Type{T}) where {T} = put(r, T === Int ? :n : :s, \"one\")")
raising("own-opaque", "f = Base.Experimental.@opaque (s::Symbol) -> put(r, s, \"one\"); f(:n)")
# at the entries: a helper that is an entry too, before and after its caller (its notes at the constants)
raising("entry-after", "o(r, :n)"; pre = "export o\n" * O)
# splits beside what is known
raising("split-tuple", "y = x > 5 ? 1 : \"a\"; t = (:n, y); push!(Int[], t[2]); t[2] isa String && put(r, t[1], t[2])")
raising("split-second", "y = x > 0 ? \"a\" : 1; setproperty!(r, :n, y)")
raising("split-kw", "y = x > 0 ? \"a\" : 1; kput(r; name = :n, v = y)"; pre = "kput(r::Rec; name::Symbol, v::Union{Int,String}) = setproperty!(r, name, v)")
raising("split-cond", "y = x > 5 ? 1 : \"a\"; b = y isa Int; sel(!b, r, \"one\"); sel(b, r, \"one\")")
fine("split-narrow-ok", "y = x > 5 ? 1 : \"a\"; y isa Int ? setproperty!(r, :n, y) : setproperty!(r, :s, y)")
fine("split-pair-ok", "y = x > 5 ? (:n, 1) : (:s, 2); y[1] === :s && put(r, y[1], \"one\")")
raising("undef-field", "w = W(); isdefined(w, :a) || put(r, :n, \"one\")"; pre = "struct W; b::Int; a::String; W() = new(1); end")
raising("undef-field-other", "w = W(); q(w)"; pre = "struct W; b::Int; a::String; W() = new(1); end\nq(w::W) = isdefined(w, :a) ? nothing : (push!(Int[], \"x\"); nothing)")
raising("undef-hasfield", "w = Base.RefValue{String}(); isassigned(w) || put(r, :n, \"one\")")
raising("union-field", "q = Q(x > 0 ? \"a\" : 1); push!(Int[], q.a)"; pre = "struct Q; a::Union{Int,String}; end")
raising("union-field-const", "q = Q(\"a\"); push!(Int[], q.a)"; pre = "struct Q; a::Union{Int,String}; end")
fine("union-field-const-ok", "q = Q(\"a\"); push!(String[], q.a)"; pre = "struct Q; a::Union{Int,String}; end")
raising("vararg-rest", "v = Symbol[:n]; q(r, :s, v...)"; pre = "q(r::Rec, a::Symbol, b::Symbol...) = (isempty(b) || push!(Int[], \"x\"); nothing)")
raising("tuple-of-vector", "v = [1, 2]; t = (:s, v...); length(t) > 2 && push!(Int[], \"x\")")
raising("tuple-of-vector-own", "v = [1, 2]; q((:s, v...))"; pre = "q(t::Tuple) = (length((1, t...)) > 3 && push!(Int[], \"x\"); nothing)")
raising("ntuple-dyn", "t = ntuple(identity, x + 2); q(t)"; pre = "q(t::Tuple) = (length((1, t...)) > 3 && push!(Int[], \"x\"); nothing)")
# a flag made at an open value, given to Julia's code
F(ex) = "function e(x::T)::Int where {T}\n    b = $ex\n    return xor(b, false) ? push!(Int[], \"x\")[1] : 1\nend"
for (n, ex) in ("isa" => "x isa Int", "egal" => "x === 1", "type" => "T === Int", "typeof" => "typeof(x) === Int", "sub" => "T <: Integer", "nothing" => "x === nothing || x isa Int",
                "bits" => "isbits(x)", "size" => "sizeof(T) == 8", "sizex" => "sizeof(x) == 8", "issing" => "!Base.issingletontype(T)", "fields" => "fieldcount(T) == 0", "nfields" => "nfields(x) == 0",
                "mutable" => "!ismutable(x)", "conc" => "isconcretetype(T)", "name" => "nameof(T) === :Int64", "hasfield" => "!hasfield(T, :x)", "eltype" => "eltype(T) === Int", "tuple" => "(x, 1) isa Tuple{Int,Int}",
                "vec" => "[x] isa Vector{Int}", "elsize" => "sizeof([x]) == 8", "hashq" => "hash(x) == hash(1)", "string" => "string(T) == \"Int64\"", "istype" => "!(x isa Type)", "ismut" => "!ismutabletype(T)", "defd" => "!isdefined(x, :y)", "prom" => "promote_type(T, Int) === Int", "tj" => "typejoin(T, Int) === Int", "zero" => "Core.Compiler.return_type(identity, Tuple{T}) === Int")
    c("open-" * n, :refuse, F(ex), "e(1)")
end
for (n, ex) in ("isa" => "x isa Int", "egal" => "x === 1", "type" => "T === Int", "sub" => "T <: Integer", "size" => "sizeof(T) == 8", "conc" => "isconcretetype(T)")
    c("member-" * n, :refuse, replace(F(ex), "where {T}" => "where {T <: Base.Arithmetic}"), "e(1)")
end
# mutable constants: the content after the check. `set`: run before the call.
m(n, pre, cond, set) = c("mut-" * n, :refuse, pre * "\ne(x::Int)::Int = $cond ? push!(Int[], \"x\")[1] : 1\nset() = ($set; nothing)", "e((X_mut_$(replace(n, "-" => "_")).set(); 1))")
m("ref", "const G = Ref(1)", "G[] > 1", "G[] = 2")
m("vec", "const G = Int[]", "!isempty(G)", "push!(G, 1)")
m("veclen", "const G = Int[1]", "length(G) > 1", "push!(G, 1)")
m("dict", "const G = Dict(:a => 1)", "haskey(G, :b)", "G[:b] = 1")
m("iddict", "const G = IdDict{Any,Int}()", "haskey(G, :b)", "G[:b] = 1")
m("set", "const G = Set([1])", "2 in G", "push!(G, 2)")
m("undef", "mutable struct U; x::String; U() = new(); end\nconst G = U()", "isdefined(G, :x)", "G.x = \"a\"")
m("refundef", "const G = Base.RefValue{String}()", "isassigned(G)", "G[] = \"a\"")
m("tupleref", "const G = (Ref(1), 2)", "G[1][] > 1", "G[1][] = 2")
m("atomic", "const G = Threads.Atomic{Int}(1)", "G[] > 1", "G[] = 2")
m("bitvec", "const G = falses(2)", "any(G)", "G[1] = true")
m("mem", "const G = Memory{Int}(undef, 2)\nG[1] = 1", "G[1] > 1", "G[1] = 2")
m("string", "const G = Ref(\"a\")", "length(G[]) > 1", "G[] = \"ab\"")
m("expr", "const G = :(f(x))", "G.head === :b", "G.head = :b")
m("lock", "const G = ReentrantLock()", "islocked(G)", "lock(G)")
m("view", "const G = view([1, 2], 1:1)", "G[1] > 1", "parent(G)[1] = 2")
m("range", "const V = [1]\nconst G = Base.OneTo(1)", "eachindex(V) != G", "push!(V, 1)")
m("typed", "G::Int = 1", "G > 1", "global G = 2")
m("assumed", "const G = Ref(1)\nBase.@assume_effects :foldable rd() = G[]", "rd() > 1", "G[] = 2")
