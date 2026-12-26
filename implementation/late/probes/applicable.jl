# `applicable(f, h.x)` where a constant-propagated call knows the field's type and the callee by itself does not: does the caller follow a method defined later? f has n methods before.   julia applicable.jl
struct Fld; x::Any; end
for n in 0:5
    f = Symbol(:f, n); d = Symbol(:d, n); e = Symbol(:e, n); H = Symbol(:H, n); @eval struct $H end; @eval function $f end
    for T in (:Int, :String, :Char, :Float64, :Symbol)[1:n]; @eval $f(::$T) = 1; end
    @eval @noinline $d(h::Fld) = applicable($f, h.x); @eval $e(x) = $d(Fld(x)); @eval $e($H())
    @eval $f(::$H) = 2
    println(n, " methods before: ", @eval($e($H())), "; right: true")
end
