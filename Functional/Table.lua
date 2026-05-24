---@diagnostic disable:trailing-space

local Table; Table = {
	---@param Source table
	---@return integer
	Count = function(Source)
		local Total = 0
		for _,_ in pairs(Source) do
			Total = Total + 1
		end
		return Total
	end;
	
	---@param Source table
	Iterator = function(Source)
		for Key, Value in pairs(Source) do
			coroutine.yield(Key, Value)
		end
	end;
	
	---@param Apply (fun(Value: any): any)?
	---@param Merge (fun(Left: any, Right: any): any)?
	---@param Source table
	---@return table | any
	Mix = function(Apply, Merge, Source)
		local Result = Source
		if Apply then
			Result = {}
			for Key, Value in pairs(Source) do
				Result[Key] = Apply(Value)
			end
		end
		if Merge then
			local IsFirst = true
			local Left
			for _, Right in pairs(Source) do
				if IsFirst then
					IsFirst = false
					Left = Right
				else
					Left = Merge(Left, Right)
				end
			end
			Result = Left
		end
		return Result
	end;
	
	---@param Apply fun(Value: any): any
	---@param Source table
	---@return table
	Map = function(Apply, Source)
		return Table.Mix(Apply, nil, Source)
	end;
	
	---@param Merge fun(Left: any, Right: any): any
	---@param Source table
	---@return any
	Reduce = function(Merge, Source)
		return Table.Mix(nil, Merge, Source)
	end;
	
	---@param Keys table
	---@param Source table
	---@return table
	Move = function(Keys, Source)
		local Result = {}
		for Key, Value in pairs(Source) do
			Result[Keys[Key]] = Value
		end
		return Result
	end;
}; return Table;
