local Function; Function = {
	Bind = function(Target, ...)
		local Arguments = {...}
		return function()
			return Target((unpack or table.unpack)(Arguments))
		end
	end
}; return Function;
