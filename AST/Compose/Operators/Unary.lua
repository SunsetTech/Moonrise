local Transform = require"Moonrise.Adapt.Transform"
local Lenses = require"Moonrise.AST.Lenses"
local Tokenized = require"Moonrise.AST.Compose.Tokenized"

local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Compose.Operators.Unary.__Instance: Moonrise.AST.Compose.Operators.Unary
---@overload fun()

---@class Moonrise.AST.Compose.Operators.Unary: Adapt.Transform.Dynamic
---@field Type unknown
---@field Pattern Adapt.Transform.Base
---@field RHS Adapt.Transform.Base
---@overload fun(Type: unknown, Pattern: Adapt.Transform.Base, RHS: Adapt.Transform.Base): Moonrise.AST.Compose.Operators.Unary.__Instance 
local Unary = OOP.Declarator.Shortcuts(
	"Moonrise.AST.Compose.Operators.Unary", {
		Transform.Dynamic
	}
)

---@param Instance Moonrise.AST.Compose.Operators.Unary
---@param Type unknown
---@param Pattern Adapt.Transform.Base
---@param RHS Adapt.Transform.Base
function Unary:Initialize(Instance, Type, Pattern, RHS)
	Instance.Type = Type
	Instance.Pattern = Pattern
	Instance.RHS = RHS
		Transform.Dynamic:Initialize(Instance)--, Type, Pattern, RHS)
end

function Unary:Generate()
	return Tokenized{
		self.Pattern / Lenses.Named"Pattern",
		self.RHS / Lenses.Named"RHS"
	} / Lenses.Node(self.Type)

end

Unary.__pretty = Transform.Dynamic.__pretty

return Unary
