local Compatibility = require"Moonrise.Compatibility"
if Compatibility.Version.LuaJIT.Is() then
	require"table.new"
	require"table.clear"
end

local OOP = require"Moonrise.OOP"
local Base = require"Moonrise.Pool.Base"

local Array = OOP.Declarator.Shortcuts(
	"Moonrise.Pool.Array", {
		Base
	}
)

function Array:Create(Size)
	local Object = {}
	if Compatibility.Version.LuaJIT.Is() then
		Object = table.new(Size, 0)
	else
		Object = {}
	end
	return Object
end

function Array:Prepare(Object)
	if Compatibility.Version.LuaJIT.Is() then
		table.clear(Object)
	else
		for Index = #Object, 1, -1 do
			--table.remove(Object, Index)
			Object[Index] = nil
		end
	end
end

return Array
