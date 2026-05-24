---@diagnostic disable:trailing-space

local OOP = require"Moonrise.OOP"
---@class Moonrise.AST.Compiler.Type.__Instance: Moonrise.AST.Compiler.Type
---@overload fun()

---@class Moonrise.AST.Compiler.Type
---@field Name string
---@field Parameters table<string, any>
---@overload fun(Name: string, Parameters: table<string, any>?): Moonrise.AST.Compiler.Type.__Instance
local Type = OOP.Declarator.Shortcuts"Moonrise.AST.Compiler.Type"

---@param Instance Moonrise.AST.Compiler.Type.__Instance
---@param Name string
---@param Parameters table<string, any>?
function Type:Initialize(Instance, Name, Parameters)
	Instance.Name = Name
	Instance.Parameters = Parameters or {}
end

function Type:__tostring()
	local Parts = {}
	for Key, Value in pairs(self.Parameters) do
		table.insert(Parts, ("%s = %s"):format(tostring(Key), tostring(Value)))
	end
	if #Parts > 0 then
		return self.Name .."<".. table.concat(Parts, ", ") ..">"
	else
		return self.Name
	end
end

return Type
