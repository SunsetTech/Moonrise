local OOP = require"Moonrise.OOP"

---@class Moonrise.Object.Null
---@overload fun(): Moonrise.Object.Null
local Null = OOP.Declarator.Shortcuts"Moonrise.Object.Null"

function Null:Initialize()
end

function Null:__pretty(Buffer)
	Buffer:Write"Moonrise.Object.Null()"
end

return Null()
