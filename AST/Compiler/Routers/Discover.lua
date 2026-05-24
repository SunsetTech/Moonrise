---@diagnostic disable:trailing-space
local OOP = require"Moonrise.OOP"
local Adapt = require"Moonrise.Adapt"
local Lenses = require"Moonrise.AST.Lenses"
local Stream = require"Moonrise.Stream"
local Out = Stream.Formatter.Fancy(Stream.IO"out")
local Visit = require"Moonrise.AST.Compiler.Visit"
local Type = require"Moonrise.AST.Compiler.Type"
local Convert = require"Moonrise.AST.Compiler.Routers.Convert"

local function GatherFields(Node, Maps, Sites)
	assert(Node and Maps and Sites)
	if OOP.Reflection.Type.Of(Adapt.Transform.Sequence, Node) then
		local Fields = {}
		---@cast Node Adapt.Transform.Sequence
		for Index, Child in ipairs(Node.Children) do
			Out:AddLine(("%i = %s"):format(Index, OOP.Reflection.Type.Name(Child)))
			local Converted = Visit(Convert, Child, Maps, Sites)
			Out:AddLine("Converted to ".. tostring(Converted))
			table.insert(Fields, Converted)
		end
		return Fields
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Jump, Node) then
		local Target = Maps.Jump[Node]
		return GatherFields(Target, Maps, Sites)
	else
		Out:AddLine("Unhandled ".. OOP.Reflection.Type.Name(Node))
		return {Visit(Convert, Node, Maps, Sites)}
	end
end

---@param Node Adapt.Transform.Base
---@param Maps Adapt.Execution.State.Map
---@param Discovered Moonrise.AST.Compiler.Type[]
---@param Sites table<Adapt.Transform.Base, Moonrise.AST.Compiler.Type>
local function Discover(Node, Maps, Discovered, Sites)
	assert(Node and Maps and Discovered and Sites)
	if OOP.Reflection.Type.Of(Adapt.Transform.Lens, Node) then
		---@cast Node Adapt.Transform.Lens
		if OOP.Reflection.Type.Of(Lenses.Node, Node.Definition) then
			Out:AddLine("Found constructor ".. Node.Definition.NodeType.__type)
			Out:AddLine("Inner pattern type ".. OOP.Reflection.Type.Name(Node.Children.__LensSubpattern))
			local Fields = GatherFields(Node.Children.__LensSubpattern, Maps, Sites)
			table.insert(Discovered, Type(Node.Definition.NodeType.__type, Fields))
		end
		Visit(Discover, Node.Children.__LensSubpattern, Maps, Discovered, Sites)
	elseif OOP.Reflection.Type.Of(Adapt.Transform.Compound, Node) then
		---@cast Node Adapt.Transform.Compound
		for _, Child in pairs(Node.Children) do
			Visit(Discover, Child, Maps, Discovered, Sites)
		end
	else
		Out:AddLine"Fell through"
	end
end

return Discover
