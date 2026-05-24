local Structure = require"Moonrise.Structure"
local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Lenses.LHS.Set: Moonrise.AST.Lenses.LHS.Set.__Class
---@overload fun()

---@class Moonrise.AST.Lenses.LHS.Set.__Class: Adapt.Transform.Lens.Definition
---@field Key Moonrise.Structure.UniqueKey
---@overload fun(Key: Moonrise.Structure.UniqueKey): Moonrise.AST.Lenses.LHS.Set
local Set = OOP.Declarator.Shortcuts"Moonrise.AST.Lenses.LHS.Set"

---@param self {Instance: Moonrise.AST.Lenses.LHS.Set}
---@param CurrentState Adapt.Execution.State
---@return boolean
---@return any
local function Raise(self, Recurse, _, _, CurrentState)
	local Success, Result = Recurse()
	if Success then
		CurrentState:SetData(self.Instance.Key, Result)
		return true, Result
	end
	return false
end;

---@param self {Instance: Moonrise.AST.Lenses.LHS.Set}
---@param Argument any
---@param CurrentState Adapt.Execution.State
---@return boolean
---@return any
local function Lower(self, Recurse, _, Argument, CurrentState)
	local Success, Result = Recurse(Argument)
	if Success then
		CurrentState:SetData(self.Instance.Key, Argument)
	end
	return Success, Result
end;

---@param Instance Moonrise.AST.Lenses.LHS.Set
---@param Key Moonrise.Structure.UniqueKey
function Set:Initialize(Instance, Key)
	Instance.Key = Key
	Instance.Raise = Structure.Functor({Instance = Instance}, Raise)
	Instance.Lower = Structure.Functor({Instance = Instance}, Lower)
	Instance.__DebugName = "Moonrise.AST.Lenses.LHS.Set"
end

return Set

