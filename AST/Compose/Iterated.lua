local Transform = require"Moonrise.Adapt.Transform"
local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Compose.Iterated.__Instance: Moonrise.AST.Compose.Iterated
---@overload fun()

---@class Moonrise.AST.Compose.Iterated: Adapt.Transform.Dynamic
---@field LHS Moonrise.AST.Lenses.LHS
---@field Anchor Adapt.Transform.Base
---@field Recurse Adapt.Transform.Base
---@field N integer?
---@overload fun(LHS: Moonrise.AST.Lenses.LHS, Anchor:Adapt.Transform.Base, Recurse:Adapt.Transform.Base, N: integer?): Moonrise.AST.Compose.Iterated.__Instance
local Iterated = OOP.Declarator.Shortcuts(
	"Moonrise.AST.Compose.Iterated", {
		Transform.Dynamic
	}
)

---@param Instance Moonrise.AST.Compose.Iterated
---@param LHS Moonrise.AST.Lenses.LHS
---@param Anchor Adapt.Transform.Base
---@param Recurse Adapt.Transform.Base
---@param N integer?
function Iterated:Initialize(Instance, LHS, Anchor, Recurse, N)
	Instance.LHS = LHS
	Instance.Anchor = Anchor
	Instance.Recurse = Recurse
	Instance.N = N
		Transform.Dynamic:Initialize(Instance, LHS, Anchor, Recurse, N)
end

---@return Adapt.Transform.Sequence
function Iterated:Generate()
	return Transform.Sequence{
		self.Anchor / self.LHS.Set; 
		(
			self.N ~= nil
			and Transform.Atleast(self.N, self.Recurse / self.LHS.Set)
			or Transform.All(self.Recurse / self.LHS.Set)
		);
		Transform.Success(true) / self.LHS.Get;
	}
end

Iterated.__pretty = Transform.Dynamic.__pretty

return Iterated
