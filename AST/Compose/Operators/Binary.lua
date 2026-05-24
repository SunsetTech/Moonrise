local Transform = require"Moonrise.Adapt.Transform"
local Lenses = require"Moonrise.AST.Lenses"
local Tokenized = require"Moonrise.AST.Compose.Tokenized"

local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Compose.Operators.Binary.__Instance: Moonrise.AST.Compose.Operators.Binary
---@overload fun()

---@class Moonrise.AST.Compose.Operators.Binary: Adapt.Transform.Dynamic
---@field Type unknown
---@field LHS Moonrise.AST.Lenses.LHS
---@field Pattern Adapt.Transform.Base
---@field RHS Adapt.Transform.Base
---@overload fun(Type: unknown, LHS: Moonrise.AST.Lenses.LHS, Pattern: Adapt.Transform.Base, RHS: Adapt.Transform.Base): Moonrise.AST.Compose.Operators.Binary.__Instance 
local Binary = OOP.Declarator.Shortcuts(
	"Moonrise.AST.Compose.Operators.Binary", {
		Transform.Dynamic
	}
)

---@param Instance Moonrise.AST.Compose.Operators.Binary
---@param Type unknown
---@param LHS Moonrise.AST.Lenses.LHS
---@param Pattern Adapt.Transform.Base
---@param RHS Adapt.Transform.Base
function Binary:Initialize(Instance, Type, LHS, Pattern, RHS)
	Instance.Type = Type
	Instance.LHS = LHS
	Instance.Pattern = Pattern
	Instance.RHS = RHS
		Transform.Dynamic:Initialize(Instance, "omitted", LHS, Pattern, RHS)
end

function Binary:Generate()
	return Tokenized{
		Transform.Success(true) / self.LHS.Get / Lenses.Named"LHS",
		self.Pattern / Lenses.Named"Pattern",
		self.RHS / Lenses.Named"RHS"
	} / Lenses.Node(self.Type)

end

Binary.__pretty = Transform.Dynamic.__pretty

return Binary
