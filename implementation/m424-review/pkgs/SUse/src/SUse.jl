module SUse   # m424-review (E-824): calls folded into the image, whose method the value behind an abstract field decides
using TraitWorld, SSet, SMem
@noinline h(b) = kk(b.v); @noinline hn(@nospecialize b) = kk(b); @noinline ht(b) = kt(b.v); @noinline hp(b) = kk(last(b))
boxed() = h(Box(HT(1))); nospec() = hn(HT(1)); typ() = ht(Box(HT)); pair() = hp(Pair{Symbol,Any}(:a, HT(1)))
several() = (D{Nothing,HT}; 2)
const FS = (boxed, nospec, typ, pair, several)
for f in FS; try f() catch end; precompile(f, ()); end
end
