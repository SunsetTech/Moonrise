---@param Version string
---@return table
---@return unknown
local function Obtain(Version)
	return require("Moonrise.Compatibility.Profile.".. Version)
end

return Obtain
