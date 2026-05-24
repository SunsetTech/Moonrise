local Transform = require"Moonrise.Adapt.Transform"
local Lenses = require"Moonrise.AST.Lenses"
local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Compose.Operators.Operand: Adapt.Transform.Dynamic
---@field BinaryTargets string[]
---@field BinaryTypes table[]
---@field UnaryTarget string
---@field UnaryType table
local Operand = OOP.Declarator.Shortcuts(
	"Moonrise.AST.Compose.Operators.Operand", {
		Transform.Dynamic
	}
)

---@param Instance Moonrise.AST.Compose.Operators.Operand
---@param BinaryTargets string[]
---@param BinaryTypes table[]
---@param UnaryTarget string
---@param UnaryType table
function Operand:Initialize(Instance, BinaryTargets, BinaryTypes, UnaryTarget, UnaryType)
	Instance.BinaryTargets = BinaryTargets
	Instance.BinaryTypes = BinaryTypes
	Instance.UnaryTarget = UnaryTarget
	Instance.UnaryType = UnaryType
		Transform.Dynamic:Initialize(Instance, BinaryTargets, "omitted", UnaryTarget, "omitted")
end

function Operand:Generate()
	local Set = Transform.Select{}
	local Types = {}
	for Index, Target in ipairs(self.BinaryTargets) do
		table.insert(Set.Children, Transform.Jump(Target))
		table.insert(Types, self.BinaryTypes[Index])
	end
	table.insert(Set.Children, Transform.Jump(self.UnaryTarget))
	table.insert(Types, self.UnaryType)
	return Set / Lenses.Classify(Types)
end

Operand.__pretty = Transform.Dynamic.__pretty

return Operand
