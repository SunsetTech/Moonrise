local OOP = require"Moonrise.OOP"

local Base = require"Moonrise.Pool.Base"

local Object = OOP.Declarator.Shortcuts(
	"Moonrise.Pool.Object", {
		Base
	}
)

function Object:Initialize(Instance, Class)
		Base:Initialize(Instance)
	Instance.Class = Class
end

function Object:Create(...)
	local New = self.Class(...)
	return New
end

function Object:Prepare(Reused, ...)
	Reused:Reinitialize(...)
end

return Object
