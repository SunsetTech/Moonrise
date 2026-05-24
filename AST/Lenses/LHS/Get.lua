local Structure = require"Moonrise.Structure"
local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Lenses.LHS.Get: Moonrise.AST.Lenses.LHS.Get.__Class
---@overload fun()

---@class Moonrise.AST.Lenses.LHS.Get.__Class: Adapt.Transform.Lens.Definition
---@field Key Moonrise.Structure.UniqueKey
---@overload fun(Key: Moonrise.Structure.UniqueKey): Moonrise.AST.Lenses.LHS.Get
local Get = OOP.Declarator.Shortcuts"Moonrise.AST.Lenses.LHS.Get"

---@param self {Instance: Moonrise.AST.Lenses.LHS.Get}
---@param CurrentState Adapt.Execution.State
---@return boolean
---@return any
local function Raise(self, _, _, _, CurrentState)
	local Data = CurrentState:GetData(self.Instance.Key)
	if Data == nil then
		error()
		return false
	end
	return true, Data
end;

---@param self {Instance: Moonrise.AST.Lenses.LHS.Get}
---@param Argument any
---@param CurrentState Adapt.Execution.State
---@return boolean
---@return any
local function Lower(self, _, _, Argument, CurrentState)
	local Current = CurrentState:GetData(self.Instance.Key)
	if Current == Argument then
		return true, Argument
	end
	return false
end;

---@param Instance Moonrise.AST.Lenses.LHS.Get
---@param Key Moonrise.Structure.UniqueKey
function Get:Initialize(Instance, Key)
	Instance.Key = Key
	Instance.Raise = Structure.Functor({Instance = Instance}, Raise)
	Instance.Lower = Structure.Functor({Instance = Instance}, Lower)
	Instance.__DebugName = "Moonrise.AST.Lenses.LHS.Get"
end

return Get
