local Structure = require"Moonrise.Structure"
local OOP = require"Moonrise.OOP"
local AST = {
	Named = require"Moonrise.AST.Named";
}

---@class Moonrise.AST.Lenses.Named: Adapt.Transform.Lens.Definition
---@field Name string
local Named = OOP.Declarator.Shortcuts"Moonrise.AST.Lenses.Named"

local function Raise(self, Recurse)
	local Success, Result = Recurse()
	return Success, AST.Named(self.Instance.Name, Result)
end

local function Lower(self, Recurse, _, Argument)
	--print(Argument.Name, self.Instance.Name)
	--assert(Argument.Name == self.Instance.Name)
	local Success, Result = Recurse(Argument.Value)
	return Success, Result
end

function Named:Initialize(Instance, Name)
	Instance.Name = Name
	Instance.Raise = Structure.Functor({Instance = Instance}, Raise)
	Instance.Lower = Structure.Functor({Instance = Instance}, Lower)
	Instance.__DebugName = "Moonrise.AST.Named.".. Name
end

return Named
