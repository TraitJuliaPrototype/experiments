# no pirate: the extension belongs to EB, whose function f is, and names its trigger EA
module EBEAExt
using EA, EB
EB.f(::EA.T) = 2
end
