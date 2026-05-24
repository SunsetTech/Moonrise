local posix = require"posix"
local Counters = {}

local Profile; Profile = {
	GetCounter = function(Name)
		return Counters[Name] or 0
	end;
	IncrementCounter = function(Name)
		Counters[Name] = Profile.GetCounter(Name) + 1
		return Counters[Name]
	end;
	IncrementCounterAndPrint = function(Name)
		print(Name, Profile.IncrementCounter(Name))
	end;
	GetTime = function()
		local Seconds,Nanoseconds = posix.clock_gettime(posix.CLOCK_MONOTONIC)
		return Seconds + Nanoseconds * 1e-9
	end;
} return Profile
