# a package that makes a type of A's a member
module KrD
using TraitWorld, KrA
@implement KrA.Shape KrA.Lone
end
