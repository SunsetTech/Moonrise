---@diagnostic disable:trailing-space
local Basic = require"Moonrise.Functional.Basic"

local List; List = {
	---@param ... any
	---@return integer
	Count = function(...)
		return select('#', ...)
	end;
	
	---@param First any
	---@param ... any
	Forwards = function(First, ...)
		coroutine.yield(First)
		
		if List.Count(...) > 0 then
			List.Forwards(...)
		end
	end;
	
	---@param Last any
	---@param ... any
	Backwards = function(Last, ...)
		if List.Count(...) > 0 then
			List.Backwards(...)
		end
		
		coroutine.yield(Last)
	end;
	
	---@param Apply (fun(Current: any):any)?
	---@param Merge (fun(Current: any, ...: any): any)?
	---@param Current any
	---@param ... unknown
	---@return any Current
	---@return any ...
	Mix = function(Apply, Merge, Current, ...)
		if Apply then
			Current = Apply(Current)
		end
		
		if List.Count(...) > 0 then
			if Merge then
				return Merge(
					Current,
					List.Mix(
						Apply, Merge,
						...
					)
				)
			else
				return 
					Current,
					List.Mix(
						Apply, Merge,
						...
					)
			end
		else
			return Current
		end
	end;

	---@param Apply any
	---@param ... any
	---@return any ...
	Map = function(Apply, ...)
		return List.Mix(
			Apply, nil,
			...
		)
	end;

	---@param Merge any
	---@param ... any
	---@return any
	Reduce = function(Merge, ...)
		return List.Mix(
			nil, Merge,
			...
		)
	end;
	
	
	---@param Character string
	---@param ... any
	---@return string
	Concatenate = function(Character, ...)
		return List.Reduce(
			Basic.Seperator(Character),
			...
		)
	end;
	
	---@param ... any
	---@return string
	Join = function(...)
		return List.Concatenate("", ...)
	end;
	
	---@param ... any
	---@return any First
	---@return any ...
	Bounce = function(...)
		return coroutine.yield(), List.Bounce(coroutine.yield(...))
	end;
	
	---@param ... any
	---@return fun(...: any): any
	Stash = function(...)
		local Trampoline = coroutine.wrap(List.Bounce)
		Trampoline(...)
		return Trampoline
	end;
	
	---@param Keys any[]
	---@return fun(...: any): table<any, any>
	Mapper = function(Keys)
		return function(...)
			local Values = {...}
			local Result = {}
			
			for Index, Key in ipairs(Keys) do
				Result[Key] = Values[Index]
			end
			
			return Result
		end
	end
}

return List
