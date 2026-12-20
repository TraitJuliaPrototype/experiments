# W-195a review: open issue 308 (a)'s callee in a package, so that its compileable instance comes from the package's
# image: does the record oracle still see the dispatch below a fully typed caller?
module P308h
@noinline h(@nospecialize(f::Function), x) = f(x)
precompile(h, (Function, Float64))
end
