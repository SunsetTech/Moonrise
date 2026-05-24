---@diagnostic disable:trailing-space
local Obtain = require"Moonrise.Compatibility.Obtain"

---@param From table | string
---@param Into table
---@return table
local function Install(From, Into)
	if type(From) == "string" then
		From = Obtain(From)
	end
	if Into == nil then
		Into = _G
	end
	
	for Key, Value in pairs(From) do
		if type(Value) == "table" then
			assert(type(Into[Key]) == "table")
			Install(Value, Into[Key])
		else
			Into[Key] = Value
		end
	end
	
	return Into
end

return Install

