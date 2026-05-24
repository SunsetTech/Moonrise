---@diagnostic disable:trailing-space
local LuaMajor, LuaMinor = _VERSION:match"Lua (%d+)%.(%d+)"
local LuaJITMajor, LuaJITMinor, LuaJITRevision 
if jit ~= nil then
	LuaJITMajor, LuaJITMinor, LuaJITRevision = jit.version:match"LuaJIT (%d+)%.(%d+).(%d+)"
end


local Version; Version = {
	Standard = {
		Current = {
			Major = tonumber(LuaMajor);
			Minor = tonumber(LuaMinor);
		};
		Below = function(Major, Minor)
			if Major == Version.Standard.Current.Major then
				return Version.Standard.Current.Minor < Minor
			else
				return Version.Standard.Current.Major < Major
			end
		end;

		Exactly = function(Major, Minor)
			return (
				Major == Version.Standard.Current.Major
				and Minor == Version.Standard.Current.Minor
			)
		end;
		
		Above = function(Major, Minor)
			if Major == Version.Standard.Current.Major then
				return Version.Standard.Current.Minor > Minor
			else
				return Version.Standard.Current.Major > Major
			end
		end;
		
		Atleast = function(Major, Minor)
			return Version.Standard.Above(Major, Minor) or Version.Standard.Exactly(Major, Minor)
		end;
		
		Atmost = function(Major, Minor)
			return Version.Standard.Below(Major, Minor) or Version.Standard.Exactly(Major, Minor)
		end;
	};

	LuaJIT = {
		Current = {
			Major = tonumber(LuaJITMajor);
			Minor = tonumber(LuaJITMinor);
			Revision = tonumber(LuaJITRevision);
		};
		Below = function(Major, Minor, Revision)
			if Major == Version.LuaJIT.Current.Major then
				if Minor == Version.LuaJIT.Current.Minor then
					return Version.LuaJIT.Current.Revision < Revision
				else
					return Version.LuaJIT.Current.Minor < Minor
				end
			else
				return Version.LuaJIT.Current.Major < Major
			end
		end;

		Exactly = function(Major, Minor, Revision)
			return (
				Major == Version.LuaJIT.Current.Major
				and Minor == Version.LuaJIT.Current.Minor
				and Revision == Version.LuaJIT.Current.Revision
			)
		end;
		
		Above = function(Major, Minor, Revision)
			if Major == Version.LuaJIT.Current.Major then
				if Minor == Version.LuaJIT.Current.Minor then
					return Version.LuaJIT.Current.Revision > Revision
				else
					return Version.LuaJIT.Current.Minor > Minor
				end
			else
				return Version.LuaJIT.Current.Major > Major
			end
		end;
		
		Atleast = function(Major, Minor, Revision)
			return Version.LuaJIT.Above(Major, Minor, Revision) or Version.LuaJIT.Exactly(Major, Minor, Revision)
		end;
		
		Atmost = function(Major, Minor, Revision)
			return Version.LuaJIT.Below(Major, Minor, Revision) or Version.LuaJIT.Exactly(Major, Minor, Revision)
		end;
		
		Is = function()
			return jit ~= nil
		end;
	}
}

Version.Atleast = Version.Standard.Atleast
Version.IsLuaJIT = Version.LuaJIT.Is

return Version
