---@diagnostic disable:trailing-space
local IndentLevel = 0

local Debug; 

---@param self table
---@param ... any
local function PrintWithFormat(self, ...)
	Debug.Print(self.FormatString:format(...))
end

Debug = {
	OutputEnabled = true;
	IndentChar = "  ";
	---Increase indent level
	Push = function()
		IndentLevel = IndentLevel + 1
	end;

	---@vararg any
	Print = function(...)
		if not Debug.OutputEnabled then return end
		local Parts = {...}
		for Index = 1, select("#",...) do
			Parts[Index] = tostring(Parts[Index])
		end
		print(string.rep(Debug.IndentChar, IndentLevel) .. table.concat(Parts,"\t"))
	end;
	
	---@class Functor: table, function
	
	---Sugar for Debug.Print(string.format("",...))
	---@param FormatString string
	---@return Functor
	Format = function(FormatString)
		return setmetatable({FormatString = FormatString},{__call=PrintWithFormat})
	end;
	
	---Decrease indent level
	Pop = function()
		IndentLevel = IndentLevel - 1
	end;
	
	---Gets caller of calling function
	---@param Offset integer
	---@return string?
	---@return integer?
	GetCaller = function(Offset)
		Offset = Offset or 0
		local Info = debug.getinfo(3+Offset, "Sl")
		if Info then
			return Info.short_src, Info.currentline
		end
	end;
	
	---Prints caller of calling function
	---@param Offset integer
	PrintCaller = function(Offset)
		Offset = Offset or 0
		local Source, Line = Debug.GetCaller(Offset+1)
		if Source then
			Debug.Format"Called from file %s at line %d"(Source, Line)
		else
			Debug.Print"Could not get caller information."
		end
	end;
	
	---Prints callstack
	PrintStack = function()
		local level = 2 -- Start from the level above the current function
		while true do
			local info = debug.getinfo(level, "Sln")
			if not info then break end -- Stop when there's no more information

			local src = info.source or "[unknown]"
			local line = info.currentline or -1
			local func_name = info.name or "[unknown]"
			print(string.format("Level %d: %s:%d (%s)", level - 1, src, line, func_name))

			level = level + 1
		end
	end
}; return Debug;

