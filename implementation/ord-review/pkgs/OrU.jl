module OrU; import OrP, OrF; struct V end; OrP.leaf(::V) = 3; OrF.fl(::V) = 4; OrP.call(f, x::V, n) = 9; end
