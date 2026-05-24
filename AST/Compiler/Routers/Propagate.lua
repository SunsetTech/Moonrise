---@diagnostic disable:trailing-space
local OOP = require"Moonrise.OOP"
local Adapt = require"Moonrise.Adapt"
local Compose = require"Moonrise.AST.Compose"
local Get = require"Moonrise.AST.Lenses.LHS.Get"
local Set = require"Moonrise.AST.Lenses.LHS.Set"
local Stream = require"Moonrise.Stream"
local Out = Stream.Formatter.Fancy(Stream.IO"out")
local Visit = require"Moonrise.AST.Compiler.Visit"
local Type = require"Moonrise.AST.Compiler.Type"
local Convert = require"Moonrise.AST.Compiler.Routers.Convert"

---@param Node Adapt.Transform.Base
---@param Maps Adapt.Execution.State.Map
---@param State Moonrise.AST.Compiler.Propagate.State
---@param Inferred Moonrise.AST.Compiler.Type[]
local function Propagate(Node, Maps, State, Inferred, Skip)
	if (State.Visited[Node] and not (State.Mutates[Node] or State.Depends[Node])) or State.Active[Node] or Skip[Maps.Name[Node]] or Skip[Node] then
		return
	else
		State.Active[Node] = true
	end
	table.insert(State.Stack, Node)
	if OOP.Reflection.Type.Of(Adapt.Transform.Jump, Node) then
		---@cast Node Adapt.Transform.Jump
		local Target = Maps.Jump[Node]
		Out:AddLine("Jump ".. Maps.Name[Node] .." -> ".. Maps.Name[Target])
		Visit(Propagate, Target, Maps, State, Inferred, Skip)
	elseif OOP.Reflection.Type.Of(Compose.Iterated, Node) then
		---@cast Node Moonrise.AST.Compose.Iterated
		Out:AddLine"Encountered Iterated"
		if not State.Visited[Node] then
			Out:AddLine("Visiting ".. Maps.Name[Node])
			Visit(Propagate, Node.Children.__Generated, Maps, State, Inferred, Skip)
		else
			Out:AddLine("Skipping ".. Maps.Name[Node])
		end
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Lens, Node) then
		---@cast Node Adapt.Transform.Lens
		if OOP.Reflection.Type.Of(Get, Node.Definition) then
			local Definition = Node.Definition
			---@cast Definition Moonrise.AST.Lenses.LHS.Get
			Out:AddLine("Found Get ".. Maps.Name[Node])
			local Path = {}
			for _, Entry in ipairs(State.Stack) do
				table.insert(Path, Maps.Name[Entry])
			end
			Out:AddLine(table.concat(Path, " -> "))
			local Scope = State.Scopes[#State.Scopes]
			local InnerType = Scope.Type[Definition.Key]
			if InnerType then
				Inferred[Node] = Inferred[Node] or {}
				table.insert(Inferred[Node], InnerType)
			end
			for _, Entry in ipairs(State.Stack) do
				State.Depends[Entry] = true
			end
		elseif OOP.Reflection.Type.Of(Set, Node.Definition) then
			local Definition = Node.Definition
			---@cast Definition Moonrise.AST.Lenses.LHS.Set
			Out:AddLine("Found Set ".. Maps.Name[Node])
			---@type Moonrise.AST.Compiler.Type
			local InnerType = Visit(Convert, Node.Children.__LensSubpattern, Maps, {})
			Out:AddLine("Converted to ".. tostring(InnerType))
			local Scope = State.Scopes[#State.Scopes]
			Scope.Type[Definition.Key] = InnerType
			for _, Entry in ipairs(State.Stack) do
				State.Mutates[Entry] = true
			end
		end
		Visit(Propagate, Node.Children.__LensSubpattern, Maps, State, Inferred, Skip)
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Grammar, Node) then
		---@cast Node Adapt.Transform.Grammar
		if Node.Children[1] then
			Visit(Propagate, Node.Children[1], Maps, State, Inferred, Skip)
		end
	elseif OOP.Reflection.Type.Of(Adapt.Transform.All, Node) then
		---@cast Node Adapt.Transform.All
		local OuterScope = State.Scopes[#State.Scopes]
		table.insert(State.Scopes, {Type = {}})
		local Scope = State.Scopes[#State.Scopes]
		Visit(Propagate, Node.Children.Pattern, Maps, State, Inferred, Skip)
		table.remove(State.Scopes)
		for Key, InferredType in pairs(Scope.Type) do
			if OuterScope.Type[Key] then
				OuterScope.Type[Key] = Type("Choice", {OuterScope.Type[Key], InferredType})
			else
				OuterScope.Type[Key] = InferredType
			end
		end
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Compound, Node) then
		---@cast Node Adapt.Transform.Compound
		for _, Child in pairs(Node.Children) do
			Visit(Propagate, Child, Maps, State, Inferred, Skip)
		end
	else
		Out:AddLine("Fell through ".. OOP.Reflection.Type.Name(Node))
	end
	table.remove(State.Stack)
	State.Active[Node] = false
	State.Visited[Node] = true
end

return Propagate
