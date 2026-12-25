# a set that still grows after the last round: to be refused, with the set's name
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog; n::Int; end
legs(d::Dog)::Int = d.n
@implement Animal Dog
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; end
legs(p::Cat{T}) where {T} = 60
@implement Animal Cat{T} where {T}
loud(d::Dog) = d.n; loud(d::Pet) = 41; loud(d::Cat) = 61
mutable struct Held; a::Animal; end
const KEEP = Ref{Animal}(Dog(1))
struct L{N}; end
legs(p::L{N}) where {N} = N
@implement Animal L{N} where {N}
step(d::Dog)::Animal = L{1}()
step(p::Pet)::Animal = Dog(1); step(p::Cat)::Animal = Dog(1)
step(p::L{1})::Animal = L{2}()
step(p::L{2})::Animal = L{3}()
step(p::L{3})::Animal = L{4}()
step(p::L{4})::Animal = L{5}()
step(p::L{5})::Animal = L{6}()
step(p::L{6})::Animal = L{7}()
step(p::L{7})::Animal = L{8}()
step(p::L{8})::Animal = L{9}()
step(p::L{9})::Animal = L{10}()
step(p::L{10})::Animal = L{11}()
step(p::L{11})::Animal = L{12}()
step(p::L{12})::Animal = L{13}()
step(p::L{13})::Animal = L{14}()
step(p::L{14})::Animal = L{15}()
step(p::L{15})::Animal = L{16}()
step(p::L{16})::Animal = L{17}()
step(p::L{17})::Animal = L{18}()
step(p::L{18})::Animal = L{19}()
step(p::L{19})::Animal = L{20}()
step(p::L{20})::Animal = Dog(1)
loud(p::L{N}) where {N} = 100 + N
run_(n::Int) = (a = Ref{Animal}(Dog(1)); for i in 1:n+15; a[] = step(a[]); end; loud(a[]))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
