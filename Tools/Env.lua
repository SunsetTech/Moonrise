local Package = {}

---Creates an environment table which defers to another environment for missing keys
---@param Overlay table
---@param Env table
---@return table
function Package.MakeOverlay(Overlay,Env)
	return setmetatable(
		Overlay,
		{
			__index = function(_,Key)
				return Env[Key]
			end,
			__newindex = function(_,Key,Value) --is this really what we want? i forget the motivation for creating this function
				Env[Key] = Value
			end
		}
	)
end

---Sets the environment of a function
---@param Function function
---@param Env table
function Package.SetEnv(Function,Env)
	if _ENV then
		if (debug.getupvalue(Function,1) == "_ENV") then
			local function ENVFunction()
				return Env
			end
			debug.upvaluejoin(
				Function,1,
				ENVFunction,1
			)
		end
	---@diagnostic disable-next-line:deprecated
	elseif debug.setfenv then
		---@diagnostic disable-next-line:deprecated
		debug.setfenv(Function, Env)
	end
end

return Package


