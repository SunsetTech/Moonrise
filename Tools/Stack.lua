local Stack; Stack = {
	---@generic ItemType
	---@param Destination ItemType[]
	---@param Item ItemType
	Push = function(Destination, Item)
		table.insert(Destination, Item)
	end;
	
	---@param Source unknown[]
	---@return unknown
	Pop = function(Source)
		local Item = table.remove(Source, #Source)
		return Item
	end;
	
	---@param Source unknown[]
	---@return unknown
	Peek = function(Source)
		return Source[#Source]
	end;
}; return Stack
