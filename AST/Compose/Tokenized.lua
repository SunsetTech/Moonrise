---@diagnostic disable:trailing-space
local Transform = require"Moonrise.Adapt.Transform"
local Copy = require"Moonrise.Tools.Copy"
local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Compose.Tokenized.__Instance: Moonrise.AST.Compose.Tokenized
---@overload fun()

---@class Moonrise.AST.Compose.Tokenized: Adapt.Transform.Dynamic
---@field Elements Adapt.Transform.Base[]
---@field Separator Adapt.Transform.Base?
---@overload fun(Elements: Adapt.Transform.Base[], Separator: Adapt.Transform.Base?): Moonrise.AST.Compose.Tokenized.__Instance
local Tokenized = OOP.Declarator.Shortcuts(
	"Moonrise.AST.Compose.Tokenized", {
		Transform.Dynamic
	}
)

---@param Instance Moonrise.AST.Compose.Tokenized
---@param Elements Adapt.Transform.Base[]
---@param Separator Adapt.Transform.Base?
function Tokenized:Initialize(Instance, Elements, Separator)
	assert(#Elements > 0, "Need atleast one pattern")
	Instance.Elements = Elements
	Instance.Separator = Separator or Transform.Jump"__Ignore"
		Transform.Dynamic:Initialize(Instance, Elements, Separator)
end

function Tokenized:Generate()
	local Pattern = Transform.Sequence{self.Elements[1]}
	
	for Index = 2, #self.Elements do
		local Item = self.Elements[Index]
		table.insert(Pattern.Children, Copy.Value(self.Separator))
		table.insert(Pattern.Children, Item)
	end
	
	return Pattern
end

Tokenized.__pretty = Transform.Dynamic.__pretty

return Tokenized
