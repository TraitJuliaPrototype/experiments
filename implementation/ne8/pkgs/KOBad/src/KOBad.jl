# ne8: a later method of KP's `helper` that changes what `pick` returns at Int, and `classify` what `kind` does (a pirate's).
module KOBad
import KP
KP.helper(x::Int) = "an int"
KP.classify(x::Int) = "an int"
end
