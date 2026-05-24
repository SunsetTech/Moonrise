local OOP = require"Moonrise.OOP"

---@class Moonrise.Structure.UniqueKey
---@field Name string 
---@operator call: Moonrise.Structure.UniqueKey
local UniqueKey = OOP.Declarator.Shortcuts"Moonrise.Structure.UniqueKey"

---@param Instance Moonrise.Structure.UniqueKey
---@param Name string?
function UniqueKey:Initialize(Instance, Name)
	Instance.Name = Name or "[anonymous]"
end

return UniqueKey
