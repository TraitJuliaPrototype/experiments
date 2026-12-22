# E-784: can a program make `Any` a member of a set?
using TraitWorld
@trait Foo{} begin end
for f in (() -> @eval(@implement Foo Any), () -> @eval(@implement Foo T where {T}))
    try; Base.invokelatest(f); println("accepted: Any <: Foo is ", Base.invokelatest(<:, Any, Foo)); catch e; println("refused: ", first(sprint(showerror, e), 200)); end
end
