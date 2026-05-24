local Structure = require"Moonrise.Structure"
local Wrapper = require"Moonrise.Adapt.Transform.Select.Wrapper"
local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Lenses.Classify.__Instance: Moonrise.AST.Lenses.Classify
---@overload fun()

---@class Moonrise.AST.Lenses.Classify: Adapt.Transform.Lens.Definition
---@field Types unknown[]
---@overload fun(Types: unknown[]): Moonrise.AST.Lenses.Classify.__Instance
local Classify = OOP.Declarator.Shortcuts"Moonrise.AST.Lenses.Classify"

---@param self {Instance: Moonrise.AST.Lenses.Classify.__Instance}
---@param Recurse function
---@return boolean
---@return any
local function Raise(self, Recurse)
	-- NOTE: convert a which to it's inner result, nothing complicated here
	local Success, Result = Recurse()
	if Success then
		---@cast Result Adapt.Transform.Select.Wrapper
		if not OOP.Reflection.Type.Of(self.Instance.Types[Result.Which], Result.Value) then
			print(OOP.Reflection.Type.Name(Result.Value) .." not ".. self.Instance.Types[Result.Which].__type)
			return false
		end
		return true, Result.Value
	end
	return false
end

---@param self {Instance: Moonrise.AST.Lenses.Classify.__Instance}
---@param Recurse function
---@param _ unknown
---@param Argument any
---@return boolean
---@return any
local function Lower(self, Recurse, _, Argument)
	-- NOTE: Figure out which slot the argument goes in by checking if it's a base or derived type of a given slot type
	for Index, Type in ipairs(self.Instance.Types) do
		if OOP.Reflection.Type.Of(Type, Argument) then
			local Success, Result = Recurse(Wrapper(Index, Argument))
			return Success, Result
		end
	end
	return false
end

---@param Instance Moonrise.AST.Lenses.Classify.__Instance
---@param Types unknown[]
function Classify:Initialize(Instance, Types)
	Instance.Types = Types
	Instance.Raise = Structure.Functor({Instance = Instance}, Raise)
	Instance.Lower = Structure.Functor({Instance = Instance}, Lower)
	Instance.__DebugName = "Moonrise.AST.Lenses.Classify"
end

return Classify
