# the recheck of 4cdd2d5 (E-840): calls whose result the check does not know: a run raises NotFullyTypedError in strict mode.
A[] = ""
E1(ex) = "function e(x::Int)::Int\n    $ex\n    return 0\nend"
i(n, ex; pre = "", want = :pass) = c("u-" * n, want, pre * "\n" * E1(ex), "e(1)")
O = "o(y) = y + 1"
i("latest-ok", "Base.@invokelatest o(x)"; pre = O); i("latest-fn-ok", "Base.invokelatest(o, x)"; pre = O); i("latest-bad", "Base.@invokelatest o(\"a\")"; pre = O, want = :refuse)
i("latest-gr-base", "Base.@invokelatest abs(x)"); i("latest-kw", "Base.invokelatest(sort, [x]; rev = true)")
i("world-ok", "Base.invoke_in_world(Base.get_world_counter(), o, x)"; pre = O)
i("world-julia", "Base.invoke_in_world(Base.get_world_counter(), abs, x)"); i("kw-ok", "invoke(sort, Tuple{Any}, [3, x]; rev = true)")
i("super-show", "Base.@invoke show(devnull::IO, x::Any)"); i("pk-union", "f = x > 0 ? sin : cos; f(1.0)")
i("call-in-base", "Core._call_latest(o, x)"; pre = O)
c("u-callable", :refuse, "struct V; end\nexport V\n(v::V)(i::Tuple{Vararg{Int}})::Int = push!(Int[], \"x\")[1]\ne(x::Int)::Int = x", "V()((1, 1))")
c("u-callable-ok", :pass, "struct V; end\nexport V\n(v::V)(i::Tuple{Int})::Int = 1\ne(x::Int)::Int = x", "V()((1,))")
c("u-callable-int", :refuse, "struct V; end\nexport V\n(v::V)(i::Int)::Int = push!(Int[], \"x\")[1]\ne(x::Int)::Int = x", "V()(1)")
c("u-callable-va", :refuse, "struct V; end\nexport V\n(v::V)(i::Int...)::Int = push!(Int[], \"x\")[1]\ne(x::Int)::Int = x", "V()(1)")
