---@diagnostic disable:trailing-space
local Adapt = require"Moonrise.Adapt"
local Compose = require"Moonrise.AST.Compose"
local Get = require"Moonrise.AST.Lenses.LHS.Get"
local Set = require"Moonrise.AST.Lenses.LHS.Set"
local Stream = require"Moonrise.Stream"
local Out = Stream.Formatter.Fancy(Stream.IO"out")
local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Compiler.Router.Scope
---@field StateType table<Moonrise.Structure.UniqueKey, Moonrise.AST.Compiler.Type>
---@field SiteType table<Adapt.Transform.Base, Moonrise.AST.Compiler.Type>

---@class Moonrise.AST.Compiler.Router: Moonrise.AST.Compiler.Router.__Class
---@overload fun()

---@class Moonrise.AST.Compiler.Router.__Class
---@field Stack Adapt.Transform.Base[]
---@field Stateful table<Adapt.Transform.Base, boolean>
---@field Scopes Moonrise.AST.Compiler.Router.Scope[]
local Router = OOP.Declarator.Shortcuts"Moonrise.AST.Compiler.Router"

---@param Instance Moonrise.AST.Compiler.Router
function Router:Initialize(Instance)
	Instance.Stack = {}
	Instance.Stateful = {}
	Instance.Scopes = {}
	self:OpenScope()
end

function Router:OpenScope()
	---@type Moonrise.AST.Compiler.Router.Scope
	local New = {
		SiteType = {};
		StateType = {};
	}
	table.insert(self.Scopes, New)
end

---@return Moonrise.AST.Compiler.Router.Scope
function Router:CloseScope()
	return table.remove(self.Scopes)
end

---@param Node Adapt.Transform.Base
---@return Moonrise.AST.Compiler.Type?
function Router:Visit(Node)
end

return Router
