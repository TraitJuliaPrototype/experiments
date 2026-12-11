# Open issue 279: which generic Base calls at an open variable pass the package check and list a type test in Base's
# code at an abstract type (a test another package's type declared under it would turn)?
using TraitWorld
module M
using TraitWorld
@warn_not_fully_typed @trait_module
cands = [:(x == x), :(isequal(x, x)), :(hash(x)), :(copy(x)), :([x]), :(fill(x, 2)), :(Ref(x)), :(Some(x)),
         :(string(x)), :(repr(x)), :(isreal(x)), :(float(x)), :(real(x)), :(oneunit(x)), :(convert(Any, x)),
         :(promote(x, x)), :(x in (x,)), :(isempty(x)), :(length(x)), :(iszero(x)), :(isone(x)), :(sign(x)),
         :(Base.Broadcast.broadcastable(x)), :(vcat(x, x)), :(tuple(x)), :(isnan(x)), :(isfinite(x)), :(abs(x)),
         :(Base.inferencebarrier(x)), :(sizeof(x)), :(print(devnull, x)), :(show(devnull, x)), :(summary(x)),
         :(collect(x)), :(first(x)), :(Iterators.repeated(x, 2)), :(Base.to_index(x)), :(Base.unsafe_convert(Any, x)),
         :(nameof(typeof(x))), :(eltype(x)), :(ndims(x)), :(size(x)), :(axes(x)), :(keys(x)), :(values(x)), :(only([x]))]
for (i, c) in enumerate(cands)
    nm = Symbol(:c, i)
    @eval export $nm
    @eval $nm(x::T) where {T} = ($c; nothing)
end
end
r = check_fully_typed(M; own = true)
for c in r.methods
    tests = filter(x -> occursin("type test", x) || occursin("test by methods", x), c.rests_on)
    isempty(tests) && continue
    i = parse(Int, string(c.method.name)[2:end])
    println(c.method.name, "  ", M.cands[i], "  faults ", length(c.faults))
    foreach(t -> println("    ", t), tests[1:min(end, 4)])
    foreach(f -> println("    FAULT ", first(f.what, 150)), c.faults[1:min(end, 2)])
end
