local Structure = require"Moonrise.Structure"
local OOP = require"Moonrise.OOP"
local Named = require"Moonrise.AST.Named"

---@class Moonrise.AST.Lenses.Node: Adapt.Transform.Lens.Definition
---@field NodeType {__type: string}
local Node = OOP.Declarator.Shortcuts"Moonrise.AST.Lenses.Node"

local function Raise(self, Recurse)
	local Success, Result = Recurse()
	if Success then
		return Success, self.Instance.NodeType(Result)
	else
		return false
	end
end

local function Lower(self, Recurse, _, Argument)
	assert(OOP.Reflection.Type.Of(self.Instance.NodeType, Argument), "help me")
	---@cast Argument Moonrise.AST.Node
	local OriginalArgument = {}
	for Index, Element in ipairs(Argument.Elements) do
		if Argument.IndexName[Index] then
			OriginalArgument[Index] = Named(Argument.IndexName[Index], Element)
		else
			OriginalArgument[Index] = Element
		end
	end
	if Argument.WasSingle then
		OriginalArgument = OriginalArgument[1]
	end
	local Success, Result = Recurse(OriginalArgument)
	return Success, Result
end

---@param Instance Moonrise.AST.Lenses.Node
---@param NodeType {__type: string}
function Node:Initialize(Instance, NodeType)
	Instance.NodeType = NodeType
	Instance.Raise = Structure.Functor({Instance = Instance}, Raise)
	Instance.Lower = Structure.Functor({Instance = Instance}, Lower)
	Instance.__DebugName = NodeType.__type
end

return Node
