---@diagnostic disable:trailing-space
local Detect; Detect = {
	Platform = {
		Unix = function()
			return package.config:sub(1,1) == "/"
		end;
		
		Posix = function() -- TODO: come up with a better check
			local Available = pcall(require, "posix")
			return Available
		end;
		
		Linux = function()
			return Detect.Platform.Unix() and (Detect.Unix.Kernel.Name() == "Linux")
		end;
		
		Windows = function()
			return package.config:sub(1,1) == "\\"
		end;
		
		Darwin = function()
			return Detect.Platform.Unix() and (Detect.Unix.Kernel.Name() == "Darwin")
		end;
	};
	
	Unix = {
		Kernel = {
			Name = function()
				assert(Detect.Platform.Unix(), "Not a Unix-like")
				local Process = io.popen("uname 2>/dev/null", "r")
				assert(Process, "Couldn't execute uname")
				return Process:read"a"
			end;
			
			Version = function()
				assert(Detect.Platform.Unix(), "Not a Unix-like")
				local Process = io.popen("uname -r 2>/dev/null", "r")
				assert(Process, "Couldn't execute uname")
				return Process:read"a"
			end;
		};
	};
}; return Detect
