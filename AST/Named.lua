local Pretty = require"Moonrise.Tools.Pretty"
local OOP = require"Moonrise.OOP"

---@class Moonrise.AST.Named
---@field public Name string
---@field public Value Moonrise.AST.Node.Element.Basic
---@overload fun(Name: string, Value:any): Moonrise.AST.Named
local Named = OOP.Declarator.Shortcuts"Moonrise.AST.Named"

---@param Instance Moonrise.AST.Named
---@param Name string
---@param Value Moonrise.AST.Node.Element.Basic
function Named:Initialize(Instance, Name, Value)
	Instance.Name = Name
	Instance.Value = Value
end

function Named:__pretty(Buffer, Flags, Cache, Mentioned)
	Buffer:Write"AST.Named("
	Pretty.Any(self.Name, Buffer, Flags, Cache, Mentioned)
	Buffer:Write", "
	Pretty.Any(self.Value, Buffer, Flags, Cache, Mentioned)
	Buffer:Write")"
end

return Named
