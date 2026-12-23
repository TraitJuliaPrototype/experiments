module NUse   # m440: code compiled, and types kept, in an image while HT is no member of Q
using TraitWorld, NTypes
shape(T) = (fieldtypes(T), sizeof(T), isbitstype(T), Base.elsize(Vector{T}))
make(x::HT) = Node{HT}(Fi{HT}(x)).v.x.x
tree(x::HT) = (t = Tree{HT}(Tree{HT}[], Fi{HT}(x)); Tree{HT}([t], nothing).kids[1].leaf.x.x)
vec(x::HT) = (v = Vector{Node{HT}}(undef, 2); v[2] = Node{HT}(Fi{HT}(x)); sizeof(v) + v[2].v.x.x)
dyn(x::HT) = Node{Base.inferencebarrier(HT)}(Fi{HT}(x)).v.x.x
isnode(x) = x isa Node{HT}
const HELD = held(Node); const HELDTREE = held(Tree)            # the types, made while HT is no member
for f in (make, tree, vec, dyn, isnode); try f(HT(1)) catch end; precompile(f, (HT,)); end
end
