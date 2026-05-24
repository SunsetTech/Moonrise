local Compatibility = require"Moonrise.Compatibility"
if Compatibility.Version.LuaJIT.Is() then
	require"table.new"
	require"table.clear"
end

local OOP = require"Moonrise.OOP"
local Base = require"Moonrise.Pool.Base"

local Table = OOP.Declarator.Shortcuts(
	"Moonrise.Pool.Table", {
		Base
	}
)

function Table:Create(TableSize, HashSize)
	local Object = {}
	if Compatibility.Version.LuaJIT.Is() then
		Object = table.new(TableSize, HashSize)
	else
		Object = {}
	end
	return Object
end

function Table:Prepare(Object)
	if Compatibility.Version.LuaJIT.Is() then
		table.clear(Object)
	else
		for Index in pairs(Object) do -- TODO: I think this isn't actually correct
			Object[Index] = nil
		end
	end
end

return Table
