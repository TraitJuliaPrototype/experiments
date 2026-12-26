# Gate (W-164; traits §9; compiler §6.3, §7.4 "The check at the box"; lowering §9): `Callable{A, S}`'s contract is
# checked where a function enters and where it is boxed, by the library. A function given at `Callable{A, S}` is taken as it
# is: it has a method at `A`, else the `MethodError` of the call that passes it, and its result inferred at `A` is able to be
# an `S`, else a `TypeError`; `A` and `S` at the method's variables, fixed by the other arguments. Its calls are the
# function's own, not asserted, and so are a wrapper's (`compiled_for(f)`; GT-24). A library's entry that takes it as dynamic
# (`default_dynamic`) boxes it: a call of the box asserts its arguments to `A` (`MethodError`) and its result to `S`
# (`TypeError`), never converted, whether the result is returned or used, the function a constant of the caller or not.
# W-113's cases of `n8_callable.jl` that the box holds today; `w161/d2/gate.jl` (E-500) holds the others
# (a callable struct by its declaration, the box written out, a definition that ends no code).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n8_callable_box.jl
using TraitWorld
const cf = compiled_for                                # the wrapper, made in plain code
raises(E, f, args...) = try Base.invokelatest(f, args...); false catch e; e isa E end

module B
using TraitWorld
const C = Callable
form(f::C{Tuple{Int}, Int}) = f isa Dynamic ? :box : f isa TraitWorld.Compiled ? :wrapper : :plain
call1(f::C{Tuple{Int}, Int}) = f(1)
strresult(x::Int) = "s"
viaconst() = call1(strresult)                          # the function a constant of the caller
call2(f::C{Tuple{Float64}, Float64}, x::Float64) = f(x) + 1     # the result used, not returned
intresult(x::Float64) = 1
okresult(x::Float64) = 2x
wide(x) = 1
callwide(f::C{Tuple{Int}, Int}) = f(1.5)               # a call outside A
samet(f::C{Tuple{T}, T}, x::T) where {T} = f(x)        # A and S at the method's variable, fixed by x
retain(f::C{Tuple{T}, Bool}, xs::Vector{T}) where {T} = filter(f, xs)
# the same through an entry that takes the function as dynamic
box(f, A, S) = default_dynamic(C{A, S}, f)
eform(f) = form(box(f, Tuple{Int}, Int))
ecall1(f) = call1(box(f, Tuple{Int}, Int))
eviaconst() = ecall1(maybe)
maybe(x::Int) = Base.inferencebarrier("s")             # its result is not known where it enters
ecall2(f, x) = call2(box(f, Tuple{Float64}, Float64), x)
esamet(f, x::T) where {T} = samet(box(f, Tuple{T}, T), x)
ecallwide(f) = callwide(box(f, Tuple{Int}, Int))
unsure(x::Float64) = Base.inferencebarrier(1)
end


# a function is taken as it is, boxed where the entry says so
@assert B.form(abs) === :plain && B.call1(abs) == 1
@assert B.eform(abs) === :box && B.ecall1(abs) == 1
@assert B.form(cf(abs)) === :wrapper && B.call1(cf(abs)) == 1 && B.eform(cf(abs)) === :wrapper

# the signature checked where the function enters: the MethodError of the call that passes it
for f in (uppercase, cf(uppercase))
    e = try B.call1(f); nothing catch err; err end
    @assert e isa MethodError && e.f === B.call1 "refused at the call that passes it: $e"
end
@assert raises(MethodError, B.ecall1, uppercase) && raises(MethodError, B.ecall1, cf(uppercase)) "and where it is boxed"
@assert raises(MethodError, B.retain, uppercase, [1, 2]) "at the signature the other argument gives"
@assert B.retain(iseven, [1, 2, 3, 4]) == [2, 4]

# its result inferred at A is outside S: refused there (GT-24 (b))
@assert raises(TypeError, B.call1, B.strresult) && raises(TypeError, B.viaconst)
@assert raises(TypeError, B.call2, B.intresult, 1.0) && raises(TypeError, B.call2, cf(B.intresult), 1.0) "an Int is not converted to Float64"
@assert B.call2(B.okresult, 1.0) == 3.0 && B.call2(cf(B.okresult), 1.0) == 3.0
@assert B.samet(B.okresult, 1.0) == 2.0 && raises(TypeError, B.samet, B.intresult, 1.0) "S at the method's variable"

# a box's call: the result asserted to S, never converted, however it is used; the arguments to A
@assert raises(TypeError, B.ecall1, B.maybe) "returned"
@assert raises(TypeError, B.eviaconst) "the function a constant of the caller"
@assert raises(TypeError, B.ecall2, B.unsure, 1.0) "used, not returned"
@assert B.ecall2(B.okresult, 1.0) == 3.0 && B.esamet(B.okresult, 1.0) == 2.0 && raises(TypeError, B.esamet, B.unsure, 1.0)
@assert raises(MethodError, B.ecallwide, B.wide) "a call of the box outside A"

# a function's calls, and a wrapper's, are its own: asserted neither to A nor to S (GT-24)
@assert B.callwide(B.wide) == 1 && B.callwide(cf(B.wide)) == 1
@assert B.call1(B.maybe) == "s"

println("n8_callable_box: OK")
