local Structure = require"Moonrise.Structure"
local Execution = require"Moonrise.Adapt.Execution"
local OOP = require"Moonrise.OOP"

---@param StopTypes Moonrise.AST.Node[]?
---@param SkipTypes Moonrise.AST.Node[]?
---@param Node Moonrise.AST.Node
---@param Into Moonrise.AST.Node[]
---@return Moonrise.AST.Node
local function Unzip(StopTypes, SkipTypes, Node, Into)
	if not Node then
		error""
	end
	for _, StopType in ipairs(StopTypes or {}) do
		if OOP.Reflection.Type.Of(StopType, Node) then
			return Node
		end
	end
	local Skip = false
	for _, SkipType in ipairs(SkipTypes or {}) do
		if OOP.Reflection.Type.Of(SkipType, Node) then
			Skip = true
		end
	end
	if not Skip then
		table.insert(Into, 1, Node)
	end
	local Result = Unzip(StopTypes, SkipTypes, Node:GetElement"LHS", Into)
	return Result
end

local function Raise(_, Recurse)
	local Success, Result = Recurse()
	if Success then
		return true, Result[3]
	end;
	return false
end;

local function Lower(self, Recurse, _, Argument)
	local Original = {
		[1] = nil;
		[2] = Execution.Bubble.Form();
		[3] = Argument;
	}
	Original[1] = Unzip(self.Instance.StopTypes, self.Instance.SkipTypes, Original[3], Original[2])
	local Success, Result = Recurse(Original)
	return Success, Result
end;

local Recursive = OOP.Declarator.Shortcuts"Moonrise.AST.Lenses.Recursive"

function Recursive:Initialize(Instance, StopTypes, SkipTypes)
	Instance.StopTypes = StopTypes
	Instance.SkipTypes = SkipTypes
	Instance.Raise = Structure.Functor({Instance = Instance}, Raise)
	Instance.Lower = Structure.Functor({Instance = Instance}, Lower)
	Instance.__DebugName = "Moonrise.AST.Lenses.Recursive"
end

return Recursive
