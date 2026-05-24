---@diagnostic disable:trailing-space
local Definition = require"Moonrise.OOP.Declarator.Definition"
local Linker = require"Moonrise.OOP.Class.Linker"

return function(Name, Inherits, Static, Dynamic, Types)
	Types = {
		Declarator = Types.Declarator or Definition;
		Linker = Types.Linker or Linker;
	}
	
	---@type table
	local Derived = Types.Declarator(Name, Inherits, Static, Dynamic, Types.Linker)
	
	return 
		Derived, 
		Derived.__members, Types.Stash(Derived),
		Derived.__parents, table.unpack(Derived.__inherits)
end
