local OOP = require"Moonrise.OOP"

---@class Moonrise.Classes.Cleanable
local Cleanable = OOP.Declarator.Shortcuts"Moonrise.Classes.Cleanable"

---@param ... any
---@diagnostic disable-next-line:unused-vararg
function Cleanable:Reinitialize(...)
	error"NYI"
end

return Cleanable

