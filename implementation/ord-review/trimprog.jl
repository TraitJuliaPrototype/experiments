# trimprog.jl: recursions over both policies (facts through plain higher-order code, `sum` and a boundary), as a program for a trimmed build.
module TP; @noinline call(f, x, n) = f(x, n); inl(f, x, n) = f(x, n); @eval bnd(f, x, n) = ($(Expr(:meta, :facts_boundary)); f(x, n)); end
module TF; Base.Experimental.@compiler_options facts = true; import ..TP
r(x, n) = n <= 0 ? x : TP.call(r, x, n - 1) + TP.bnd(q, x, n - 1); q(x, n) = n <= 0 ? x + x : TP.inl(r, x, n - 1)
s(x, n) = n <= 0 ? x : sum(i -> s(x, n - 1), (1, 2)) + x; ev(n) = n == 0 ? true : TP.call((x, k) -> od(k), 1, n - 1); od(n) = n == 0 ? false : TP.bnd((x, k) -> ev(k), 1, n - 1); end
prog() = (println(Core.stdout, TF.r(1, 5)); println(Core.stdout, TF.s(2, 4)); println(Core.stdout, TF.ev(7)); println(Core.stdout, Int(TF.r(1.5, 3) * 2)); println(Core.stdout, TF.s(1, 3)))
function @main(args::Vector{String})::Cint; prog(); return 0; end
