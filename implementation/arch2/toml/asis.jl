# E-945, step 1: the TOML printer as it stands, in a checked module, every function of it public
module TOMLHost
import Base.TOML: isvalid_barekey_char
module Printer
using TraitWorld; @warn_not_fully_typed @trait_module
public print_toml_escaped, is_valid_toml_value, printkey, to_toml_value, printvalue, print_inline_table, is_table, is_array_of_tables, is_tabular, print_table, print
include(Main.TOMLSRC)
end
end
