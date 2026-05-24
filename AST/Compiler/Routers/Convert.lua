---@diagnostic disable:trailing-space
local OOP = require"Moonrise.OOP"
local Adapt = require"Moonrise.Adapt"
local Lenses = require"Moonrise.AST.Lenses"
local Stream = require"Moonrise.Stream"
local Pretty = require"Moonrise.Tools.Pretty"
local Out = Stream.Formatter.Fancy(Stream.IO"out")
local Visit = require"Moonrise.AST.Compiler.Visit"
local Type = require"Moonrise.AST.Compiler.Type"

local function IsKeyword(Node)
	if OOP.Reflection.Type.Of(Adapt.Transform.Lens, Node) and Node.Definition.__DebugName == "Adapt.Lenses.Flat" then
		---@cast Node Adapt.Transform.Lens
		local Inner = Node.Children.__LensSubpattern
		if OOP.Reflection.Type.Of(Adapt.Transform.Sequence, Inner) then
			---@cast Inner Adapt.Transform.Sequence
			local Left = Inner.Children[1]
			local Right = Inner.Children[2]
			if OOP.Reflection.Type.Of(Adapt.Transform.String, Left) and OOP.Reflection.Type.Of(Adapt.Transform.Lookahead, Right) then
				return true
			end
		end
	end
	return false
end;

---@param Node Adapt.Transform.Base
---@param Maps Adapt.Execution.State.Map
---@param Sites table<Adapt.Transform.Base, Moonrise.AST.Compiler.Type>
---@return Moonrise.AST.Compiler.Type
local function Convert(Node, Maps, Sites)
	assert(Node and Maps and Sites)
	if Sites[Node] then
		return Sites[Node]
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Range, Node) then
		return Type"string"
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Select, Node) then
		---@cast Node Adapt.Transform.Select
		local Items = {}
		for _, Child in pairs(Node.Children) do
			table.insert(Items, Visit(Convert, Child, Maps, Sites))
		end
		local ResultType = Type("Choice", Items)
		Out:AddLine(tostring(ResultType))
		return ResultType
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Set, Node) then
		---@cast Node Adapt.Transform.Set
		local Items = {}
		for Item in pairs(Node.Chars) do
			table.insert(Items, Type("string", {Content = Item}))
		end
		return Type("Choice", Items)
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Sequence, Node) then
		---@cast Node Adapt.Transform.Sequence
		local Parts = {}
		for Index, Child in ipairs(Node.Children) do
			local Inner = Visit(Convert, Child, Maps, Sites)
			Parts[Index] = Inner
		end
		return Type("Tuple", Parts)
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Atmost, Node) then
		---@cast Node Adapt.Transform.Atmost
		local Inner = Visit(Convert, Node.Children.Pattern, Maps, Sites)
		return Type("Array", {Type = Inner})
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Atleast, Node) then
		---@cast Node Adapt.Transform.Atleast
		local Inner = Visit(Convert, Node.Children.Pattern, Maps, Sites)
		return Type("Array", {Type = Inner})
	elseif OOP.Reflection.Type.Of(Adapt.Transform.All, Node) then
		---@cast Node Adapt.Transform.All
		local Inner = Visit(Convert, Node.Children.Pattern, Maps, Sites)
		return Type("Array", {Type = Inner})
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Grammar, Node) then
		---@cast Node Adapt.Transform.Grammar
		return Visit(Convert, Node.Children[1], Maps, Sites)
		
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Lens, Node) and Node.Definition == Lenses.Array then
		return Type("MixedArray", {Inner = Visit(Convert, Node.Children.__LensSubpattern, Maps, Sites)})
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Lens, Node) and OOP.Reflection.Type.Of(Lenses.Classify, Node.Definition) then
		---@cast Node Adapt.Transform.Lens
		local Definition = Node.Definition
		---@cast Definition Moonrise.AST.Lenses.Classify
		---@type Moonrise.AST.Compiler.Type[]
		local Items = {}
		for _, InnerType in ipairs(Definition.Types) do
			table.insert(Items, Type(InnerType.__type))
		end
		return Type("Choice", Items)
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Lens, Node) and OOP.Reflection.Type.Of(Lenses.Node, Node.Definition) then
		---@cast Node Adapt.Transform.Lens
		return Type(Node.Definition.NodeType.__type)
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Lens, Node) and OOP.Reflection.Type.Of(Lenses.Named, Node.Definition) then
		---@cast Node Adapt.Transform.Lens
		local Definition = Node.Definition
		---@cast Definition Moonrise.AST.Lenses.Named
		Out:AddLine(("Named: %s"):format(Definition.Name))
		local Inner = Visit(Convert, Node.Children.__LensSubpattern, Maps, Sites)
		return Type("Named", {Name = Definition.Name, Type = Inner})
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Lens, Node) and Node.Definition.__DebugName == "Adapt.Lenses.Optional" then
		---@cast Node Adapt.Transform.Lens
		local Inner = Visit(Convert, Node.Children.__LensSubpattern.Children.Pattern, Maps, Sites)
		return Type("Optional", {Type = Inner})
	elseif IsKeyword(Node) then
		---@cast Node Adapt.Transform.Lens
		local Inner = Node.Children.__LensSubpattern
		---@cast Inner Adapt.Transform.Sequence
		local Left = Inner.Children[1]
		---@cast Left Adapt.Transform.String
		return Type("string", {Content = Left.Content})
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Lens, Node) and Node.Definition.__DebugName == "Adapt.Lenses.Flat" then
		return Type"string"
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Jump, Node) then
		---@cast Node Adapt.Transform.Jump
		Out:AddLine("Jump -> .".. Node.SubPath)
		Out:AddLine("Jump -> ".. OOP.Reflection.Type.Name(Maps.Jump[Node]))
		return Visit(Convert, Maps.Jump[Node], Maps, Sites)
	elseif OOP.Reflection.Type.Of(Adapt.Transform.String, Node) then
		return Type("string", {Content = Node.Content})
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Dynamic, Node) then
		---@cast Node Adapt.Transform.Dynamic
		return Visit(Convert, Node.Children.__Generated, Maps, Sites)
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Without, Node) then
		---@cast Node Adapt.Transform.Without
		return Visit(Convert, Node.Children.Include, Maps, Sites)
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Bytes, Node) then
		return Type"string"
	else
		Out:AddLine("Fallback ".. OOP.Reflection.Type.Name(Node))
		Pretty.Print(Node)
		error"Unhandled node type"
		return Type"unknown"
	end
end

return Convert
