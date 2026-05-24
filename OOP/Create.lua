--- Returns either a new table or Initializer, with metatable set to Definition
--- Additionally gets the tostring() value of the created instance before applying the metatable, and returns it after the returned Instance
--- This is a pretty thin wrapper around setmetatable but provides a shorter way to create new instances where an initializer is not needed, as well as obtain the tostring() before any __tostring metamethod can take over
--- @param Definition table What to use as the metatable
--- @param Instance table|nil Optional table to use as the instance
--- @return table Instance The created or passed instance
--- @return string ID The ID of the instance
local function Create(Definition, Instance)
	--print(Definition.__type)
	Instance = Instance or {} -- TODO: come up with a way to let the user specify how large the table is expected to be for a slight optimization under LuaJIT
	local ID = tostring(Instance):gsub("table: ","") -- TODO: find an acceptable method to let the user toggle this because it can sometimes lower performance significantly
	setmetatable(Instance, Definition)
	return Instance, ID
end

return Create
