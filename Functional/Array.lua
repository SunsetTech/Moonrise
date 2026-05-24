local Basic = require"Moonrise.Functional.Basic"
---@diagnostic disable:trailing-space
local Array; Array = {
	Count = function(Source)
		return #Source
	end;
	
	---@param Source any[]
	Forwards = function(Source)
		for Index, Value in ipairs(Source) do
			coroutine.yield(Index, Value)
		end
	end;
	
	---@param Source any[]
	Backwards = function(Source)
		for Index = #Source, 1, -1 do
			local Value = Source[Index]
			coroutine.yield(Index, Value)
		end
	end;
	
	---@param Apply (fun(Value: any): any)?
	---@param Merge (fun(LHS: any, LHS: any): any)?
	---@param Source any[]
	---@return any[] | any
	Mix = function(Apply, Merge, Source)
		local Result = Source
		if Apply then
			Result = {}
			for Index, Value in pairs(Source) do
				Result[Index] = Apply(Value)
			end
		end
		if Merge then
			local LHS = Result[1]
			for Index = 2, Array.Count(Result) do
				RHS = Result[Index]
				LHS = Merge(LHS, RHS)
			end
			Result = LHS
		end
		return Result
	end;
	
	---@param Apply fun(Value: any): any
	---@param Source any[]
	---@return any[]
	Map = function(Apply, Source)
		return Array.Mix(Apply, nil, Source)
	end;
	
	---@param Merge fun(LHS: any, RHS: any): any
	---@param Source any[]
	---@return any
	Reduce = function(Merge, Source)
		return Array.Mix(nil, Merge, Source)
	end;
	
	---@param Character string
	---@param Source any[]
	---@return string
	Concatenate = function(Character, Source)
		return Array.Reduce(
			Basic.Seperator(Character),
			Source
		)
	end;
	
	---@param Source any[]
	---@return string
	Join = function(Source)
		return Array.Concatenate("", Source)
	end;
	
	---@param Keys any[]
	---@return fun(Source: any[]): table<any, any>
	Mapper = function(Keys)
		return function(Source)
			local Result = {}
			for Index, Key in ipairs(Keys) do
				Result[Key] = Source[Index]
			end
			return Result
		end
	end;
}; return Array
