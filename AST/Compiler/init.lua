---@diagnostic disable:trailing-space
local Stream = require"Moonrise.Stream"
local Map = require"Moonrise.Adapt.Execution.State.Map"
local Routers = require"Moonrise.AST.Compiler.Routers"
local Type = require"Moonrise.AST.Compiler.Type"
local Visit = require"Moonrise.AST.Compiler.Visit"
local Out = Stream.Formatter.Fancy(Stream.IO"out")

---@param From Moonrise.AST.Compiler.Type
---@param Into Moonrise.AST.Compiler.Type?
---@param Cache table<string, boolean>?
---@return Moonrise.AST.Compiler.Type
local function NormalizeChoices(From, Into, Cache)
	Into = Into or Type("Choice", {})
	Cache = Cache or {}
	for _, ChoiceType in ipairs(From.Parameters) do
		---@cast ChoiceType Moonrise.AST.Compiler.Type
		if ChoiceType.Name == "Choice" then
			NormalizeChoices(ChoiceType, Into, Cache)
		else
			if not Cache[tostring(ChoiceType)] then
				Cache[tostring(ChoiceType)] = true
				table.insert(Into.Parameters, ChoiceType)
			end
		end
	end
	return Into
end

---@param GrammarModule string
---@param OutputPath string
local function Main(GrammarModule, OutputPath)
	local Grammar = require(GrammarModule or error"Provide Grammar Module")
	local Maps = Map()
	Maps:Link(Grammar)
	
	---@class Moonrise.AST.Compiler.Propagate.State.Scope
	---@field Type table<Moonrise.Structure.UniqueKey, Moonrise.AST.Compiler.Type>
	---@field Inferred table<Adapt.Transform.Base, Moonrise.AST.Compiler.Type[]>
	
	---@class Moonrise.AST.Compiler.Propagate.State
	local State = {
		---@type Adapt.Transform.Base[]
		Stack = {};
		---@type table<Adapt.Transform.Base, boolean>
		Active = {};
		---@type table<Adapt.Transform.Base, boolean>
		Visited = {};
		---@type table<Adapt.Transform.Base, boolean>
		Depends = {};
		---@type table<Adapt.Transform.Base, boolean>
		Mutates = {};
		---@type Moonrise.AST.Compiler.Propagate.State.Scope[]
		Scopes = {
			{
				Type = {};
				Inferred = {};
			};
		};
	}
	---@type table<Adapt.Transform.Base, Moonrise.AST.Compiler.Type[]>
	local Inferred = {}
	---@type table<Adapt.Transform.Base, boolean>
	local Skip = {}
	Skip["Root.Expression.Literal.String"] = true
	Skip["Root.__Ignore"] = true
	Visit(Routers.Propagate, Grammar, Maps, State, Inferred, Skip)
	Out:Open"--Inferred--"
	---@type table<Adapt.Transform.Base, Moonrise.AST.Compiler.Type>
	local Sites = {}
	for Node, InferredTypes in pairs(Inferred) do
		Out:Open(Maps.Name[Node])
		local Normalized = NormalizeChoices(Type("Choice", InferredTypes))
		Out:AddLine(tostring(Normalized))
		Sites[Node] = Normalized
		Out:Close""
	end
	Out:Close""
	
	---@type Moonrise.AST.Compiler.Type[]
	local Discovered = {}
	Visit(Routers.Discover, Grammar, Maps, Discovered, Sites)
	print"--Discovered--"
	for _, Symbol in pairs(Discovered) do
		print(Symbol)
	end
	
	local OutputFile = io.open(OutputPath or error"Provide Output Path", "w")
	assert(OutputFile, "Couldn't open OutputPath")
	return true
end

return Main
