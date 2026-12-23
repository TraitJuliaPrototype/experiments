module NUseMem   # m440: the same with the membership of another package there
using TraitWorld, NTypes, NMem
shape(T) = (fieldtypes(T), sizeof(T), isbitstype(T), Base.elsize(Vector{T}))
make(x::HT) = Node{HT}(Fi{HT}(x)).v.x.x
tree(x::HT) = (t = Tree{HT}(Tree{HT}[], Fi{HT}(x)); Tree{HT}([t], nothing).kids[1].leaf.x.x)
vec(x::HT) = (v = Vector{Node{HT}}(undef, 2); v[2] = Node{HT}(Fi{HT}(x)); sizeof(v) + v[2].v.x.x)
dyn(x::HT) = Node{Base.inferencebarrier(HT)}(Fi{HT}(x)).v.x.x
isnode(x) = x isa Node{HT}
const HELD = Node{HT}; const HELDTREE = Tree{HT}; const V = Node{HT}(Fi{HT}(HT(7)))
for f in (make, tree, vec, dyn, isnode); f(HT(1)); precompile(f, (HT,)); end
end
