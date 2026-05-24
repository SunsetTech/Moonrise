local OOP = require"Moonrise.OOP"

local Object = require"Moonrise.Pool.Object";

local Optimizable = OOP.Declarator.Shortcuts(
	"Moonrise.Pool.Optimizable", {
		Object
	}
)

function Optimizable:Create(...)
	local New = Object.Create(self, ...)
	New:Optimize()
	return New
end

return Optimizable
