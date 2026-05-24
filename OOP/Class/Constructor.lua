local Derive = require"Moonrise.OOP.Derive"
---@param self table
---@vararg any
---@return table Instance
---@return string OD
local function __newinstance(self, ...)
	local New, ID = self:__instantiate(...)
	return New, ID
end

return Derive(
	"OOP.Class.Constructor", {
		require"Moonrise.OOP.Class.RTTI"
	},
	{
		__newinstance = __newinstance
	}
)

