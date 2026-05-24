---@class Moonrise.Structure.Functor
---@overload fun(...: any): any

---@generic DataType
---@generic ArgumentType
---@generic ReturnType
---@param Data DataType
---@param Method fun(Data: DataType, ...: ArgumentType): ReturnType
---@return fun(...: ArgumentType): ReturnType
return function(Data, Method)
	local Instance = setmetatable(
		Data,
		{
			__call = Method
		}
	)
	-- NOTE: we're lying to LLS because there's no other way to indicate this is callable
	---@diagnostic disable-next-line:return-type-mismatch
	return Instance
end
