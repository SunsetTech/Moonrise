---@diagnostic disable:trailing-space
local Object = require"Moonrise.Object"

local Basic = require"Moonrise.Functional.Basic"

local OrderedMap; OrderedMap = {
	---@param Source Moonrise.Object.OrderedMap
	---@return integer
	Count = function(Source)
		return Source:NumKeys()
	end;
	
	---@param Source Moonrise.Object.OrderedMap
	Forwards = function(Source)
		for Index = 1, OrderedMap.Count(Source) do
			coroutine.yield(Index, Source:GetPair(Index))
		end
	end;
	
	---@param Source Moonrise.Object.OrderedMap
	Backwards = function(Source)
		for Index = OrderedMap.Count(Source), 1, -1 do
			coroutine.yield(Index, Source:GetPair(Index))
		end
	end;

	---@param Source Moonrise.Object.OrderedMap
	---@param Backwards boolean
	Iterator = function(Source, Backwards)
		if Backwards then
			OrderedMap.Backwards(Source)
		else
			OrderedMap.Forwards(Source)
		end
	end;
	
	---@generic ApplyArgumentType
	---@generic ApplyResultType
	---@generic MergeLeftType
	---@generic MergeRightType
	---@generic MergeResultType
	---@param Apply (fun(Value: ApplyArgumentType): ApplyResultType)?
	---@param Merge (fun(Left: MergeLeftType, Right: MergeRightType): MergeResultType)?
	---@param Source Moonrise.Object.OrderedMap
	Mix = function(Apply, Merge, Source)
		local Result = Source
		if Apply then
			Result = Object.OrderedMap()
			for Index = 1, OrderedMap.Count(Source) do
				local Key, Value = Source:GetPair(Index)
				Result:Add(Key, Apply(Value))
			end
		end
		if Merge then
			local _, Left = Result:GetPair(1)
			for Index = 2, OrderedMap.Count(Result) do
				local _, Right = Result:GetPair(Index)
				Left = Merge(Left, Right) 
			end
			Result = Left
		end
		return Result
	end;
	
	---@generic ArgumentType 
	---@generic ResultType
	---@param Apply fun(Value: ArgumentType): ResultType
	---@param Source Moonrise.Object.OrderedMap
	---@return Moonrise.Object.OrderedMap
	Map = function(Apply, Source)
		return OrderedMap.Mix(Apply, nil, Source)
	end;
	
	---@generic LeftType
	---@generic RightType
	---@generic ResultType
	---@param Merge fun(Left: LeftType, Right: RightType): ResultType
	---@param Source Moonrise.Object.OrderedMap
	---@return ResultType
	Reduce = function(Merge, Source)
		return OrderedMap.Mix(nil, Merge, Source)
	end;
	
	---@param Character string
	---@param Source Moonrise.Object.OrderedMap
	---@return string
	Concatenate = function(Character, Source)
		return OrderedMap.Reduce(
			Basic.Seperator(Character),
			Source
		)
	end;
	
	---@param Source Moonrise.Object.OrderedMap
	---@return string
	Join = function(Source)
		return OrderedMap.Concatenate("", Source)
	end;
	
	---@param Keys table<any, any>
	---@param Source Moonrise.Object.OrderedMap
	---@return Moonrise.Object.OrderedMap
	KeyMove = function(Keys, Source)
		local Result = Object.OrderedMap()
		for Index = 1, OrderedMap.Count(Source) do
			local Key, Value = Source:GetPair(Index)
			Result:Add(Keys[Key], Value)
		end
		return Result
	end;
	
	---@param Keys any[]
	---@param Source Moonrise.Object.OrderedMap
	---@return Moonrise.Object.OrderedMap
	IndexMove = function(Keys, Source)
		local Result = Object.OrderedMap()
		for Index = 1, OrderedMap.Count(Source) do
			local _, Value = Source:GetPair(Index)
			Result:Add(Keys[Index], Value)
		end
		return Result
	end;
}; 

return OrderedMap;
