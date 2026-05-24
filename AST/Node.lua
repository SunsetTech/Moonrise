local Pretty = require"Moonrise.Tools.Pretty"
local Named = require"Moonrise.AST.Named"
local Null = require"Moonrise.Object.Null"
local OOP = require"Moonrise.OOP"

---@alias Moonrise.AST.Node.Element.Basic table | string | number | boolean | function | thread | userdata
---@alias Moonrise.AST.Node.Element Moonrise.AST.Node.Element.Basic | Moonrise.AST.Named
---@alias Moonrise.AST.Node.Key string | integer

---@class Moonrise.AST.Node
---@field public Elements Moonrise.AST.Node.Element.Basic[]
---@field public NameIndex table<string, integer>
---@field public IndexName table<integer, string>
---@field public WasSingle boolean
---@overload fun(Elements: Moonrise.AST.Node.Element[]): Moonrise.AST.Node
local Node = OOP.Declarator.Shortcuts"Moonrise.AST.Node"

---@param Instance Moonrise.AST.Node
---@param Elements any[]
function Node:Initialize(Instance, Elements)
	Instance.Elements = {}
	Instance.NameIndex = {}
	Instance.IndexName = {}
	Instance.WasSingle = false
	if (type(Elements) ~= "table") or (Elements == Null) then
		Instance.WasSingle = true
		Elements = {Elements}
	end
	for Index = 1, #Elements do
		local Element = Elements[Index]
		Instance:AddElement(Element)
	end
end

---@param Key Moonrise.AST.Node.Key
---@return Moonrise.AST.Node.Element.Basic
function Node:GetElement(Key)
	if type(Key) == "string" then
		return self.Elements[self.NameIndex[Key]]
	elseif type(Key) == "number" then
		return self.Elements[Key]
	else
		error"Type of Key must be string or number"
	end
end

---@param Element Moonrise.AST.Node.Element
function Node:AddElement(Element)
	local Index = #self.Elements + 1
	if OOP.Reflection.Type.Of(Named, Element) then
		assert(self.NameIndex[Element.Name] == nil, "Slot '".. Element.Name .."' already occupied")
		---@cast Element Moonrise.AST.Named
		self.Elements[Index] = Element.Value
		self.NameIndex[Element.Name] = Index
		self.IndexName[Index] = Element.Name
	else
		self.Elements[Index] = Element
	end
end

---@param Key Moonrise.AST.Node.Key
function Node:RemoveElement(Key)
	error"NYI"
end

---@param Key Moonrise.AST.Node.Key
---@param Element Moonrise.AST.Node.Element
function Node:InsertElement(Key, Element)
	error"NYI"
end

---@param Key Moonrise.AST.Node.Key
---@param Value Moonrise.AST.Node.Element.Basic
function Node:SetElement(Key, Value)
	if type(Key) == "string" then
		self.Elements[self.NameIndex[Key]] = Value
	elseif type(Key) == "number" then
		self.Elements[Key] = Value
	else
		error"Type of Key must be string or number"
	end
end

function Node:__pretty(Buffer, Flags, Cache, Mentioned)
	Buffer:Write(OOP.Reflection.Type.Name(self) .."(")
	local Original = {}
	for Index, Element in ipairs(self.Elements) do
		if self.IndexName[Index] then
			table.insert(Original, Named(self.IndexName[Index], Element))
		else
			table.insert(Original, Element)
		end
	end
	Pretty.Any(
		Original, Buffer, 
		{
			ObjectMode = Flags.ObjectMode;
			Multiline = Flags.Multiline;
			Colorized = Flags.Colorized;
			SkipCache = Flags.SkipCache;
			SkipNumericKeys = true;
			SkipRootBookends = true;
			Override = {};
		},
		Cache, Mentioned
	)
	Buffer:Write")"
end

return Node
