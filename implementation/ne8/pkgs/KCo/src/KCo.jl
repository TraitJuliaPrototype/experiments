# ne8: a method of KC's `gen` at Int, from a package KC2 does not know; loaded before KC2 or after it.
module KCo
import KC
KC.gen(x::Int) = "from KCo"
end
