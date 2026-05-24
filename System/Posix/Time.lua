---@diagnostic disable:trailing-space
local posixAvailable, posix = pcall(require, "posix")
if not posixAvailable then return false end

local Time; Time = {
	NanoToMilli = function(NS)
		return math.floor(NS/1000000)
	end;
	
	SecondsToMilli = function(S)
		return S*1000
	end;
	
	MilliToSeconds = function(MS)
		return MS/1000
	end;
	
	---Wall time in milliseconds
	Wall = function()
		local S, NS = posix.clock_gettime(posix.CLOCK_REALTIME)
		return Time.SecondsToMilli(S) + Time.NanoToMilli(NS)
	end;
}; return Time
