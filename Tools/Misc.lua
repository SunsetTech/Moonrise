local Misc; Misc = {
	ColorizeObject = function(Object)
		if Object and type(Object) ~= "string" and type(Object) ~= "number" then
			local ID = tostring(Object):gsub("^[^:]*: ", "")
			math.randomseed(tonumber(ID))
			-- Generate a random 24-bit color
			local r = math.random(0, 255)
			local g = math.random(0, 255)
			local b = math.random(0, 255)

			-- Create an ANSI escape code to set the terminal foreground color
			local ansi_code = string.format("\27[38;2;%d;%d;%dm", r, g, b)

			-- Wrap the input string with the generated color and reset code
			local colorized = ansi_code .. tostring(Object) .. "\27[0m"

			return colorized
		else
			return tostring(Object)
		end
	end
}; return Misc;
