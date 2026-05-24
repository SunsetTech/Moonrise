local Error = require"Moonrise.Tools.Error"

local Create = require"Moonrise.OOP.Create"
local Derive = require"Moonrise.OOP.Derive"

return require"Moonrise.OOP.Class.Factory"(
	Derive(
		"OOP.Class.Unimplemented", {
			require"Moonrise.OOP.Class.Constructor"
		}, {
			__call = function(Instance)
				Error.Caller.Throw(Instance.Name ..".".. Instance.Key .." not implemented.")
			end;
			
			__instantiate = function(self)
				return Create(self)
			end;
			
			__initialize = function(self, Instance, Name, Key)
				Instance.Name = Name
				Instance.Key = Key
			end;
		}
	)
)
