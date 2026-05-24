local OOP = require"Moonrise.OOP"

---@class Moonrise.Classes.Optimizable
---@operator call: Moonrise.Classes.Optimizable
local Optimizable = OOP.Declarator.Shortcuts"Moonrise.Classes.Optimizable"

---@param From table
---@param Into Moonrise.Classes.Optimizable
local function Optimize(From, Into)
	for _, Inherit in pairs(From.__inherits) do
		Optimize(Inherit, Into)
	end
	for Key, Member in pairs(From.__members or {}) do
		Into[Key] = Member
	end
end

local Optimized = setmetatable({},{__mode="k"})

function Optimizable:Optimize()
	local Type = getmetatable(self)
	if not Optimized[self] then
		--print(getmetatable(self).__type)
		Optimize(Type, self)
		Optimized[self] = true
	end
end

return Optimizable
