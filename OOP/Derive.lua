---@diagnostic disable:trailing-space
local Tools ={
	Table = require"Moonrise.Tools.Table";
	Copy = require"Moonrise.Tools.Copy";
	Misc = require"Moonrise.Tools.Misc";
}
local Functional = {
	Basic = require"Moonrise.Functional.Basic";
}

---@type Tools.Copy.Value.Flags
---@diagnostic disable-next-line:missing-fields
local MetatableCopyFlags = {}
---@diagnostic disable-next-line:missing-fields
MetatableCopyFlags.Tables = {}
MetatableCopyFlags.Tables.CopyValues = false;
MetatableCopyFlags.Tables.CopyKeys = false;
MetatableCopyFlags.CopyTables = true
---@diagnostic disable-next-line:missing-fields
MetatableCopyFlags.Tables.Definition = {}
MetatableCopyFlags.Tables.Definition.Flags = MetatableCopyFlags.Tables
MetatableCopyFlags.Tables.Definition.Mode = "Reference"
MetatableCopyFlags.Tables.Values = MetatableCopyFlags
MetatableCopyFlags.CopyFunctions = false
---@diagnostic disable-next-line:missing-fields
MetatableCopyFlags.Functions = {}
MetatableCopyFlags.Functions.Upvalues = "Copy"
MetatableCopyFlags.Functions.Values = MetatableCopyFlags
MetatableCopyFlags.CopyObjects = false
MetatableCopyFlags.Override = {}
MetatableCopyFlags.SkipCache = false

---Creates a new class derived from the classes listed in Inherits and with members defined by Static and Dynamic, Linked via Linker
---Note: Precedence in descending order
---1. Members defined in Static
---2. Members generated from Dynamic
---3. Members generated from Inherit.\_\_link
---4. Members defined in Inherit
--- @param Name string The name of the type
--- @param Inherits table? List of classes from which to inherit
--- @param Static table? Statically linked metamethods
--- @param Dynamic table? Dynamically linked metamethods
--- @param Linker (fun(static: table, dynamic: table|nil): table)? Linker class to use for linking
--- @return table Class The created derived class
local Derive = function(Name, Inherits, Static, Dynamic, Linker)
	local Class = Static and Tools.Copy.Value(Static, MetatableCopyFlags) or {}
	Inherits = Inherits or {}
	
	Class.__type = Name
	Class.__inherits = Inherits or {}
	Class.__link = Linker and Linker(Class, Dynamic) or Functional.Basic.Return
	Class:__link()
	
	for _, Inherit in pairs(Inherits) do
		local Members = Tools.Table.Merge(
			{}, 
			Inherit,
			Inherit.__link(Class, {})
		)
		for Key, Member in pairs(Members) do 
			if Class.__link ~= Functional.Basic.Return and Inherit.__link ~= Functional.Basic.Return then --I forget why I compare both
				Class.__link.Generators[Key] = Class.__link.Generators[Key] or Inherit.__link.Generators[Key]
			end
			Class[Key] = Class[Key] or Member
		end
	end
	
	return Class
end

return Derive
