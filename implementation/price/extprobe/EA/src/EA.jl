# EA depends on EB; EB has an extension for EA. EA's own image is written before the extension can be loaded.
module EA
using EB
struct T end
g(t::T) = EB.f(t)
g(T())
precompile(g, (T,))
end
