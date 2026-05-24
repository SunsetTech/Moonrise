---@diagnostic disable: trailing-space
local Basic = {}

---@generic Type: any
---@vararg Type
---@return Type ...
function Basic.Return(...)
	return ...
end

function Basic.Blank() end

---@param Character string
---@return fun(LHS: any, RHS: any): string
function Basic.Seperator(Character)
	return function(LHS, RHS)
		return tostring(LHS) .. Character .. tostring(RHS)
	end
end;
	
return Basic
