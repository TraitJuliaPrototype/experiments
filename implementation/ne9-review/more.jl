# point 7: what is left of the pattern, beside 450 to 454: calls of Julia's that raise a MethodError at every run
A[] = ""
E1(ex) = "function e(x::Int)::Int\n    $ex\n    return 0\nend"
raising(n, ex; pre = "") = c(n, :refuse, pre * "\n" * E1(ex), "e(1)")
raising("invoke", "invoke(push!, Tuple{Vector{Int},Any}, Int[], \"one\")"); raising("invoke-const", "invoke(setproperty!, Tuple{Any,Symbol,Any}, Ref(1), :x, \"one\")")
raising("invoke-macro", "@invoke push!(Int[]::Vector{Int}, \"one\"::Any)")
c("invoke-ok", :pass, E1("v = Int[]; invoke(push!, Tuple{Vector{Int},Any}, v, 1.0)"), "e(1)"); c("invoke-purpose", :pass, E1("x < 0 && invoke(sqrt, Tuple{Float64}, -1.0)"), "e(1)")
raising("less-type", "Int < Int"); raising("less-nothing", "nothing < nothing"); raising("less-string", "(\"a\",) < (1,)"); raising("isless-tuple", "isless((\"a\",), (1,))"); raising("hash", "hash(1, \"a\")"); raising("length", "length(Ref(1).x => :a) + length(:a)")
raising("eqdict", "Dict(1 => 2)[1] < \"a\""); raising("sort", "sort([:a => 1, 2])"); raising("isequal", "isless(Ref(1), Ref(1))"); raising("iterate", "for y in :a; end"); raising("sum", "sum([\"a\", \"b\"])"); raising("map", "map(sqrt, [\"a\"])")
raising("invokelatest", "invokelatest(push!, Int[], \"one\")"); raising("task", "fetch(Threads.@spawn push!(Int[], \"one\"))"); raising("finalizer", "finalizer(push!, Ref(1)); GC.gc()")
raising("convert-return", "o(x)"; pre = "o(x::Int)::Int = string(x)"); raising("typed-local", "y::Int = string(x)"); raising("typed-field", "S(string(x))"; pre = "struct S; a::Int; end"); raising("typed-global", "global GL = string(x)"; pre = "GL::Int = 1")
raising("setindex", "v = [1]; v[1] = \"a\""); raising("array-lit", "Int[\"a\"]"); raising("getindex", "v = [1]; v[\"a\"]"); raising("string-index", "\"abc\"[:a]"); raising("dotcall", "[1] .+ [\"a\"]"); raising("kwbase", "sort([1]; by = 1)"); raising("splat", "+((1, \"a\")...)")
raising("ref-opaque", "Ref{Int}(\"a\")"); raising("cfun", "ccall(:abs, Cint, (Cint,), \"a\")"); raising("destructure", "a, b = 1, 2; (c, d) = :a"); raising("cat", "[1 2; 3 :a][4] + 1")
