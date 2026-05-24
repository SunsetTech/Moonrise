---@diagnostic disable:trailing-space

local Array = require"Moonrise.Tools.Array"
local String = require"Moonrise.Tools.String"
local Node = require"Moonrise.AST.Node"
local Lenses = require"Moonrise.AST.Lenses"

local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Registry
---@field public Classes table<string, Moonrise.AST.Node>
---@field public Registries table<string, Moonrise.AST.Registry>
---@field Namespace string
---@field Base table
---@overload fun(Namespace: string?, Base: Moonrise.AST.Node?): Moonrise.AST.Registry
local Registry = OOP.Declarator.Shortcuts"Moonrise.AST.Registry"

---@param Instance Moonrise.AST.Registry
---@param Namespace string?
function Registry:Initialize(Instance, Namespace, Base)
	Instance.Classes = {}
	Instance.Registries = {}
	Instance.Namespace = Namespace or "Anonymous"
	Instance.Base = Base or Node
end

---@protected
---@param Name string
---@return Moonrise.AST.Node
function Registry:Get(Name)
	if self.Classes[Name] == nil then
		self.Classes[Name] = OOP.Declarator.Shortcuts(self.Namespace ..".".. Name, {self.Base})
		self.Classes[Name].__pretty = self.Base.__pretty
	end
	return self.Classes[Name]
end

---@protected
---@param Path string | string[]
---@return Moonrise.AST.Node
---@return Moonrise.AST.Registry
function Registry:Obtain(Path)
	if type(Path) == "string" then
		Path = String.Explode(Path, ".")
	end
	local Front = Path[1]
	local SubType = self:Get(Front)
	---@diagnostic disable-next-line: undefined-field
	if self.Registries[SubType.__type] == nil then
		---@diagnostic disable-next-line: undefined-field
		self.Registries[SubType.__type] = Registry(SubType.__type, SubType)
	end
	---@diagnostic disable-next-line: undefined-field
	local SubRegistry = self.Registries[SubType.__type]
	if #Path > 1 then
		return SubRegistry:Obtain(Array.Slice(Path, 2))
	else
		return SubType, SubRegistry
	end
end

---@param Path string | string[]
---@return Moonrise.AST.Node
function Registry:SubType(Path)
	local SubType = self:Obtain(Path)
	return SubType
end

function Registry:Lens(Path)
	return Lenses.Node(
		self:SubType(Path)
	)
end

---@param Path string | string[]
---@return Moonrise.AST.Registry
function Registry:SubRegistry(Path)
	local _, SubRegistry = self:Obtain(Path)
	return SubRegistry
end

return Registry
