sed -E 's/TraitWorld\.StandIns\.Opaque_([0-9]+)_under_([A-Za-z]{1,14})[A-Za-z0-9]*/S\1_\2/g; s/TraitWorld\.Opaque\{([0-9]+)\}/S\1/g'
